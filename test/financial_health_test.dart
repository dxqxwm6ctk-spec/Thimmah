import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/financial_health.dart';
import 'package:thimmah/features/finance/domain/financial_summary.dart';
import 'package:thimmah/features/people/domain/person.dart';

FinancialHealth _build({FinanceSnapshot finance = const FinanceSnapshot(), List<Person> people = const []}) {
  final debts = DebtSummary(people: people);
  final financial = FinancialSummary.from(finance: finance, debts: debts);
  return FinancialHealth.build(finance: finance, financial: financial);
}

void main() {
  group('FinancialHealth.build', () {
    test('a brand-new user with no activity gets a neutral score, not zero', () {
      final health = _build();
      expect(health.score, 50);
    });

    test('score stays within 0-100 bounds', () {
      final finance = FinanceSnapshot(transactions: [
        FinanceTransaction(id: 't1', amount: 1000, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a', date: DateTime.now()),
      ]);
      final health = _build(finance: finance);
      expect(health.score, inInclusiveRange(0, 100));
    });

    test('spending less than income improves the cash flow component', () {
      final frugal = FinanceSnapshot(transactions: [
        FinanceTransaction(id: 't1', amount: 1000, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a', date: DateTime.now()),
        FinanceTransaction(id: 't2', amount: 100, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a', date: DateTime.now()),
      ]);
      final spendthrift = FinanceSnapshot(transactions: [
        FinanceTransaction(id: 't1', amount: 1000, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a', date: DateTime.now()),
        FinanceTransaction(id: 't2', amount: 950, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a', date: DateTime.now()),
      ]);
      expect(_build(finance: frugal).cashFlowScore, greaterThan(_build(finance: spendthrift).cashFlowScore));
    });

    test('more upcoming unpaid bills lowers the obligations component', () {
      // نضيف دخلاً بسيطاً حتى ما يضرب فرع "لا نشاط" المحايد، ونقيس أثر
      // الفواتير تحديداً.
      final baseTransaction = FinanceTransaction(id: 't1', amount: 100, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a', date: DateTime.now());
      final noBills = _build(finance: FinanceSnapshot(transactions: [baseTransaction]));
      final withBills = _build(finance: FinanceSnapshot(transactions: [baseTransaction], bills: [
        Bill(id: 'b1', name: 'x', amount: 10, dueDate: DateTime.now().add(const Duration(days: 5)), categoryId: 'c', accountId: 'a'),
        Bill(id: 'b2', name: 'y', amount: 10, dueDate: DateTime.now().add(const Duration(days: 6)), categoryId: 'c', accountId: 'a'),
      ]));
      expect(withBills.obligationsScore, lessThan(noBills.obligationsScore));
    });

    test('being owed more than you owe improves the debt component', () {
      final favorable = [
        Person(id: 'p1', name: 'a', initials: 'a', colorValue: 0, transactions: [
          DebtTransaction(id: 'd1', note: 'x', amount: 200, date: DateTime.now(), direction: DebtDirection.owedToMe),
        ]),
      ];
      final unfavorable = [
        Person(id: 'p1', name: 'a', initials: 'a', colorValue: 0, transactions: [
          DebtTransaction(id: 'd1', note: 'x', amount: 200, date: DateTime.now(), direction: DebtDirection.owedByMe),
        ]),
      ];
      expect(_build(people: favorable).debtScore, greaterThan(_build(people: unfavorable).debtScore));
    });

    test('an over-budget category lowers the discipline component versus staying within budget', () {
      final within = FinanceSnapshot(
        transactions: [FinanceTransaction(id: 't1', amount: 50, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a', date: DateTime.now())],
        budgets: [Budget(id: 'b1', categoryId: 'food', amount: 100, month: DateTime.now())],
      );
      final over = FinanceSnapshot(
        transactions: [FinanceTransaction(id: 't1', amount: 150, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a', date: DateTime.now())],
        budgets: [Budget(id: 'b1', categoryId: 'food', amount: 100, month: DateTime.now())],
      );
      expect(_build(finance: within).disciplineScore, greaterThan(_build(finance: over).disciplineScore));
    });

    test('isHealthy reflects the 70-point threshold', () {
      expect(const FinancialHealth(score: 70, cashFlowScore: 0, obligationsScore: 0, debtScore: 0, disciplineScore: 0).isHealthy, isTrue);
      expect(const FinancialHealth(score: 69, cashFlowScore: 0, obligationsScore: 0, debtScore: 0, disciplineScore: 0).isHealthy, isFalse);
    });
  });
}
