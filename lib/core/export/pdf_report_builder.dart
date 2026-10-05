import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/finance/domain/finance_models.dart';
import '../../features/finance/domain/monthly_report.dart';
import '../../features/people/domain/person.dart';

/// يحمّل خط Noto Naskh Arabic مرة واحدة ويبني مستندات PDF بالعربي RTL —
/// خطوط الـpdf الافتراضية (Helvetica وغيرها) ما فيها حروف عربية أصلاً،
/// فبلا هالخط النص العربي بيطلع مربعات فاضية بدل حروف.
class PdfReportBuilder {
  PdfReportBuilder._(this._font);
  final pw.Font _font;

  static PdfReportBuilder? _cached;

  static Future<PdfReportBuilder> load() async {
    if (_cached != null) return _cached!;
    final data = await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf');
    final builder = PdfReportBuilder._(pw.Font.ttf(data));
    _cached = builder;
    return builder;
  }

  pw.ThemeData get _theme => pw.ThemeData.withFont(base: _font, bold: _font);

  pw.Widget _header(String title, String subtitle) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(title, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      pw.Text(subtitle, style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
      pw.SizedBox(height: 4),
      pw.Text('تاريخ التصدير: ${_formatDate(DateTime.now())}', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
      pw.Divider(),
    ],
  );

  pw.Widget _sectionTitle(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
    child: pw.Text(text, style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
  );

  pw.Widget _table(List<String> headers, List<List<String>> rows) {
    if (rows.isEmpty) {
      return pw.Text('لا توجد بيانات', style: const pw.TextStyle(color: PdfColors.grey500));
    }
    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellAlignment: pw.Alignment.centerRight,
      headerAlignment: pw.Alignment.centerRight,
      border: pw.TableBorder.all(color: PdfColors.grey300, width: .5),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    );
  }

  pw.Document _newDocument(List<pw.Widget> children) {
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      theme: _theme,
      textDirection: pw.TextDirection.rtl,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      build: (context) => children,
    ));
    return doc;
  }

  /// التقرير الشهري — نفس بيانات `MonthlyReport` الظاهرة بالتطبيق، بصيغة
  /// PDF قابلة للطباعة والمشاركة.
  Future<pw.Document> buildMonthlyReport(FinanceSnapshot finance, MonthlyReport report) async {
    final categoryRows = report.categorySpending.entries.map((entry) {
      final category = finance.categories.where((item) => item.id == entry.key).firstOrNull;
      return [category?.name ?? entry.key, _formatMoney(entry.value)];
    }).toList();

    final budgetRows = report.budgetPerformance.map((performance) => [
      finance.categoryName(performance.budget.categoryId),
      _formatMoney(performance.budget.amount),
      _formatMoney(performance.spent),
      performance.isOverBudget ? 'تجاوز' : 'ضمن الحد',
    ]).toList();

    return _newDocument([
      _header('التقرير الشهري', '${_monthName(report.month.month)} ${report.month.year}'),
      _sectionTitle('التدفق النقدي'),
      _table(const ['البند', 'القيمة'], [
        ['الدخل', _formatMoney(report.income)],
        ['المصروفات', _formatMoney(report.expenses)],
        ['صافي التدفق', _formatMoney(report.netCashFlow)],
      ]),
      _sectionTitle('حركة الديون'),
      _table(const ['البند', 'القيمة'], [
        ['دَين جديد مستحق لي', _formatMoney(report.debtIssuedToMe)],
        ['دفعات استلمتها', _formatMoney(report.paymentsReceived)],
        ['صافي تغيّر المستحق لي', _formatMoney(report.netReceivablesChange)],
        ['دَين جديد عليّ', _formatMoney(report.debtIssuedByMe)],
        ['دفعات دفعتها', _formatMoney(report.paymentsMade)],
        ['صافي تغيّر المستحق عليّ', _formatMoney(report.netLiabilitiesChange)],
      ]),
      if (categoryRows.isNotEmpty) ...[_sectionTitle('المصروفات حسب التصنيف'), _table(const ['التصنيف', 'المبلغ'], categoryRows)],
      if (budgetRows.isNotEmpty) ...[_sectionTitle('أداء الميزانيات'), _table(const ['التصنيف', 'الميزانية', 'المصروف', 'الحالة'], budgetRows)],
      _sectionTitle('الالتزامات المتكررة'),
      _table(const ['البند', 'القيمة'], [
        ['فواتير مستحقة هالشهر', _formatMoney(report.billsDue.fold(0.0, (sum, bill) => sum + bill.amount))],
        ['كلفة الاشتراكات الشهرية', _formatMoney(report.subscriptionsCost)],
      ]),
    ]);
  }

  /// كشف ديون — كل شخص ورصيده، مع تفصيل معاملاته.
  Future<pw.Document> buildDebtStatement(List<Person> people) async {
    final summary = DebtSummary(people: people);
    final personRows = people.map((person) => [person.name, person.isSettled ? 'تمت التسوية' : (person.balance >= 0 ? 'مستحق لي' : 'مستحق عليّ'), _formatMoney(person.remainingBalance)]).toList();

    return _newDocument([
      _header('كشف الديون', 'كل الأشخاص ومعاملاتهم'),
      _sectionTitle('الملخّص'),
      _table(const ['البند', 'القيمة'], [
        ['إجمالي المستحق لي', _formatMoney(summary.owedToMe)],
        ['إجمالي المستحق عليّ', _formatMoney(summary.owedByMe)],
        ['الصافي', _formatMoney(summary.netBalance)],
      ]),
      _sectionTitle('الأشخاص'),
      _table(const ['الاسم', 'الحالة', 'الرصيد المتبقي'], personRows),
      for (final person in people.where((item) => item.transactions.isNotEmpty)) ...[
        _sectionTitle('عمليات ${person.name}'),
        _table(
          const ['التاريخ', 'النوع', 'الاتجاه', 'المبلغ', 'الملاحظة'],
          person.transactions.map((t) => [_formatDate(t.date), t.kind == TransactionKind.debt ? 'دَين' : 'دفعة', t.direction == DebtDirection.owedToMe ? 'إلي' : 'عليّ', _formatMoney(t.amount), t.note]).toList(),
        ),
      ],
    ]);
  }

  /// كشف حساب واحد — رصيد تراكمي بعد كل عملية، نفس منطق CSV لكن للطباعة.
  Future<pw.Document> buildAccountStatement(FinanceSnapshot finance, Account account) async {
    final related = finance.transactions.where((item) => item.accountId == account.id || item.toAccountId == account.id).toList()..sort((a, b) => a.date.compareTo(b.date));
    var running = account.openingBalance;
    final rows = <List<String>>[];
    for (final item in related) {
      final isOutgoing = item.accountId == account.id;
      if (item.type == FinanceTransactionType.income && isOutgoing) running += item.amount;
      if (item.type == FinanceTransactionType.expense && isOutgoing) running -= item.amount;
      if (item.type == FinanceTransactionType.transfer) running += isOutgoing ? -item.amount : item.amount;
      rows.add([_formatDate(item.date), _transactionTypeLabel(item.type), _formatMoney(item.amount), _formatMoney(running), item.note]);
    }
    return _newDocument([
      _header('كشف حساب', account.name),
      _table(const ['التاريخ', 'النوع', 'المبلغ', 'الرصيد بعد العملية', 'الملاحظة'], rows.reversed.toList()),
    ]);
  }

  /// تقرير عمليات — كل عمليات المال (دخل/مصروف/تحويل) ضمن نطاق تاريخ اختياري.
  Future<pw.Document> buildTransactionReport(FinanceSnapshot finance, {DateTime? from, DateTime? to}) async {
    final filtered = finance.transactions.where((item) {
      if (from != null && item.date.isBefore(DateTime(from.year, from.month, from.day))) return false;
      if (to != null && item.date.isAfter(DateTime(to.year, to.month, to.day, 23, 59, 59))) return false;
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    String categoryName(String id) => finance.categories.where((item) => item.id == id).firstOrNull?.name ?? id;
    String accountName(String id) => finance.accounts.where((item) => item.id == id).firstOrNull?.name ?? id;

    final subtitle = from == null && to == null ? 'كل الفترات' : '${from == null ? '' : _formatDate(from)} — ${to == null ? 'الآن' : _formatDate(to)}';

    return _newDocument([
      _header('تقرير العمليات', subtitle),
      _table(
        const ['التاريخ', 'النوع', 'المبلغ', 'الحساب', 'التصنيف', 'الملاحظة'],
        filtered.map((item) => [_formatDate(item.date), _transactionTypeLabel(item.type), _formatMoney(item.amount), accountName(item.accountId), categoryName(item.categoryId), item.note]).toList(),
      ),
    ]);
  }
}

String _formatMoney(double value) => '${value.toStringAsFixed(2)} د.أ';
String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
String _monthName(int month) => const ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'][month - 1];
String _transactionTypeLabel(FinanceTransactionType type) => switch (type) {
  FinanceTransactionType.income => 'دخل',
  FinanceTransactionType.expense => 'مصروف',
  FinanceTransactionType.transfer => 'تحويل',
  FinanceTransactionType.debt => 'دَين',
  FinanceTransactionType.payment => 'دفعة',
};
