import 'finance_models.dart';

enum TransactionSort { dateDesc, dateAsc, amountDesc, amountAsc }

/// نفس فكرة `filterPeople` بمجال الأشخاص — دالة نقية قابلة لإعادة
/// الاستخدام بدل تكرار منطق البحث والفلترة بكل شاشة مالية.
List<FinanceTransaction> filterTransactions(
  Iterable<FinanceTransaction> transactions, {
  String query = '',
  FinanceTransactionType? type,
  String? categoryId,
  String? accountId,
  DateTime? from,
  DateTime? to,
  double? minAmount,
  double? maxAmount,
  TransactionSort sort = TransactionSort.dateDesc,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  final filtered = transactions.where((item) {
    final matchesQuery = normalizedQuery.isEmpty || item.note.toLowerCase().contains(normalizedQuery);
    final matchesType = type == null || item.type == type;
    final matchesCategory = categoryId == null || item.categoryId == categoryId;
    final matchesAccount = accountId == null || item.accountId == accountId || item.toAccountId == accountId;
    final matchesFrom = from == null || !item.date.isBefore(DateTime(from.year, from.month, from.day));
    final matchesTo = to == null || !item.date.isAfter(DateTime(to.year, to.month, to.day, 23, 59, 59));
    final matchesMin = minAmount == null || item.amount >= minAmount;
    final matchesMax = maxAmount == null || item.amount <= maxAmount;
    return matchesQuery && matchesType && matchesCategory && matchesAccount && matchesFrom && matchesTo && matchesMin && matchesMax;
  }).toList();
  filtered.sort(_transactionComparator(sort));
  return filtered;
}

int Function(FinanceTransaction, FinanceTransaction) _transactionComparator(TransactionSort sort) => switch (sort) {
  TransactionSort.dateDesc => (a, b) => b.date.compareTo(a.date),
  TransactionSort.dateAsc => (a, b) => a.date.compareTo(b.date),
  TransactionSort.amountDesc => (a, b) => b.amount.compareTo(a.amount),
  TransactionSort.amountAsc => (a, b) => a.amount.compareTo(b.amount),
};

enum BillStatus { all, unpaid, paid, overdue }
enum BillSort { dueDateAsc, dueDateDesc, amountDesc, amountAsc }

List<Bill> filterBills(
  Iterable<Bill> bills, {
  String query = '',
  BillStatus status = BillStatus.all,
  String? categoryId,
  BillSort sort = BillSort.dueDateAsc,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  final now = DateTime.now();
  final filtered = bills.where((item) {
    final matchesQuery = normalizedQuery.isEmpty || item.name.toLowerCase().contains(normalizedQuery);
    final matchesCategory = categoryId == null || item.categoryId == categoryId;
    final matchesStatus = switch (status) {
      BillStatus.all => true,
      BillStatus.unpaid => !item.paid,
      BillStatus.paid => item.paid,
      BillStatus.overdue => !item.paid && item.dueDate.isBefore(now),
    };
    return matchesQuery && matchesCategory && matchesStatus;
  }).toList();
  filtered.sort(switch (sort) {
    BillSort.dueDateAsc => (a, b) => a.dueDate.compareTo(b.dueDate),
    BillSort.dueDateDesc => (a, b) => b.dueDate.compareTo(a.dueDate),
    BillSort.amountDesc => (a, b) => b.amount.compareTo(a.amount),
    BillSort.amountAsc => (a, b) => a.amount.compareTo(b.amount),
  });
  return filtered;
}

enum SubscriptionStatus { all, active, inactive }
enum SubscriptionSort { nextPaymentAsc, nextPaymentDesc, amountDesc, amountAsc }

List<Subscription> filterSubscriptions(
  Iterable<Subscription> subscriptions, {
  String query = '',
  SubscriptionStatus status = SubscriptionStatus.all,
  Recurrence? recurrence,
  String? categoryId,
  SubscriptionSort sort = SubscriptionSort.nextPaymentAsc,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  final filtered = subscriptions.where((item) {
    final matchesQuery = normalizedQuery.isEmpty || item.name.toLowerCase().contains(normalizedQuery);
    final matchesCategory = categoryId == null || item.categoryId == categoryId;
    final matchesRecurrence = recurrence == null || item.recurrence == recurrence;
    final matchesStatus = switch (status) {
      SubscriptionStatus.all => true,
      SubscriptionStatus.active => item.active,
      SubscriptionStatus.inactive => !item.active,
    };
    return matchesQuery && matchesCategory && matchesRecurrence && matchesStatus;
  }).toList();
  filtered.sort(switch (sort) {
    SubscriptionSort.nextPaymentAsc => (a, b) => a.nextPayment.compareTo(b.nextPayment),
    SubscriptionSort.nextPaymentDesc => (a, b) => b.nextPayment.compareTo(a.nextPayment),
    SubscriptionSort.amountDesc => (a, b) => b.amount.compareTo(a.amount),
    SubscriptionSort.amountAsc => (a, b) => a.amount.compareTo(b.amount),
  });
  return filtered;
}
