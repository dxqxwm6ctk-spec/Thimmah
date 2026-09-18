import '../../people/domain/person.dart';
import 'finance_models.dart';

/// تقرير شهري واحد — يجمع كل ما يخص شهراً معيّناً من الدفترين (المالية
/// والديون) بلا تعديل أي منهما. بيانات حقيقية فقط؛ ما في أرقام وهمية.
class MonthlyReport {
  const MonthlyReport({
    required this.month,
    required this.income,
    required this.expenses,
    required this.accountMovement,
    required this.debtIssuedToMe,
    required this.debtIssuedByMe,
    required this.paymentsReceived,
    required this.paymentsMade,
    required this.categorySpending,
    required this.budgetPerformance,
    required this.billsDue,
    required this.subscriptionsCost,
  });

  factory MonthlyReport.build({required FinanceSnapshot finance, required List<Person> people, required DateTime month}) {
    final monthTransactions = finance.transactionsFor(month);
    final income = finance.incomeFor(month);
    final expenses = finance.expensesFor(month);

    // حركة الحسابات = صافي التغيّر بالنقد خلال الشهر (دخل - مصروف؛
    // التحويلات محايدة لأنها بين حسابات المستخدم نفسه).
    final accountMovement = income - expenses;

    double debtIssuedToMe = 0, debtIssuedByMe = 0, paymentsReceived = 0, paymentsMade = 0;
    for (final person in people) {
      for (final transaction in person.transactions.where((item) => item.date.year == month.year && item.date.month == month.month)) {
        if (transaction.kind == TransactionKind.debt) {
          if (transaction.direction == DebtDirection.owedToMe) {
            debtIssuedToMe += transaction.amount;
          } else {
            debtIssuedByMe += transaction.amount;
          }
        } else {
          if (transaction.direction == DebtDirection.owedToMe) {
            paymentsReceived += transaction.amount;
          } else {
            paymentsMade += transaction.amount;
          }
        }
      }
    }

    final categorySpending = <String, double>{};
    for (final transaction in monthTransactions.where((item) => item.type == FinanceTransactionType.expense)) {
      categorySpending.update(transaction.categoryId, (value) => value + transaction.amount, ifAbsent: () => transaction.amount);
    }

    final budgetPerformance = <BudgetPerformance>[
      for (final budget in finance.budgets.where((item) => item.month.year == month.year && item.month.month == month.month))
        BudgetPerformance(budget: budget, spent: finance.spentFor(budget)),
    ];

    final billsDue = finance.bills.where((item) => item.dueDate.year == month.year && item.dueDate.month == month.month).toList();
    final subscriptionsCost = finance.subscriptions.where((item) => item.active).fold(0.0, (sum, item) => sum + item.monthlyCost);

    return MonthlyReport(
      month: DateTime(month.year, month.month),
      income: income,
      expenses: expenses,
      accountMovement: accountMovement,
      debtIssuedToMe: debtIssuedToMe,
      debtIssuedByMe: debtIssuedByMe,
      paymentsReceived: paymentsReceived,
      paymentsMade: paymentsMade,
      categorySpending: categorySpending,
      budgetPerformance: budgetPerformance,
      billsDue: billsDue,
      subscriptionsCost: subscriptionsCost,
    );
  }

  final DateTime month;
  final double income;
  final double expenses;
  final double accountMovement;

  /// دَين جديد صار مستحقاً لي هالشهر (سجلّات دَين جديدة باتجاه owedToMe).
  final double debtIssuedToMe;

  /// دَين جديد صار عليّ هالشهر.
  final double debtIssuedByMe;

  /// دفعات استلمتها هالشهر (بتخفّض المستحق لي).
  final double paymentsReceived;

  /// دفعات دفعتها هالشهر (بتخفّض المستحق عليّ).
  final double paymentsMade;

  /// صافي حركة الديون: دَين جديد لي - دفعات استلمتها = تغيّر صافي مستحقاتي.
  double get netReceivablesChange => debtIssuedToMe - paymentsReceived;

  /// صافي حركة الالتزامات: دَين جديد عليّ - دفعات دفعتها = تغيّر صافي التزاماتي.
  double get netLiabilitiesChange => debtIssuedByMe - paymentsMade;

  final Map<String, double> categorySpending;
  final List<BudgetPerformance> budgetPerformance;
  final List<Bill> billsDue;
  final double subscriptionsCost;

  double get netCashFlow => income - expenses;
}

class BudgetPerformance {
  const BudgetPerformance({required this.budget, required this.spent});
  final Budget budget;
  final double spent;
  double get percentUsed => budget.amount <= 0 ? 0 : spent / budget.amount;
  bool get isOverBudget => spent > budget.amount;
}
