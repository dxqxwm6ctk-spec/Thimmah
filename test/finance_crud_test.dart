import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';

/// يسجّل كل عملية مستودع ليثبت إنها دقيقة لا كتابة كاملة.
class OpsFinanceRepository implements FinanceRepository {
  FinanceSnapshot snapshot = const FinanceSnapshot();
  final List<String> ops = [];

  @override
  Future<FinanceSnapshot> load() async => snapshot;
  @override
  Future<void> save(FinanceSnapshot s) async { ops.add('save'); snapshot = s; }
  @override
  Future<void> saveMeta(FinanceSnapshot s) async { ops.add('saveMeta'); snapshot = s; }
  @override
  Future<void> upsertRecord(FinanceCollection c, String id, Map<String, dynamic> d, {DateTime? expectedUpdatedAt}) async {
    ops.add('upsert:${c.name}');
  }
  @override
  Future<void> deleteRecord(FinanceCollection c, String id) async { ops.add('delete:${c.name}'); }
}

void main() {
  late OpsFinanceRepository repo;
  late FinanceController controller;

  setUp(() async {
    repo = OpsFinanceRepository();
    controller = FinanceController(repo);
    await controller.load();
    repo.ops.clear();
  });

  FinanceSnapshot get() => controller.state.value!;

  test('account create goes to meta only', () async {
    await controller.addAccount(name: 'كاش', type: AccountType.cash, openingBalance: 100);
    expect(repo.ops, ['saveMeta']);
    expect(get().accounts.single.name, 'كاش');
  });

  test('budget and goal create go to meta only', () async {
    await controller.addBudget(categoryId: 'food', amount: 200);
    await controller.addGoal(name: 'سفر', target: 1000, deadline: DateTime(2027));
    expect(repo.ops, ['saveMeta', 'saveMeta', 'saveMeta']);
    expect(get().budgets.single.amount, 200);
    expect(get().goals.single.name, 'سفر');
  });

  test('budget update and delete each write meta only', () async {
    await controller.addBudget(categoryId: 'food', amount: 200);
    final budget = get().budgets.single;
    repo.ops.clear();

    await controller.updateBudget(Budget(id: budget.id, categoryId: 'food', amount: 300, month: budget.month));
    expect(get().budgets.single.amount, 300);

    await controller.deleteBudget(budget.id);
    expect(get().budgets, isEmpty);
    expect(repo.ops, ['saveMeta', 'saveMeta']);
  });

  test('budget update rejects non-existent id and non-positive amount', () async {
    await controller.addBudget(categoryId: 'food', amount: 200);
    final budget = get().budgets.single;
    expect(() => controller.updateBudget(Budget(id: 'ghost', categoryId: 'food', amount: 50, month: budget.month)),
        throwsA(isA<FormatException>()));
    expect(() => controller.updateBudget(Budget(id: budget.id, categoryId: 'food', amount: 0, month: budget.month)),
        throwsA(isA<FormatException>()));
  });

  test('budget tracks spending against expenses in the same category and month', () async {
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = get().accounts.single.id;
    final month = DateTime(2026, 9);
    await controller.addBudget(categoryId: 'food', amount: 100, month: month);
    await controller.addTransaction(amount: 30, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId, date: DateTime(2026, 9, 5));
    await controller.addTransaction(amount: 90, type: FinanceTransactionType.expense, categoryId: 'other', accountId: accountId, date: DateTime(2026, 9, 5));
    await controller.addTransaction(amount: 40, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId, date: DateTime(2026, 8, 5));

    final snapshot = get();
    final budget = snapshot.budgets.single;
    expect(snapshot.spentFor(budget), 30, reason: 'only same category and month should count');
    expect(snapshot.remainingFor(budget), 70);
    expect(snapshot.isOverBudget(budget), isFalse);
  });

  test('budget flags over-budget once spending exceeds the amount', () async {
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = get().accounts.single.id;
    final month = DateTime(2026, 9);
    await controller.addBudget(categoryId: 'food', amount: 50, month: month);
    await controller.addTransaction(amount: 70, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId, date: DateTime(2026, 9, 10));

    final snapshot = get();
    final budget = snapshot.budgets.single;
    expect(snapshot.isOverBudget(budget), isTrue);
    expect(snapshot.remainingFor(budget), 0, reason: 'remaining clamps at zero, does not go negative');
    expect(snapshot.percentUsedFor(budget), greaterThan(1));
  });

  test('transaction create/update/delete each write one record', () async {
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    repo.ops.clear();

    await controller.addTransaction(amount: 50, type: FinanceTransactionType.expense,
        categoryId: 'c', accountId: get().accounts.single.id);
    expect(repo.ops, ['saveMeta', 'upsert:transactions']);

    final tx = get().transactions.single;
    await controller.updateTransaction(FinanceTransaction(id: tx.id, amount: 75,
        type: tx.type, categoryId: tx.categoryId, accountId: tx.accountId, date: tx.date));
    expect(get().transactions.single.amount, 75);

    await controller.deleteTransaction(tx.id);
    expect(get().transactions, isEmpty);
    expect(repo.ops, ['saveMeta', 'upsert:transactions', 'upsert:transactions', 'delete:transactions']);
  });

  test('legacy transaction category labels resolve to UUID categories', () async {
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = get().accounts.single.id;

    await controller.addTransaction(
      amount: 0.5,
      type: FinanceTransactionType.expense,
      categoryId: 'other',
      accountId: accountId,
    );

    final transaction = get().transactions.single;
    expect(transaction.categoryId, isNot('other'));
    expect(get().categories.any((item) => item.id == transaction.categoryId), isTrue);
  });

  test('bill create/update/delete each write one record', () async {
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = get().accounts.single.id;
    repo.ops.clear();

    await controller.addBill(name: 'كهرباء', amount: 30, dueDate: DateTime(2026, 10), accountId: accountId);
    final bill = get().bills.single;
    expect(bill.name, 'كهرباء');

    await controller.updateBill(Bill(id: bill.id, name: 'كهرباء معدّلة', amount: 45,
        dueDate: bill.dueDate, categoryId: bill.categoryId, accountId: bill.accountId, paid: true));
    expect(get().bills.single.amount, 45);
    expect(get().bills.single.paid, isTrue);

    await controller.deleteBill(bill.id);
    expect(get().bills, isEmpty);
    expect(repo.ops, ['saveMeta', 'upsert:bills', 'upsert:bills', 'delete:bills']);
  });

  test('bill default category resolves to a UUID category', () async {
    await controller.addAccount(name: 'ك', type: AccountType.cash);

    await controller.addBill(
      name: 'فواتير',
      amount: 13.5,
      dueDate: DateTime(2026, 10),
      accountId: get().accounts.single.id,
    );

    final bill = get().bills.single;
    expect(bill.categoryId, isNot('bills'));
    expect(get().categories.any((item) => item.id == bill.categoryId), isTrue);
  });

  test('goal delete and completion update meta snapshot', () async {
    await controller.addGoal(name: 'سفر', target: 200, deadline: DateTime(2027));
    final goal = get().goals.single;
    repo.ops.clear();

    await controller.updateGoal(Goal(id: goal.id, name: 'سفر', targetAmount: 250, currentAmount: 100, deadline: goal.deadline));
    expect(get().goals.single.currentAmount, 100);
    expect(get().goals.single.targetAmount, 250);

    await controller.completeGoal(goal.id);
    expect(get().goals.single.currentAmount, 250);
    expect(get().goals.single.remaining, 0);

    await controller.deleteGoal(goal.id);
    expect(get().goals, isEmpty);
    expect(repo.ops, ['saveMeta', 'saveMeta', 'saveMeta']);
  });

  test('subscription create/update/delete each write one record', () async {
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = get().accounts.single.id;
    repo.ops.clear();

    await controller.addSubscription(name: 'نتفلكس', amount: 10,
        nextPayment: DateTime(2026, 10), accountId: accountId);
    final sub = get().subscriptions.single;

    await controller.updateSubscription(Subscription(id: sub.id, name: 'نتفلكس',
        amount: 15, nextPayment: sub.nextPayment, categoryId: sub.categoryId,
        accountId: sub.accountId, recurrence: Recurrence.monthly, active: false));
    expect(get().subscriptions.single.amount, 15);
    expect(get().subscriptions.single.active, isFalse);

    await controller.deleteSubscription(sub.id);
    expect(get().subscriptions, isEmpty);
    expect(repo.ops, ['saveMeta', 'upsert:subscriptions', 'upsert:subscriptions', 'delete:subscriptions']);
  });

  test('no full save() during ordinary editing', () async {
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = get().accounts.single.id;
    await controller.addTransaction(amount: 5, type: FinanceTransactionType.expense,
        categoryId: 'c', accountId: accountId);
    await controller.addBill(name: 'ماء', amount: 8, dueDate: DateTime(2026, 11), accountId: accountId);
    await controller.addBudget(categoryId: 'c', amount: 100);
    expect(repo.ops.contains('save'), isFalse,
        reason: 'الكتابة الكاملة للاستعادة فقط');
  });

  test('generated ids are unique across many records', () async {
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = get().accounts.single.id;
    for (var i = 0; i < 200; i++) {
      await controller.addTransaction(amount: 1, type: FinanceTransactionType.expense,
          categoryId: 'c', accountId: accountId);
    }
    expect(get().transactions.map((t) => t.id).toSet().length, 200);
  });

  test('invalid input is rejected', () async {
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = get().accounts.single.id;
    expect(() => controller.addTransaction(amount: 0, type: FinanceTransactionType.expense,
        categoryId: 'c', accountId: accountId), throwsA(isA<FormatException>()));
    expect(() => controller.addBill(name: '', amount: 5, dueDate: DateTime(2026), accountId: accountId),
        throwsA(isA<FormatException>()));
    expect(() => controller.updateBill(Bill(id: 'ghost', name: 'x', amount: 1,
        dueDate: DateTime(2026), categoryId: 'c', accountId: accountId)),
        throwsA(isA<FormatException>()));
  });
}
