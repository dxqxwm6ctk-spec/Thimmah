import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/monthly_report.dart';
import 'package:thimmah/features/people/domain/person.dart';

void main() {
  group('MonthlyReport.build', () {
    test('aggregates income and expenses for the selected month only', () {
      final finance = FinanceSnapshot(transactions: [
        FinanceTransaction(id: 't1', amount: 500, type: FinanceTransactionType.income, categoryId: 'salary', accountId: 'a1', date: DateTime(2026, 9, 1)),
        FinanceTransaction(id: 't2', amount: 100, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a1', date: DateTime(2026, 9, 15)),
        FinanceTransaction(id: 't3', amount: 999, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a1', date: DateTime(2026, 8, 15)),
      ]);
      final report = MonthlyReport.build(finance: finance, people: const [], month: DateTime(2026, 9));
      expect(report.income, 500);
      expect(report.expenses, 100);
      expect(report.netCashFlow, 400);
    });

    test('separates new debt/payment movement by direction', () {
      final people = [
        Person(id: 'p1', name: 'أحمد', initials: 'أ', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 100, date: DateTime(2026, 9, 5), direction: DebtDirection.owedToMe),
          DebtTransaction(id: 'p2', note: 'دفعة', amount: 30, date: DateTime(2026, 9, 6), direction: DebtDirection.owedToMe, kind: TransactionKind.payment),
          DebtTransaction(id: 'd3', note: 'دين', amount: 50, date: DateTime(2026, 9, 7), direction: DebtDirection.owedByMe),
          DebtTransaction(id: 'p4', note: 'دفعة', amount: 20, date: DateTime(2026, 9, 8), direction: DebtDirection.owedByMe, kind: TransactionKind.payment),
          // خارج الشهر — ما لازم يُحسب.
          DebtTransaction(id: 'd5', note: 'دين قديم', amount: 999, date: DateTime(2026, 8, 1), direction: DebtDirection.owedToMe),
        ]),
      ];
      final report = MonthlyReport.build(finance: const FinanceSnapshot(), people: people, month: DateTime(2026, 9));
      expect(report.debtIssuedToMe, 100);
      expect(report.paymentsReceived, 30);
      expect(report.debtIssuedByMe, 50);
      expect(report.paymentsMade, 20);
      expect(report.netReceivablesChange, 70);
      expect(report.netLiabilitiesChange, 30);
    });

    test('groups spending by category for the selected month', () {
      final finance = FinanceSnapshot(transactions: [
        FinanceTransaction(id: 't1', amount: 30, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a1', date: DateTime(2026, 9, 2)),
        FinanceTransaction(id: 't2', amount: 20, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a1', date: DateTime(2026, 9, 10)),
        FinanceTransaction(id: 't3', amount: 15, type: FinanceTransactionType.expense, categoryId: 'transport', accountId: 'a1', date: DateTime(2026, 9, 12)),
        FinanceTransaction(id: 't4', amount: 500, type: FinanceTransactionType.income, categoryId: 'salary', accountId: 'a1', date: DateTime(2026, 9, 1)),
      ]);
      final report = MonthlyReport.build(finance: finance, people: const [], month: DateTime(2026, 9));
      expect(report.categorySpending, {'food': 50, 'transport': 15});
    });

    test('includes only budgets that belong to the selected month', () {
      final finance = FinanceSnapshot(
        transactions: [FinanceTransaction(id: 't1', amount: 40, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a1', date: DateTime(2026, 9, 5))],
        budgets: [
          Budget(id: 'b1', categoryId: 'food', amount: 100, month: DateTime(2026, 9)),
          Budget(id: 'b2', categoryId: 'food', amount: 100, month: DateTime(2026, 8)),
        ],
      );
      final report = MonthlyReport.build(finance: finance, people: const [], month: DateTime(2026, 9));
      expect(report.budgetPerformance, hasLength(1));
      expect(report.budgetPerformance.single.budget.id, 'b1');
      expect(report.budgetPerformance.single.spent, 40);
      expect(report.budgetPerformance.single.isOverBudget, isFalse);
    });

    test('flags an over-budget category', () {
      final finance = FinanceSnapshot(
        transactions: [FinanceTransaction(id: 't1', amount: 150, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a1', date: DateTime(2026, 9, 5))],
        budgets: [Budget(id: 'b1', categoryId: 'food', amount: 100, month: DateTime(2026, 9))],
      );
      final report = MonthlyReport.build(finance: finance, people: const [], month: DateTime(2026, 9));
      expect(report.budgetPerformance.single.isOverBudget, isTrue);
      expect(report.budgetPerformance.single.percentUsed, 1.5);
    });

    test('lists bills due within the selected month and total subscription cost', () {
      final finance = FinanceSnapshot(
        bills: [
          Bill(id: 'b1', name: 'كهرباء', amount: 30, dueDate: DateTime(2026, 9, 20), categoryId: 'c', accountId: 'a1'),
          Bill(id: 'b2', name: 'خارج الشهر', amount: 40, dueDate: DateTime(2026, 10, 1), categoryId: 'c', accountId: 'a1'),
        ],
        subscriptions: [
          Subscription(id: 's1', name: 'نتفلكس', amount: 10, nextPayment: DateTime(2026, 9, 1), categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly),
          Subscription(id: 's2', name: 'موقوف', amount: 5, nextPayment: DateTime(2026, 9, 1), categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly, active: false),
        ],
      );
      final report = MonthlyReport.build(finance: finance, people: const [], month: DateTime(2026, 9));
      expect(report.billsDue.map((b) => b.id), ['b1']);
      expect(report.subscriptionsCost, 10);
    });

    test('a month with no activity produces an all-zero report, not an error', () {
      final report = MonthlyReport.build(finance: const FinanceSnapshot(), people: const [], month: DateTime(2026, 1));
      expect(report.income, 0);
      expect(report.expenses, 0);
      expect(report.debtIssuedToMe, 0);
      expect(report.categorySpending, isEmpty);
      expect(report.budgetPerformance, isEmpty);
    });
  });
}
