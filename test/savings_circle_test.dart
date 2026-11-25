import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/notifications/reminder_service.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/financial_calendar.dart';
import 'package:thimmah/features/savings_circles/domain/savings_circle.dart';
import 'package:thimmah/features/savings_circles/presentation/savings_circle_controller.dart';

SavingsCircle _circle({CircleFrequency frequency = CircleFrequency.monthly, DateTime? start}) => SavingsCircle(
  id: 'c',
  name: 'جمعية الشغل',
  contribution: 100,
  frequency: frequency,
  startDate: start ?? DateTime(2026, 1, 31),
  members: const [CircleMember(id: 'a', name: 'أحمد'), CircleMember(id: 'me', name: 'أنا', isMe: true), CircleMember(id: 'b', name: 'سارة')],
);

void main() {
  group('SavingsCircle', () {
    test('pot, rounds and my round', () {
      final circle = _circle();
      expect(circle.rounds, 3);
      expect(circle.pot, 300);
      expect(circle.myRound, 1);
    });

    test('monthly rounds clamp to the last day of short months', () {
      final circle = _circle();
      expect(circle.roundDate(0), DateTime(2026, 1, 31));
      expect(circle.roundDate(1), DateTime(2026, 2, 28));
      expect(circle.roundDate(2), DateTime(2026, 3, 31));
    });

    test('weekly rounds step by 7 days', () {
      final circle = _circle(frequency: CircleFrequency.weekly, start: DateTime(2026, 11, 1));
      expect(circle.roundDate(2), DateTime(2026, 11, 15));
    });

    test('current round advances with completed payouts and finishes', () {
      var circle = _circle();
      expect(circle.currentRound, 0);
      circle = circle.copyWith(payoutsDone: {0});
      expect(circle.currentRound, 1);
      circle = circle.copyWith(payoutsDone: {0, 1, 2});
      expect(circle.isFinished, isTrue);
    });

    test('json round trip keeps payments', () {
      final circle = _circle().copyWith(paid: {SavingsCircle.paymentKey(0, 'a')}, payoutsDone: {0});
      final restored = SavingsCircle.fromJson(circle.toJson());
      expect(restored.isPaid(0, 'a'), isTrue);
      expect(restored.isRoundComplete(0), isTrue);
      expect(restored.members.map((member) => member.isMe), [false, true, false]);
    });

    test('share text lists the order and who has not paid', () {
      final circle = _circle().copyWith(paid: {SavingsCircle.paymentKey(0, 'a')});
      final text = circleShareText(circle, formatDate: (date) => '${date.day}/${date.month}', formatMoney: (value) => value.toStringAsFixed(0));
      expect(text, contains('1. أحمد'));
      expect(text, contains('لسا ما دفع: أنا، سارة'));
    });
  });

  group('SavingsCircleController', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(preferences)]);
      addTearDown(container.dispose);
    });

    test('creates, toggles payments and persists', () async {
      final controller = container.read(savingsCircleControllerProvider.notifier);
      final id = await controller.create(name: 'ج', contribution: 50, frequency: CircleFrequency.monthly, startDate: DateTime(2026, 12, 1), members: _circle().members);
      await controller.togglePaid(id, 0, 'me');
      await controller.togglePayout(id, 0);

      final reloaded = SavingsCircleController(preferences: container.read(sharedPreferencesProvider), reminders: NoopReminderService(), finance: () => throw UnimplementedError());
      final circle = reloaded.byId(id)!;
      expect(circle.isPaid(0, 'me'), isTrue);
      expect(circle.isRoundComplete(0), isTrue);
    });

    test('rejects circles with fewer than two members', () async {
      final controller = container.read(savingsCircleControllerProvider.notifier);
      expect(
        () => controller.create(name: 'ج', contribution: 50, frequency: CircleFrequency.monthly, startDate: DateTime(2026, 12, 1), members: const [CircleMember(id: 'x', name: 'x')]),
        throwsFormatException,
      );
    });

    test('removing a member drops their recorded payments', () async {
      final controller = container.read(savingsCircleControllerProvider.notifier);
      final id = await controller.create(name: 'ج', contribution: 50, frequency: CircleFrequency.monthly, startDate: DateTime(2026, 12, 1), members: _circle().members);
      await controller.togglePaid(id, 0, 'b');
      final circle = controller.byId(id)!;
      await controller.update(circle.copyWith(members: circle.members.where((member) => member.id != 'b').toList()));
      expect(controller.byId(id)!.paid, isEmpty);
    });

    test('calendar events: my contribution every round and my payout day', () async {
      final controller = container.read(savingsCircleControllerProvider.notifier);
      await controller.create(name: 'ج', contribution: 50, frequency: CircleFrequency.monthly, startDate: DateTime(2026, 12, 1), members: _circle().members);
      final events = container.read(savingsCircleCalendarEventsProvider);
      expect(events.where((event) => event.id.contains(':pay:')), hasLength(3));
      final payouts = events.where((event) => event.id.contains(':payout:')).toList();
      expect(payouts.single.date, DateTime(2027, 1, 1));
      expect(payouts.single.amount, 150);
    });
  });

  group('buildCalendarEvents', () {
    test('includes recorded transactions and paid bills but not transfers', () {
      final finance = FinanceSnapshot(
        categories: const [FinanceCategory(id: 'food', name: 'مطاعم', iconCode: 0, type: FinanceCategoryType.expense)],
        transactions: [
          FinanceTransaction(id: 't1', amount: 12, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a', date: DateTime(2026, 11, 27), note: 'غداء'),
          FinanceTransaction(id: 't2', amount: 900, type: FinanceTransactionType.income, categoryId: 'x', accountId: 'a', date: DateTime(2026, 11, 28)),
          FinanceTransaction(id: 't3', amount: 50, type: FinanceTransactionType.transfer, categoryId: 'x', accountId: 'a', toAccountId: 'b', date: DateTime(2026, 11, 28)),
        ],
        bills: [Bill(id: 'b1', name: 'كهرباء', amount: 30, dueDate: DateTime(2026, 11, 20), categoryId: 'c', accountId: 'a', paid: true)],
      );
      final events = buildCalendarEvents(finance: finance, people: const []);
      expect(events.map((event) => event.id), ['bill:b1', 'tx:t1', 'tx:t2']);
      final lunch = events.firstWhere((event) => event.id == 'tx:t1');
      expect(lunch.kind, FinancialEventKind.expense);
      expect(lunch.categoryName, 'مطاعم');
      expect(lunch.isOverdue, isFalse, reason: 'recorded transactions are never overdue');
    });
  });
}
