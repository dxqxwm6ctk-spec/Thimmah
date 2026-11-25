import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/entitlement/feature_gate.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../core/export/export_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../people/domain/person.dart';
import '../../people/presentation/people_controller.dart';
import '../domain/finance_models.dart';
import '../domain/monthly_report.dart';
import 'finance_charts.dart';
import 'finance_controller.dart';

const _monthNames = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];

class MonthlyReportScreen extends ConsumerStatefulWidget {
  const MonthlyReportScreen({super.key});
  @override
  ConsumerState<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends ConsumerState<MonthlyReportScreen> {
  late DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  bool exporting = false;

  @override
  Widget build(BuildContext context) {
    final financeState = ref.watch(financeControllerProvider);
    final people = ref.watch(peopleControllerProvider).valueOrNull ?? const [];
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppBar(title: const Text('التقرير الشهري'), actions: [
        IconButton(
          onPressed: exporting ? null : () => _export(financeState.valueOrNull, people),
          icon: exporting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.picture_as_pdf_outlined),
          tooltip: 'تصدير PDF',
        ),
      ]),
      body: FeatureGate(
        feature: PremiumFeature.advancedReports,
        child: financeState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const Center(child: Text('تعذر تحميل التقرير')),
        data: (finance) {
          final report = MonthlyReport.build(finance: finance, people: people, month: selectedMonth);
          return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 40), children: [
            _monthSelector(),
            const SizedBox(height: 16),
            Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('التدفق النقدي', style: AppTheme.sectionStyle),
              const SizedBox(height: 16),
              _row('الدخل', report.income, AppTheme.positiveOn(brightness)),
              _row('المصروفات', report.expenses, AppTheme.negativeOn(brightness)),
              const Divider(height: 24),
              _row('صافي التدفق', report.netCashFlow, report.netCashFlow >= 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness)),
            ]))),
            const SizedBox(height: 16),
            Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('حركة الديون', style: AppTheme.sectionStyle),
              const SizedBox(height: 16),
              _row('دَين جديد مستحق لي', report.debtIssuedToMe, AppTheme.positiveOn(brightness)),
              _row('دفعات استلمتها', -report.paymentsReceived, AppTheme.negativeOn(brightness)),
              const Divider(height: 24),
              _row('صافي تغيّر المستحق لي', report.netReceivablesChange, report.netReceivablesChange >= 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness)),
              const SizedBox(height: 16),
              _row('دَين جديد عليّ', report.debtIssuedByMe, AppTheme.negativeOn(brightness)),
              _row('دفعات دفعتها', -report.paymentsMade, AppTheme.positiveOn(brightness)),
              const Divider(height: 24),
              _row('صافي تغيّر المستحق عليّ', report.netLiabilitiesChange, report.netLiabilitiesChange <= 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness)),
            ]))),
            if (report.budgetPerformance.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('أداء الميزانيات', style: AppTheme.sectionStyle),
                const SizedBox(height: 16),
                ...report.budgetPerformance.map((performance) => HorizontalBarRow(
                  label: finance.categoryName(performance.budget.categoryId),
                  value: performance.spent,
                  total: performance.budget.amount,
                  color: performance.isOverBudget ? AppTheme.negativeOn(brightness) : AppTheme.brassOn(brightness),
                )),
              ]))),
            ],
            if (report.categorySpending.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('المصروفات حسب التصنيف', style: AppTheme.sectionStyle),
                const SizedBox(height: 16),
                ..._categoryRows(finance, report, brightness),
              ]))),
            ],
            const SizedBox(height: 16),
            Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('الالتزامات المتكررة', style: AppTheme.sectionStyle),
              const SizedBox(height: 16),
              _row('فواتير مستحقة هالشهر', report.billsDue.fold(0.0, (sum, bill) => sum + bill.amount), AppTheme.negativeOn(brightness)),
              _row('كلفة الاشتراكات الشهرية', report.subscriptionsCost, AppTheme.brassOn(brightness)),
            ]))),
            if (report.income == 0 && report.expenses == 0 && report.debtIssuedToMe == 0 && report.debtIssuedByMe == 0 && report.paymentsReceived == 0 && report.paymentsMade == 0)
              Padding(padding: const EdgeInsets.only(top: 24), child: Center(child: Text('لا توجد بيانات لهذا الشهر.', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))))),
          ]);
        },
        ),
      ),
    );
  }

  Widget _monthSelector() => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    IconButton(onPressed: () => setState(() => selectedMonth = DateTime(selectedMonth.year, selectedMonth.month - 1)), icon: const Icon(Icons.chevron_right_rounded)),
    Text('${_monthNames[selectedMonth.month - 1]} ${selectedMonth.year}', style: AppTheme.sectionStyle),
    IconButton(
      onPressed: _isCurrentOrFutureMonth ? null : () => setState(() => selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + 1)),
      icon: const Icon(Icons.chevron_left_rounded),
    ),
  ]);

  Future<void> _export(FinanceSnapshot? finance, List<Person> people) async {
    if (finance == null) return;
    if (!await requireFeature(context, ref, PremiumFeature.pdfExport)) return;
    if (!mounted) return;
    setState(() => exporting = true);
    try {
      final report = MonthlyReport.build(finance: finance, people: people, month: selectedMonth);
      await ref.read(exportServiceProvider).shareMonthlyReportPdf(finance, report);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  bool get _isCurrentOrFutureMonth {
    final now = DateTime.now();
    return selectedMonth.year > now.year || (selectedMonth.year == now.year && selectedMonth.month >= now.month);
  }

  List<Widget> _categoryRows(FinanceSnapshot finance, MonthlyReport report, Brightness brightness) {
    final total = report.categorySpending.values.fold(0.0, (sum, value) => sum + value);
    final entries = report.categorySpending.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return entries.map((entry) {
      final category = finance.categories.where((item) => item.id == entry.key).firstOrNull;
      return HorizontalBarRow(label: category?.name ?? entry.key, value: entry.value, total: total, color: AppTheme.negativeOn(brightness));
    }).toList();
  }

  Widget _row(String label, double value, Color color) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: AppTheme.bodyStyle), Text(formatMoney(value, signed: true), style: AppTheme.bodyStyle.copyWith(color: color, fontWeight: FontWeight.bold))]));
}
