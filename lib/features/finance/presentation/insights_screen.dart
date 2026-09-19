import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/entitlement/feature_gate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../people/domain/person.dart';
import '../../people/presentation/people_controller.dart';
import '../domain/finance_models.dart';
import '../domain/financial_health.dart';
import '../domain/financial_summary.dart';
import '../domain/net_position_history.dart';
import '../domain/subscription_audit.dart';
import 'finance_charts.dart';
import 'finance_controller.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeControllerProvider);
    final people = ref.watch(peopleControllerProvider).valueOrNull ?? const [];
    return AppPage(
      title: 'الرؤى',
      subtitle: 'افهم اتجاه أموالك',
      actions: [
        IconButton(onPressed: () => _openForecast(context, ref), icon: const Icon(Icons.trending_up_rounded), tooltip: 'توقّع التدفق النقدي'),
        IconButton(onPressed: () => _openMonthlyReport(context, ref), icon: const Icon(Icons.summarize_outlined), tooltip: 'التقرير الشهري'),
      ],
      child: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (_, _) => const Center(child: Text('تعذر تحميل الرؤى')), data: (snapshot) {
        final income = snapshot.currentMonthIncome;
        final expenses = snapshot.currentMonthExpenses;
        final debts = DebtSummary(people: people);
        final financial = FinancialSummary.from(finance: snapshot, debts: debts);
        final health = FinancialHealth.build(finance: snapshot, financial: financial);
        final history = buildNetPositionHistory(finance: snapshot, people: people, maxMonths: 6);
        final subscriptionAudit = SubscriptionAudit.build(snapshot.subscriptions);
        final categorySpending = _categorySpending(snapshot);

        return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
          _healthCard(health),
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('صافي المركز المالي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 16), _row('النقد', financial.cashBalance, AppTheme.blue), _row('مستحق لي', financial.receivables, AppTheme.mint), _row('مستحق عليّ', financial.liabilities, AppTheme.coral), const Divider(height: 24), _row('الصافي', financial.netPosition, financial.netPosition >= 0 ? AppTheme.mint : AppTheme.coral)]))),
          const SizedBox(height: 16),
          if (history.length >= 2) ...[
            FeatureGate(
              feature: PremiumFeature.netWorthHistory,
              child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('اتجاه صافي المركز', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('آخر ${history.length} أشهر', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 16),
                TrendLineChart(points: history.map((point) => point.netPosition).toList(), color: history.last.netPosition >= history.first.netPosition ? AppTheme.mint : AppTheme.coral),
              ]))),
            ),
            const SizedBox(height: 16),
          ],
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('هذا الشهر', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 16), _row('الدخل', income, AppTheme.mint), _row('المصروفات', expenses, AppTheme.coral), _row('الصافي', snapshot.netCashFlow, snapshot.netCashFlow >= 0 ? AppTheme.mint : AppTheme.coral)]))),
          if (categorySpending.isNotEmpty) ...[
            const SizedBox(height: 16),
            FeatureGate(
              feature: PremiumFeature.advancedReports,
              child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('المصروفات حسب التصنيف', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ..._topCategoryRows(snapshot, categorySpending),
              ]))),
            ),
          ],
          if (subscriptionAudit.subscriptions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('عبء الاشتراكات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text('${formatMoney(subscriptionAudit.totalMonthlyCost)} شهرياً • ${formatMoney(subscriptionAudit.totalYearlyCost)} سنوياً', style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 16),
              FeatureGate(
                feature: PremiumFeature.advancedReports,
                locked: const LockedFeatureCard(feature: PremiumFeature.advancedReports, compact: true),
                child: Column(children: subscriptionAudit.largest().map((item) => HorizontalBarRow(label: item.name, value: item.monthlyCost, total: subscriptionAudit.totalMonthlyCost, color: AppTheme.violet)).toList()),
              ),
            ]))),
          ],
          const SizedBox(height: 16),
          if (snapshot.upcomingBills > 0) const ListTile(leading: Icon(Icons.warning_amber_rounded, color: AppTheme.coral), title: Text('لديك فواتير قادمة'), subtitle: Text('راجع التزاماتك قبل موعدها.')),
          if (snapshot.monthlySubscriptions > 0) ListTile(leading: const Icon(Icons.autorenew_rounded), title: Text('اشتراكاتك الشهرية ${formatMoney(snapshot.monthlySubscriptions)}'), subtitle: const Text('تابع الالتزامات المتكررة.')),
          if (snapshot.upcomingBills == 0 && snapshot.monthlySubscriptions == 0 && expenses == 0) const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('أضف دخلاً أو مصروفاً حتى تظهر رؤى مفيدة.'))),
        ]);
      }),
    );
  }

  Future<void> _openForecast(BuildContext context, WidgetRef ref) async {
    if (!await requireFeature(context, ref, PremiumFeature.forecasting)) return;
    if (context.mounted) context.push('/forecast');
  }

  Future<void> _openMonthlyReport(BuildContext context, WidgetRef ref) async {
    if (!await requireFeature(context, ref, PremiumFeature.advancedReports)) return;
    if (context.mounted) context.push('/reports');
  }

  Widget _healthCard(FinancialHealth health) => Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [
    const Text('الصحة المالية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    Text('${health.score} / 100', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: health.isHealthy ? AppTheme.mint : AppTheme.coral)),
    Text(health.isHealthy ? 'جيدة' : 'تحتاج انتباهاً'),
    const SizedBox(height: 16),
    LinearProgressIndicator(value: health.score / 100, minHeight: 10, borderRadius: BorderRadius.circular(8)),
    const SizedBox(height: 12),
    const Text('مؤشر تقريبي مبني على دخلك ومصروفاتك والتزاماتك القادمة ووضع ديونك والتزامك بميزانياتك وأهدافك — وليس تقييماً موضوعياً لوضعك المالي.', style: TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
  ])));

  Map<String, double> _categorySpending(FinanceSnapshot snapshot) {
    final spending = <String, double>{};
    for (final transaction in snapshot.currentMonthTransactions.where((item) => item.type == FinanceTransactionType.expense)) {
      spending.update(transaction.categoryId, (value) => value + transaction.amount, ifAbsent: () => transaction.amount);
    }
    return spending;
  }

  List<Widget> _topCategoryRows(FinanceSnapshot snapshot, Map<String, double> spending) {
    final total = spending.values.fold(0.0, (sum, value) => sum + value);
    final entries = spending.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(5).map((entry) {
      final category = snapshot.categories.where((item) => item.id == entry.key).firstOrNull;
      return HorizontalBarRow(label: category?.name ?? entry.key, value: entry.value, total: total, color: AppTheme.coral);
    }).toList();
  }

  Widget _row(String label, double value, Color color) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label), Text(formatMoney(value, signed: true), style: TextStyle(color: color, fontWeight: FontWeight.bold))]));
}
