import 'finance_models.dart';
import 'financial_summary.dart';

/// مؤشر تقريبي 0-100 لصحة الوضع المالي — **ليس** تقييماً موضوعياً أو
/// نصيحة مالية، فقط ملخّص مرئي سريع لأربعة عوامل موزونة:
///
/// - التدفق النقدي (35): نسبة الدخل المتبقي بعد المصروفات هالشهر.
/// - الالتزامات القادمة (20): فواتير مستحقة واشتراكات شهرية.
/// - وضع الديون (25): صافي المركز (نقد + مستحقات قبض − دفع) مقابل حجم الديون.
/// - الانضباط بالميزانية والأهداف (20): نسبة الميزانيات غير المتجاوَزة
///   ومتوسط تقدّم الأهداف النشطة.
///
/// لو ما في بيانات كافية لعامل معيّن، بينحسب بحياد (لا يعاقب ولا يكافئ)
/// حتى ما يظهر رقم منخفض كاذب لمستخدم جديد.
class FinancialHealth {
  const FinancialHealth({required this.score, required this.cashFlowScore, required this.obligationsScore, required this.debtScore, required this.disciplineScore});

  factory FinancialHealth.build({required FinanceSnapshot finance, required FinancialSummary financial}) {
    final income = finance.currentMonthIncome;
    final expenses = finance.currentMonthExpenses;
    final hasActivity = income != 0 || expenses != 0 || financial.receivables != 0 || financial.liabilities != 0;
    if (!hasActivity) {
      return const FinancialHealth(score: 50, cashFlowScore: 17, obligationsScore: 10, debtScore: 13, disciplineScore: 10);
    }

    final cashFlowScore = income == 0 ? 0 : ((1 - expenses / income).clamp(0, 1) * 35).round();

    final obligationsScore = (20 - finance.upcomingBills * 3 - (finance.monthlySubscriptions / 20).clamp(0, 20).round()).clamp(0, 20);

    final debtBurden = financial.receivables + financial.liabilities;
    final debtScore = debtBurden == 0 ? 25 : ((financial.netPosition >= 0 ? 1.0 : (1 - (financial.liabilities / debtBurden))).clamp(0, 1) * 25).round();

    final currentMonthBudgets = finance.budgets.where((item) => item.month.year == DateTime.now().year && item.month.month == DateTime.now().month).toList();
    final budgetAdherence = currentMonthBudgets.isEmpty ? 1.0 : currentMonthBudgets.where((item) => !finance.isOverBudget(item)).length / currentMonthBudgets.length;
    final activeGoals = finance.goals.where((item) => item.remaining > 0).toList();
    final goalProgress = activeGoals.isEmpty ? 1.0 : activeGoals.fold(0.0, (sum, item) => sum + item.progress) / activeGoals.length;
    final disciplineScore = (((budgetAdherence + goalProgress) / 2) * 20).round();

    return FinancialHealth(
      score: (cashFlowScore + obligationsScore + debtScore + disciplineScore).clamp(0, 100),
      cashFlowScore: cashFlowScore,
      obligationsScore: obligationsScore,
      debtScore: debtScore,
      disciplineScore: disciplineScore,
    );
  }

  final int score;
  final int cashFlowScore;
  final int obligationsScore;
  final int debtScore;
  final int disciplineScore;

  bool get isHealthy => score >= 70;
}
