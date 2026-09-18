import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/people/domain/debt_repayment_planner.dart';
import 'package:thimmah/features/people/domain/person.dart';

Person _debtor(String id, String name, double amount) => Person(
      id: id,
      name: name,
      initials: name[0],
      colorValue: 0xFF000000,
      transactions: [DebtTransaction(id: '$id-d', note: 'دين', amount: amount, date: DateTime(2026, 1), direction: DebtDirection.owedByMe)],
    );

void main() {
  group('buildRepaymentPlan', () {
    test('throws for a non-positive monthly budget', () {
      expect(() => buildRepaymentPlan(people: [_debtor('p1', 'a', 100)], strategy: RepaymentStrategy.smallestFirst, monthlyBudget: 0), throwsArgumentError);
      expect(() => buildRepaymentPlan(people: [_debtor('p1', 'a', 100)], strategy: RepaymentStrategy.smallestFirst, monthlyBudget: -10), throwsArgumentError);
    });

    test('only includes people the user actually owes (negative balance)', () {
      final people = [
        _debtor('p1', 'مدين علي', 50),
        Person(id: 'p2', name: 'مستحق لي', initials: 'م', colorValue: 0, transactions: [
          DebtTransaction(id: 'd2', note: 'دين', amount: 30, date: DateTime(2026, 1), direction: DebtDirection.owedToMe),
        ]),
        Person(id: 'p3', name: 'متعادل', initials: 'م', colorValue: 0, transactions: const []),
      ];
      final plan = buildRepaymentPlan(people: people, strategy: RepaymentStrategy.smallestFirst, monthlyBudget: 10);
      expect(plan.order.map((item) => item.personId), ['p1']);
    });

    test('smallestFirst orders debts from smallest balance to largest', () {
      final people = [_debtor('p1', 'كبير', 300), _debtor('p2', 'صغير', 50), _debtor('p3', 'متوسط', 150)];
      final plan = buildRepaymentPlan(people: people, strategy: RepaymentStrategy.smallestFirst, monthlyBudget: 100);
      expect(plan.order.map((item) => item.personId), ['p2', 'p3', 'p1']);
    });

    test('largestFirst orders debts from largest balance to smallest', () {
      final people = [_debtor('p1', 'كبير', 300), _debtor('p2', 'صغير', 50), _debtor('p3', 'متوسط', 150)];
      final plan = buildRepaymentPlan(people: people, strategy: RepaymentStrategy.largestFirst, monthlyBudget: 100);
      expect(plan.order.map((item) => item.personId), ['p1', 'p3', 'p2']);
    });

    test('each month puts the full budget toward the first unpaid debt in order', () {
      final people = [_debtor('p1', 'أول', 50), _debtor('p2', 'ثاني', 200)];
      final plan = buildRepaymentPlan(people: people, strategy: RepaymentStrategy.smallestFirst, monthlyBudget: 100);
      // شهر 1: 50 لأول (يخلص)، 50 المتبقية لثاني.
      expect(plan.months[0].payments['p1'], 50);
      expect(plan.months[0].payments['p2'], 50);
      // شهر 2: أول خلص، كل الميزانية لثاني.
      expect(plan.months[1].payments.containsKey('p1'), isFalse);
      expect(plan.months[1].payments['p2'], 100);
    });

    test('total paid across all months equals total debt', () {
      final people = [_debtor('p1', 'a', 130), _debtor('p2', 'b', 270)];
      final plan = buildRepaymentPlan(people: people, strategy: RepaymentStrategy.smallestFirst, monthlyBudget: 40);
      final totalPaid = plan.months.fold(0.0, (sum, month) => sum + month.totalPaid);
      expect(totalPaid, closeTo(400, 0.01));
    });

    test('remaining balances reach zero by the last month', () {
      final people = [_debtor('p1', 'a', 100)];
      final plan = buildRepaymentPlan(people: people, strategy: RepaymentStrategy.smallestFirst, monthlyBudget: 30);
      expect(plan.months.last.remainingByPerson['p1'], lessThan(0.01));
    });

    test('a lump-sum budget covering all debt pays off in one month', () {
      final people = [_debtor('p1', 'a', 50), _debtor('p2', 'b', 50)];
      final plan = buildRepaymentPlan(people: people, strategy: RepaymentStrategy.smallestFirst, monthlyBudget: 1000);
      expect(plan.monthsToPayoff, 1);
    });

    test('no debts produces an empty plan without error', () {
      final plan = buildRepaymentPlan(people: const [], strategy: RepaymentStrategy.smallestFirst, monthlyBudget: 100);
      expect(plan.months, isEmpty);
      expect(plan.order, isEmpty);
      expect(plan.totalDebt, 0);
    });

    test('totalDebt sums the absolute value of all included balances', () {
      final people = [_debtor('p1', 'a', 40), _debtor('p2', 'b', 60)];
      final plan = buildRepaymentPlan(people: people, strategy: RepaymentStrategy.smallestFirst, monthlyBudget: 10);
      expect(plan.totalDebt, 100);
    });
  });
}
