import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/finance_models.dart';
import 'finance_controller.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeControllerProvider);
    return AppPage(title: 'الرؤى', subtitle: 'افهم اتجاه أموالك', child: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (_, _) => const Center(child: Text('تعذر تحميل الرؤى')), data: (snapshot) {
      final income = snapshot.currentMonthIncome; final expenses = snapshot.currentMonthExpenses; final score = _health(snapshot);
      return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
        Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [const Text('الصحة المالية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text('$score / 100', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: score >= 70 ? AppTheme.mint : AppTheme.coral)), Text(score >= 70 ? 'جيدة' : 'تحتاج انتباهاً'), const SizedBox(height: 16), LinearProgressIndicator(value: score / 100, minHeight: 10, borderRadius: BorderRadius.circular(8))]))),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('هذا الشهر', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 16), _row('الدخل', income, AppTheme.mint), _row('المصروفات', expenses, AppTheme.coral), _row('الصافي', snapshot.netCashFlow, snapshot.netCashFlow >= 0 ? AppTheme.mint : AppTheme.coral)]))),
        const SizedBox(height: 16),
        if (snapshot.upcomingBills > 0) const ListTile(leading: Icon(Icons.warning_amber_rounded, color: AppTheme.coral), title: Text('لديك فواتير قادمة'), subtitle: Text('راجع التزاماتك قبل موعدها.')),
        if (snapshot.monthlySubscriptions > 0) ListTile(leading: const Icon(Icons.autorenew_rounded), title: Text('اشتراكاتك الشهرية ${formatMoney(snapshot.monthlySubscriptions)}'), subtitle: const Text('تابع الالتزامات المتكررة.')),
        if (snapshot.upcomingBills == 0 && snapshot.monthlySubscriptions == 0 && expenses == 0) const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('أضف دخلاً أو مصروفاً حتى تظهر رؤى مفيدة.'))),
      ]);
    }));
  }
  Widget _row(String label, double value, Color color) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label), Text(formatMoney(value, signed: true), style: TextStyle(color: color, fontWeight: FontWeight.bold))]));
  int _health(FinanceSnapshot snapshot) { final income = snapshot.currentMonthIncome; final expenses = snapshot.currentMonthExpenses; if (income == 0 && expenses == 0) return 50; final cashScore = income == 0 ? 0 : ((1 - expenses / income).clamp(0, 1) * 60).round(); final obligationScore = (40 - snapshot.upcomingBills * 5 - snapshot.monthlySubscriptions.clamp(0, 40).round()).clamp(0, 40); return cashScore + obligationScore; }
}
