import '../../features/finance/domain/finance_models.dart';
import '../../features/people/domain/person.dart';

/// يبني نص CSV مطابق لـRFC 4180 — كل خلية فيها فاصلة أو علامة اقتباس أو
/// سطر جديد بتنلف بعلامتي اقتباس، وأي علامة اقتباس داخلها بتتضاعف.
/// بلا هالتغليف أي ملاحظة فيها فاصلة (شائع جداً) بتكسر بنية الأعمدة.
String _csvCell(Object? value) {
  final text = value?.toString() ?? '';
  if (text.contains(',') || text.contains('"') || text.contains('\n') || text.contains('\r')) {
    return '"${text.replaceAll('"', '""')}"';
  }
  return text;
}

String _csvRow(List<Object?> cells) => cells.map(_csvCell).join(',');

/// يبني ملف CSV كامل — بادئة BOM (`﻿`) حتى Excel يتعرّف على UTF-8
/// تلقائياً ويعرض العربي صح بدل رموز مشوَّشة، وهذا مشكلة معروفة ومتكررة
/// مع ملفات CSV عربية بلا BOM.
String _buildCsv(List<String> headers, List<List<Object?>> rows) {
  final buffer = StringBuffer('﻿');
  buffer.writeln(_csvRow(headers));
  for (final row in rows) {
    buffer.writeln(_csvRow(row));
  }
  return buffer.toString();
}

String _categoryName(FinanceSnapshot finance, String categoryId) => finance.categories.where((item) => item.id == categoryId).firstOrNull?.name ?? categoryId;
String _accountName(FinanceSnapshot finance, String accountId) => finance.accounts.where((item) => item.id == accountId).firstOrNull?.name ?? accountId;
String _isoDate(DateTime date) => date.toIso8601String();

/// عمليات المال (دخل/مصروف/تحويل) — التصنيف والحساب بالاسم لا بالمعرّف
/// الداخلي، حتى الملف يكون مفهوماً بلا رجوع للتطبيق.
String buildTransactionsCsv(FinanceSnapshot finance) {
  final sorted = [...finance.transactions]..sort((a, b) => b.date.compareTo(a.date));
  return _buildCsv(
    ['التاريخ', 'النوع', 'المبلغ', 'الحساب', 'التصنيف', 'الحساب المحوَّل إليه', 'الملاحظة'],
    sorted.map((item) => [
      _isoDate(item.date),
      _transactionTypeLabel(item.type),
      item.amount,
      _accountName(finance, item.accountId),
      _categoryName(finance, item.categoryId),
      item.toAccountId == null ? '' : _accountName(finance, item.toAccountId!),
      item.note,
    ]).toList(),
  );
}

String _transactionTypeLabel(FinanceTransactionType type) => switch (type) {
  FinanceTransactionType.income => 'دخل',
  FinanceTransactionType.expense => 'مصروف',
  FinanceTransactionType.transfer => 'تحويل',
  FinanceTransactionType.debt => 'دَين',
  FinanceTransactionType.payment => 'دفعة',
};

/// كشف حساب واحد — نفس عمليات `FinanceSnapshot.balanceFor` لكن مع رصيد
/// تراكمي بعد كل عملية، حتى يقدر المستخدم يطابقه مع كشف بنكي حقيقي.
String buildAccountStatementCsv(FinanceSnapshot finance, String accountId) {
  final account = finance.accounts.where((item) => item.id == accountId).firstOrNull;
  if (account == null) return _buildCsv(const ['التاريخ', 'النوع', 'المبلغ', 'الرصيد بعد العملية', 'الملاحظة'], const []);

  final related = finance.transactions.where((item) => item.accountId == accountId || item.toAccountId == accountId).toList()..sort((a, b) => a.date.compareTo(b.date));

  var running = account.openingBalance;
  final rows = <List<Object?>>[];
  for (final item in related) {
    final isOutgoing = item.accountId == accountId;
    if (item.type == FinanceTransactionType.income && isOutgoing) running += item.amount;
    if (item.type == FinanceTransactionType.expense && isOutgoing) running -= item.amount;
    if (item.type == FinanceTransactionType.transfer) running += isOutgoing ? -item.amount : item.amount;
    rows.add([_isoDate(item.date), _transactionTypeLabel(item.type), item.amount, running, item.note]);
  }
  return _buildCsv(['التاريخ', 'النوع', 'المبلغ', 'الرصيد بعد العملية', 'الملاحظة'], rows);
}

/// كشف الديون — كل معاملة دَين/دفعة لكل الأشخاص، بالاتجاه والمبلغ الموقّع.
String buildDebtStatementCsv(List<Person> people) {
  final rows = <List<Object?>>[];
  for (final person in people) {
    for (final transaction in person.transactions) {
      rows.add([
        person.name,
        _isoDate(transaction.date),
        transaction.kind == TransactionKind.debt ? 'دَين' : 'دفعة',
        transaction.direction == DebtDirection.owedToMe ? 'إلي' : 'عليّ',
        transaction.amount,
        transaction.note,
      ]);
    }
  }
  rows.sort((a, b) => (b[1] as String).compareTo(a[1] as String));
  return _buildCsv(['الشخص', 'التاريخ', 'النوع', 'الاتجاه', 'المبلغ', 'الملاحظة'], rows);
}
