import '../../people/domain/person.dart';
import 'finance_models.dart';

/// المصدر الوحيد لحساب الوضع المالي العام.
///
/// الديون (People) والحسابات (Finance) دفتران منفصلان تماماً: دفعة أو
/// دَين لا يلمس رصيد أي حساب، والعكس صحيح. هذا مقصود — لا يوجد ربط
/// بين `DebtTransaction` و`FinanceTransaction` بعد. الدمج يصير فقط هنا،
/// على مستوى الملخّص، بلا تعديل أي من الدفترين.
///
/// المفاهيم:
/// - `cashBalance`: مجموع أرصدة الحسابات النشطة (نقد فعلي).
/// - `receivables`: مجموع ما على الناس للمستخدم (دَين مستحق القبض).
/// - `liabilities`: مجموع ما على المستخدم للناس (دَين مستحق الدفع).
/// - `netPosition`: الصافي = نقد + مستحقات قبض − مستحقات دفع.
class FinancialSummary {
  const FinancialSummary({
    required this.cashBalance,
    required this.receivables,
    required this.liabilities,
    required this.income,
    required this.expenses,
  });

  factory FinancialSummary.from({
    required FinanceSnapshot finance,
    required DebtSummary debts,
  }) => FinancialSummary(
    cashBalance: finance.totalBalance,
    receivables: debts.owedToMe,
    liabilities: debts.owedByMe,
    income: finance.currentMonthIncome,
    expenses: finance.currentMonthExpenses,
  );

  final double cashBalance;
  final double receivables;
  final double liabilities;
  final double income;
  final double expenses;

  double get netPosition => cashBalance + receivables - liabilities;
  double get netCashFlow => income - expenses;
}
