import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/entitlement/feature_gate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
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
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.insightsTitle,
      subtitle: l10n.insightsSubtitle,
      actions: [
        IconButton(onPressed: () => _openForecast(context, ref), icon: const Icon(Icons.trending_up_rounded), tooltip: l10n.cashFlowForecast),
        IconButton(onPressed: () => _openMonthlyReport(context, ref), icon: const Icon(Icons.summarize_outlined), tooltip: l10n.monthlyReport),
      ],
      child: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (_, _) => Center(child: Text(l10n.insightsLoadFailed)), data: (snapshot) {
        final income = snapshot.currentMonthIncome;
        final expenses = snapshot.currentMonthExpenses;
        final debts = DebtSummary(people: people);
        final financial = FinancialSummary.from(finance: snapshot, debts: debts);
        final health = FinancialHealth.build(finance: snapshot, financial: financial);
        final history = buildNetPositionHistory(finance: snapshot, people: people, maxMonths: 6);
        final subscriptionAudit = SubscriptionAudit.build(snapshot.subscriptions);
        final categorySpending = _categorySpending(snapshot);

        return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
          _healthCard(health, brightness, l10n),
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l10n.netPosition, style: AppTheme.sectionStyle), const SizedBox(height: 16), _row(l10n.cashBalance, financial.cashBalance, AppTheme.neutralOn(brightness)), _row(l10n.receivables, financial.receivables, AppTheme.positiveOn(brightness)), _row(l10n.liabilities, financial.liabilities, AppTheme.negativeOn(brightness)), const Divider(height: 24), _row(l10n.netFlow, financial.netPosition, financial.netPosition >= 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness))]))),
          const SizedBox(height: 16),
          if (history.length >= 2) ...[
            FeatureGate(
              feature: PremiumFeature.netWorthHistory,
              child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.netPositionTrend, style: AppTheme.sectionStyle),
                const SizedBox(height: 4),
                Text(l10n.lastNMonths('${history.length}'), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
                const SizedBox(height: 16),
                TrendLineChart(points: history.map((point) => point.netPosition).toList(), color: history.last.netPosition >= history.first.netPosition ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness)),
              ]))),
            ),
            const SizedBox(height: 16),
          ],
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l10n.thisMonth, style: AppTheme.sectionStyle), const SizedBox(height: 16), _row(l10n.income, income, AppTheme.positiveOn(brightness)), _row(l10n.expenses, expenses, AppTheme.negativeOn(brightness)), _row(l10n.netFlow, snapshot.netCashFlow, snapshot.netCashFlow >= 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness))]))),
          if (categorySpending.isNotEmpty) ...[
            const SizedBox(height: 16),
            FeatureGate(
              feature: PremiumFeature.advancedReports,
              child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.expensesByCategory, style: AppTheme.sectionStyle),
                const SizedBox(height: 16),
                ..._topCategoryRows(snapshot, categorySpending, brightness),
              ]))),
            ),
          ],
          if (subscriptionAudit.subscriptions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.subscriptionBurden, style: AppTheme.sectionStyle),
              const SizedBox(height: 6),
              Text(l10n.monthlyYearlyCost(formatMoney(subscriptionAudit.totalMonthlyCost), formatMoney(subscriptionAudit.totalYearlyCost)), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
              const SizedBox(height: 16),
              FeatureGate(
                feature: PremiumFeature.advancedReports,
                locked: const LockedFeatureCard(feature: PremiumFeature.advancedReports, compact: true),
                child: Column(children: subscriptionAudit.largest().map((item) => HorizontalBarRow(label: item.name, value: item.monthlyCost, total: subscriptionAudit.totalMonthlyCost, color: AppTheme.brassOn(brightness))).toList()),
              ),
            ]))),
          ],
          const SizedBox(height: 16),
          if (snapshot.upcomingBills > 0) ListTile(leading: Icon(Icons.warning_amber_rounded, color: AppTheme.negativeOn(brightness)), title: Text(l10n.upcomingBillsTitle, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)), subtitle: Text(l10n.upcomingBillsBody, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))),
          if (snapshot.monthlySubscriptions > 0) ListTile(leading: const Icon(Icons.autorenew_rounded), title: Text(l10n.monthlySubsTitle(formatMoney(snapshot.monthlySubscriptions)), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)), subtitle: Text(l10n.monthlySubsBody, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))),
          if (snapshot.upcomingBills == 0 && snapshot.monthlySubscriptions == 0 && expenses == 0) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l10n.insightsEmptyHint, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))))),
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

  Widget _healthCard(FinancialHealth health, Brightness brightness, AppLocalizations l10n) => Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [
    Text(l10n.financialHealth, style: AppTheme.sectionStyle),
    const SizedBox(height: 8),
    Text('${health.score} / 100', style: AppTheme.figureStyle.copyWith(fontSize: 38, color: health.isHealthy ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness))),
    Text(health.isHealthy ? l10n.healthGood : l10n.healthNeedsAttention, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
    const SizedBox(height: 16),
    LinearProgressIndicator(value: health.score / 100, minHeight: 10, borderRadius: BorderRadius.circular(8), color: health.isHealthy ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness), backgroundColor: AppTheme.cardBorderOn(brightness)),
    const SizedBox(height: 12),
    Text(l10n.healthDisclaimer, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness)), textAlign: TextAlign.center),
  ])));

  Map<String, double> _categorySpending(FinanceSnapshot snapshot) {
    final spending = <String, double>{};
    for (final transaction in snapshot.currentMonthTransactions.where((item) => item.type == FinanceTransactionType.expense)) {
      spending.update(transaction.categoryId, (value) => value + transaction.amount, ifAbsent: () => transaction.amount);
    }
    return spending;
  }

  List<Widget> _topCategoryRows(FinanceSnapshot snapshot, Map<String, double> spending, Brightness brightness) {
    final total = spending.values.fold(0.0, (sum, value) => sum + value);
    final entries = spending.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(5).map((entry) {
      final category = snapshot.categories.where((item) => item.id == entry.key).firstOrNull;
      return HorizontalBarRow(label: category?.name ?? entry.key, value: entry.value, total: total, color: AppTheme.negativeOn(brightness));
    }).toList();
  }

  Widget _row(String label, double value, Color color) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: AppTheme.bodyStyle), Text(formatMoney(value, signed: true), style: AppTheme.bodyStyle.copyWith(color: color, fontWeight: FontWeight.bold))]));
}
