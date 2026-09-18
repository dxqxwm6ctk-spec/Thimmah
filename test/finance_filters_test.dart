import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_filters.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';

void main() {
  group('filterTransactions', () {
    final transactions = [
      FinanceTransaction(id: 't1', amount: 50, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a1', date: DateTime(2026, 9, 1), note: 'قهوة'),
      FinanceTransaction(id: 't2', amount: 200, type: FinanceTransactionType.income, categoryId: 'salary', accountId: 'a1', date: DateTime(2026, 9, 10), note: 'راتب'),
      FinanceTransaction(id: 't3', amount: 30, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'a2', date: DateTime(2026, 9, 15), note: 'غداء'),
      FinanceTransaction(id: 't4', amount: 500, type: FinanceTransactionType.transfer, categoryId: 'transfer', accountId: 'a1', date: DateTime(2026, 9, 20), toAccountId: 'a2'),
    ];

    test('filters by query on the note, case-insensitively', () {
      final result = filterTransactions(transactions, query: 'قهوة');
      expect(result.map((t) => t.id), ['t1']);
    });

    test('filters by type', () {
      final result = filterTransactions(transactions, type: FinanceTransactionType.expense);
      expect(result.map((t) => t.id).toSet(), {'t1', 't3'});
    });

    test('filters by category', () {
      final result = filterTransactions(transactions, categoryId: 'food');
      expect(result.map((t) => t.id).toSet(), {'t1', 't3'});
    });

    test('filters by account, matching either source or destination', () {
      final result = filterTransactions(transactions, accountId: 'a2');
      expect(result.map((t) => t.id).toSet(), {'t3', 't4'});
    });

    test('filters by date range inclusive of both ends', () {
      final result = filterTransactions(transactions, from: DateTime(2026, 9, 10), to: DateTime(2026, 9, 15));
      expect(result.map((t) => t.id).toSet(), {'t2', 't3'});
    });

    test('filters by amount range', () {
      final result = filterTransactions(transactions, minAmount: 40, maxAmount: 250);
      expect(result.map((t) => t.id).toSet(), {'t1', 't2'});
    });

    test('combines multiple filters with AND semantics', () {
      final result = filterTransactions(transactions, type: FinanceTransactionType.expense, categoryId: 'food', maxAmount: 40);
      expect(result.map((t) => t.id), ['t3']);
    });

    test('sorts by date descending by default', () {
      final result = filterTransactions(transactions);
      expect(result.map((t) => t.id), ['t4', 't3', 't2', 't1']);
    });

    test('sorts by amount ascending', () {
      final result = filterTransactions(transactions, sort: TransactionSort.amountAsc);
      expect(result.map((t) => t.id), ['t3', 't1', 't2', 't4']);
    });
  });

  group('filterBills', () {
    final now = DateTime.now();
    final bills = [
      Bill(id: 'b1', name: 'كهرباء', amount: 30, dueDate: now.add(const Duration(days: 5)), categoryId: 'utilities', accountId: 'a1'),
      Bill(id: 'b2', name: 'ماء', amount: 10, dueDate: now.subtract(const Duration(days: 2)), categoryId: 'utilities', accountId: 'a1'),
      Bill(id: 'b3', name: 'إنترنت', amount: 20, dueDate: now.add(const Duration(days: 1)), categoryId: 'internet', accountId: 'a1', paid: true),
    ];

    test('filters by name query', () {
      expect(filterBills(bills, query: 'كهرباء').map((b) => b.id), ['b1']);
    });

    test('unpaid status excludes paid bills', () {
      expect(filterBills(bills, status: BillStatus.unpaid).map((b) => b.id).toSet(), {'b1', 'b2'});
    });

    test('overdue status only includes unpaid bills past due date', () {
      expect(filterBills(bills, status: BillStatus.overdue).map((b) => b.id), ['b2']);
    });

    test('paid status only includes paid bills', () {
      expect(filterBills(bills, status: BillStatus.paid).map((b) => b.id), ['b3']);
    });

    test('sorts by due date ascending by default', () {
      final result = filterBills(bills);
      expect(result.map((b) => b.id), ['b2', 'b3', 'b1']);
    });
  });

  group('filterSubscriptions', () {
    final subscriptions = [
      Subscription(id: 's1', name: 'نتفلكس', amount: 10, nextPayment: DateTime(2026, 10, 1), categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly),
      Subscription(id: 's2', name: 'سبوتيفاي', amount: 5, nextPayment: DateTime(2026, 9, 20), categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly, active: false),
    ];

    test('filters by active status', () {
      expect(filterSubscriptions(subscriptions, status: SubscriptionStatus.active).map((s) => s.id), ['s1']);
    });

    test('filters by inactive status', () {
      expect(filterSubscriptions(subscriptions, status: SubscriptionStatus.inactive).map((s) => s.id), ['s2']);
    });

    test('sorts by next payment ascending by default', () {
      expect(filterSubscriptions(subscriptions).map((s) => s.id), ['s2', 's1']);
    });
  });
}
