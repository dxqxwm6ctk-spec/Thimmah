import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/financial_calendar.dart';
import 'package:thimmah/features/people/domain/person.dart';

void main() {
  group('buildFinancialCalendar', () {
    test('includes unpaid bills, active subscriptions, and debts with a due date', () {
      final finance = FinanceSnapshot(
        bills: [
          Bill(id: 'b1', name: 'كهرباء', amount: 30, dueDate: DateTime(2026, 9, 25), categoryId: 'c', accountId: 'a'),
          Bill(id: 'b2', name: 'ماء', amount: 10, dueDate: DateTime(2026, 9, 20), categoryId: 'c', accountId: 'a', paid: true),
        ],
        subscriptions: [
          Subscription(id: 's1', name: 'نتفلكس', amount: 10, nextPayment: DateTime(2026, 9, 22), categoryId: 'c', accountId: 'a', recurrence: Recurrence.monthly),
          Subscription(id: 's2', name: 'قديم', amount: 5, nextPayment: DateTime(2026, 9, 1), categoryId: 'c', accountId: 'a', recurrence: Recurrence.monthly, active: false),
        ],
      );
      final people = [
        Person(id: 'p1', name: 'أحمد', initials: 'أ', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 50, date: DateTime(2026, 9, 1), direction: DebtDirection.owedToMe, dueDate: DateTime(2026, 9, 18)),
          DebtTransaction(id: 'd2', note: 'بلا موعد', amount: 20, date: DateTime(2026, 9, 1), direction: DebtDirection.owedToMe),
          DebtTransaction(id: 'd3', note: 'دفعة', amount: 10, date: DateTime(2026, 9, 1), direction: DebtDirection.owedToMe, kind: TransactionKind.payment, dueDate: DateTime(2026, 9, 19)),
        ]),
      ];

      final events = buildFinancialCalendar(finance: finance, people: people);

      expect(events.map((e) => e.id).toSet(), {'bill:b1', 'subscription:s1', 'debt:d1'},
          reason: 'paid bills, inactive subscriptions, undated debts, and payments (not debts) must be excluded');
    });

    test('sorts events chronologically regardless of source', () {
      final finance = FinanceSnapshot(bills: [
        Bill(id: 'b1', name: 'متأخر', amount: 30, dueDate: DateTime(2026, 9, 30), categoryId: 'c', accountId: 'a'),
      ], subscriptions: [
        Subscription(id: 's1', name: 'قريب', amount: 10, nextPayment: DateTime(2026, 9, 5), categoryId: 'c', accountId: 'a', recurrence: Recurrence.monthly),
      ]);
      final events = buildFinancialCalendar(finance: finance, people: const []);
      expect(events.map((e) => e.id), ['subscription:s1', 'bill:b1']);
    });

    test('debt events carry the owning person id for navigation', () {
      final people = [
        Person(id: 'p1', name: 'سارة', initials: 'س', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 50, date: DateTime(2026, 9, 1), direction: DebtDirection.owedToMe, dueDate: DateTime(2026, 9, 18)),
        ]),
      ];
      final events = buildFinancialCalendar(finance: const FinanceSnapshot(), people: people);
      expect(events.single.personId, 'p1');
    });
  });

  group('FinancialEvent.isOverdue / isToday', () {
    test('a past date is overdue and not today', () {
      final event = FinancialEvent(id: 'x', kind: FinancialEventKind.bill, title: 't', amount: 1, date: DateTime.now().subtract(const Duration(days: 3)));
      expect(event.isOverdue, isTrue);
      expect(event.isToday, isFalse);
    });

    test('today\'s date is today and not overdue', () {
      final now = DateTime.now();
      final event = FinancialEvent(id: 'x', kind: FinancialEventKind.bill, title: 't', amount: 1, date: DateTime(now.year, now.month, now.day, 23, 0));
      expect(event.isToday, isTrue);
      expect(event.isOverdue, isFalse);
    });

    test('a future date is neither overdue nor today', () {
      final event = FinancialEvent(id: 'x', kind: FinancialEventKind.bill, title: 't', amount: 1, date: DateTime.now().add(const Duration(days: 3)));
      expect(event.isOverdue, isFalse);
      expect(event.isToday, isFalse);
    });
  });

  group('groupFinancialEventsByDay', () {
    test('groups events that fall on the same calendar day, ignoring time', () {
      final events = [
        FinancialEvent(id: 'a', kind: FinancialEventKind.bill, title: 'a', amount: 1, date: DateTime(2026, 9, 20, 9, 0)),
        FinancialEvent(id: 'b', kind: FinancialEventKind.subscription, title: 'b', amount: 1, date: DateTime(2026, 9, 20, 18, 30)),
        FinancialEvent(id: 'c', kind: FinancialEventKind.debtDue, title: 'c', amount: 1, date: DateTime(2026, 9, 21, 0, 1)),
      ];
      final grouped = groupFinancialEventsByDay(events);
      expect(grouped.keys, containsAll([DateTime(2026, 9, 20), DateTime(2026, 9, 21)]));
      expect(grouped[DateTime(2026, 9, 20)]!.map((e) => e.id).toSet(), {'a', 'b'});
      expect(grouped[DateTime(2026, 9, 21)]!.map((e) => e.id), ['c']);
    });
  });
}
