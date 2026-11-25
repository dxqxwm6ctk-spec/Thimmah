import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/finance/presentation/subscriptions_screen.dart';
import 'package:thimmah/features/goals/domain/goal_contribution.dart';
import 'package:thimmah/features/goals/presentation/goal_controller.dart';
import 'package:thimmah/features/installments/domain/installment.dart';
import 'package:thimmah/features/installments/presentation/installment_controller.dart';

Installment _item({int total = 12, int paid = 0, double amount = 100, DateTime? first}) =>
    Installment(id: 'i', name: 'iPhone', provider: 'Tabby', monthlyAmount: amount, totalPayments: total, paidPayments: paid, firstDueDate: first ?? DateTime(2026, 1, 31));

void main() {
  group('Installment', () {
    test('monthly due dates clamp to short months', () {
      final item = _item();
      expect(item.dueDate(0), DateTime(2026, 1, 31));
      expect(item.dueDate(1), DateTime(2026, 2, 28));
      expect(item.dueDate(2), DateTime(2026, 3, 31));
      expect(item.endDate, DateTime(2026, 12, 31));
    });

    test('remaining amounts and next due follow paid payments', () {
      final item = _item(paid: 7, total: 18, amount: 3250);
      expect(item.remainingPayments, 11);
      expect(item.remainingAmount, 35750);
      expect(item.nextDueDate, item.dueDate(7));
      expect(_item(paid: 12).isFinished, isTrue);
      expect(_item(paid: 12).nextDueDate, isNull);
    });

    test('summary reports when the monthly total drops', () {
      final summary = summarizeInstallments([
        _item(paid: 7, total: 18, amount: 3250),
        _item(paid: 5, total: 12, amount: 1450),
        _item(paid: 3, total: 12, amount: 2100),
        _item(paid: 12, total: 12, amount: 999),
      ]);
      expect(summary.monthlyTotal, 6800);
      expect(summary.activeCount, 3);
      expect(summary.nextDropMonths, 7, reason: 'the ValU-like one has 7 payments left');
      expect(summary.nextDropAmount, 6800 - 1450);
    });
  });

  group('Subscriptions', () {
    test('next renewal rolls a stale date forward', () {
      final subscription = Subscription(id: 's', name: 'Netflix', amount: 10, nextPayment: DateTime(2026, 1, 15), categoryId: 'c', accountId: 'a', recurrence: Recurrence.monthly);
      final now = DateTime(2026, 11, 20);
      expect(subscriptionNextRenewal(subscription, now: now), DateTime(2026, 12, 15));
      expect(subscriptionDaysUntil(subscription, now: now), 25);
      expect(subscriptionDaysUntil(subscription, now: DateTime(2026, 12, 15)), 0);
    });

    test('yearly renewal', () {
      final subscription = Subscription(id: 's', name: 'iCloud', amount: 30, nextPayment: DateTime(2024, 3, 1), categoryId: 'c', accountId: 'a', recurrence: Recurrence.yearly);
      expect(subscriptionNextRenewal(subscription, now: DateTime(2026, 3, 2)), DateTime(2027, 3, 1));
    });
  });

  group('controllers', () {
    late ProviderContainer container;
    late String accountId;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      container = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
      ]);
      addTearDown(container.dispose);
      final finance = container.read(financeControllerProvider.notifier);
      await finance.load();
      await finance.addAccount(name: 'البنك', type: AccountType.bank);
      accountId = container.read(financeControllerProvider).value!.accounts.single.id;
    });

    test('paying an installment advances it and can record an expense', () async {
      final controller = container.read(installmentControllerProvider.notifier);
      final id = await controller.create(name: 'iPhone', monthlyAmount: 250, totalPayments: 3, firstDueDate: DateTime(2026, 12, 1));
      await controller.markNextPaid(id, accountId: accountId);
      await controller.markNextPaid(id);
      expect(controller.byId(id)!.paidPayments, 2);
      final transactions = container.read(financeControllerProvider).value!.transactions;
      expect(transactions, hasLength(1), reason: 'only the first payment was recorded in Money');
      expect(transactions.single.amount, 250);
      await controller.undoLastPayment(id);
      expect(controller.byId(id)!.paidPayments, 1);
    });

    test('installment calendar events mark paid payments as done', () async {
      final controller = container.read(installmentControllerProvider.notifier);
      final id = await controller.create(name: 'TV', monthlyAmount: 100, totalPayments: 4, paidPayments: 1, firstDueDate: DateTime(2026, 12, 1));
      final events = container.read(installmentCalendarEventsProvider).where((event) => event.id.contains(id)).toList();
      expect(events, hasLength(4));
      expect(events.where((event) => event.done), hasLength(1));
    });

    test('invalid installments are rejected', () async {
      final controller = container.read(installmentControllerProvider.notifier);
      expect(() => controller.create(name: '', monthlyAmount: 10, totalPayments: 2, firstDueDate: DateTime(2026)), throwsFormatException);
      expect(() => controller.create(name: 'x', monthlyAmount: 10, totalPayments: 2, paidPayments: 3, firstDueDate: DateTime(2026)), throwsFormatException);
    });

    test('goal contributions update the balance and history', () async {
      final finance = container.read(financeControllerProvider.notifier);
      await finance.addGoal(name: 'سيارة', target: 1000, deadline: DateTime(2027, 6, 1));
      Goal goal() => container.read(financeControllerProvider).value!.goals.single;
      final contributions = container.read(goalContributionsProvider.notifier);

      await contributions.contribute(goal(), 300);
      await contributions.contribute(goal(), -100, note: 'طوارئ');
      expect(goal().currentAmount, 200);
      expect(contributions.forGoal(goal().id).map((item) => item.amount), [-100, 300]);
      expect(() => contributions.contribute(goal(), -500), throwsFormatException);

      final history = goalBalanceHistory(goal(), contributions.forGoal(goal().id));
      expect(history.first.balance, 0);
      expect(history.last.balance, 200);
    });

    test('balance saved before contributions existed shows as the starting point', () {
      final goal = Goal(id: 'g', name: 'سفر', targetAmount: 1000, currentAmount: 400, deadline: DateTime(2027));
      final history = goalBalanceHistory(goal, [GoalContribution(id: 'c', goalId: 'g', amount: 100, date: DateTime(2026, 10, 1))]);
      expect(history.first.balance, 300);
      expect(history.last.balance, 400);
    });
  });
}
