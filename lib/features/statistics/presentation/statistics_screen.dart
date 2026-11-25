import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/domain/financial_summary.dart';
import '../../finance/presentation/finance_controller.dart';
import '../../people/domain/person.dart';
import '../../people/presentation/people_controller.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(peopleControllerProvider);
    final finance = ref.watch(financeControllerProvider).valueOrNull ?? const FinanceSnapshot();
    return AppPage(title: l10n.statistics, subtitle: l10n.statisticsSubtitle, child: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (error, _) => Center(child: Text('${l10n.loadingError}: $error')), data: (people) {
      final summary = DebtSummary(people: people);
      final financial = FinancialSummary.from(finance: finance, debts: summary);
      final total = summary.owedToMe + summary.owedByMe;
      final transactionCount = people.fold(0, (sum, person) => sum + person.transactions.length);
      return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
        Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l10n.netPosition, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)), const SizedBox(height: 22), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_stat(l10n.cashBalance, financial.cashBalance, Icons.account_balance_wallet_outlined), _stat(l10n.receivables, financial.receivables, Icons.arrow_downward_rounded), _stat(l10n.liabilities, financial.liabilities, Icons.arrow_upward_rounded)]), const SizedBox(height: 18), Align(alignment: Alignment.centerRight, child: Text(formatMoney(financial.netPosition, signed: true), style: TextStyle(fontWeight: FontWeight.w700, color: financial.netPosition >= 0 ? AppTheme.mint : AppTheme.coral)))]))),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l10n.statisticsSubtitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)), const SizedBox(height: 22), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_stat(l10n.totalDebt, summary.totalDebt, Icons.receipt_long_outlined), _stat(l10n.totalPaid, summary.totalPaid, Icons.check_circle_outline), _stat(l10n.remaining, total, Icons.account_balance_wallet_outlined)]), const SizedBox(height: 18), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_countStat(l10n.totalPeople, people.length), _countStat(l10n.totalTransactions, transactionCount), _countStat(l10n.settledPeople, summary.settledCount)])]))),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l10n.balanceDistribution, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)), const SizedBox(height: 20), _bar(l10n.owedToMe, summary.owedToMe, total, AppTheme.mint), _bar(l10n.owedByMe, summary.owedByMe, total, AppTheme.coral)]))),
      ]);
    }));
  }
  Widget _stat(String label, double value, IconData icon) => Column(children: [Icon(icon, color: AppTheme.blue), const SizedBox(height: 8), Text(formatMoney(value), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(fontSize: 11))]);
  Widget _countStat(String label, int value) => Column(children: [Text('$value', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(fontSize: 11))]);
  Widget _bar(String label, double value, double total, Color color) => Padding(padding: const EdgeInsets.only(bottom: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label), Text(formatMoney(value), style: TextStyle(color: color, fontWeight: FontWeight.bold))]), const SizedBox(height: 8), LinearProgressIndicator(value: total == 0 ? 0 : value / total, minHeight: 9, borderRadius: BorderRadius.circular(8), color: color, backgroundColor: color.withValues(alpha: .12))]));
}
