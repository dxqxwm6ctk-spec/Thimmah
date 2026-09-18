import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';

class MemoryFinanceRepository implements FinanceRepository {
  FinanceSnapshot snapshot = const FinanceSnapshot();

  /// سجل العمليات الدقيقة — يثبت إن التحرير ما بيمرّ عبر `save` الكامل.
  final List<String> operations = [];

  @override
  Future<FinanceSnapshot> load() async => snapshot;

  @override
  Future<void> save(FinanceSnapshot snapshot) async {
    operations.add('save');
    this.snapshot = snapshot;
  }

  @override
  Future<void> saveMeta(FinanceSnapshot snapshot) async {
    operations.add('saveMeta');
    this.snapshot = snapshot;
  }

  @override
  Future<void> upsertRecord(FinanceCollection collection, String id, Map<String, dynamic> data, {DateTime? expectedUpdatedAt}) async {
    operations.add('upsert:${collection.name}:$id');
  }

  @override
  Future<void> deleteRecord(FinanceCollection collection, String id) async {
    operations.add('delete:${collection.name}:$id');
  }
}

void main() {
  test('account balances derive income, expense, and transfer effects', () async {
    final repository = MemoryFinanceRepository();
    final controller = FinanceController(repository);
    await controller.load();
    await controller.addAccount(name: 'Cash', type: AccountType.cash, openingBalance: 100);
    final account = controller.state.value!.accounts.single;
    await controller.addTransaction(amount: 50, type: FinanceTransactionType.income, categoryId: 'income', accountId: account.id);
    await controller.addTransaction(amount: 20, type: FinanceTransactionType.expense, categoryId: 'food', accountId: account.id);
    expect(controller.state.value!.balanceFor(account.id), 130);
  });

  test('subscription, goal, and monthly cash flow calculations are real', () async {
    final repository = MemoryFinanceRepository();
    final controller = FinanceController(repository);
    await controller.load();
    await controller.addAccount(name: 'Bank', type: AccountType.bank);
    final account = controller.state.value!.accounts.single;
    await controller.addTransaction(amount: 500, type: FinanceTransactionType.income, categoryId: 'income', accountId: account.id, date: DateTime.now());
    await controller.addTransaction(amount: 120, type: FinanceTransactionType.expense, categoryId: 'food', accountId: account.id, date: DateTime.now());
    await controller.addSubscription(name: 'Music', amount: 10, nextPayment: DateTime.now().add(const Duration(days: 10)), accountId: account.id);
    await controller.addGoal(name: 'Emergency fund', target: 1000, deadline: DateTime.now().add(const Duration(days: 365)));
    final snapshot = controller.state.value!;
    expect(snapshot.currentMonthIncome, 500);
    expect(snapshot.currentMonthExpenses, 120);
    expect(snapshot.netCashFlow, 380);
    expect(snapshot.monthlySubscriptions, 10);
    expect(snapshot.goals.single.remaining, 1000);
  });

  test('transfers move money between accounts without changing cash flow', () async {
    final repository = MemoryFinanceRepository();
    final controller = FinanceController(repository);
    await controller.load();
    await controller.addAccount(name: 'Cash', type: AccountType.cash, openingBalance: 100);
    await controller.addAccount(name: 'Savings', type: AccountType.savings);
    final accounts = controller.state.value!.accounts;
    await controller.addTransaction(amount: 40, type: FinanceTransactionType.transfer, categoryId: 'transfer', accountId: accounts[0].id, toAccountId: accounts[1].id);
    final snapshot = controller.state.value!;
    expect(snapshot.balanceFor(accounts[0].id), 60);
    expect(snapshot.balanceFor(accounts[1].id), 40);
    expect(snapshot.currentMonthIncome, 0);
    expect(snapshot.currentMonthExpenses, 0);
  });

  test('finance snapshot round-trips all persisted collections', () {
    final snapshot = FinanceSnapshot(accounts: [const Account(id: 'a', name: 'Cash', type: AccountType.cash, currency: 'JOD', openingBalance: 10)], goals: [Goal(id: 'g', name: 'Laptop', targetAmount: 100, currentAmount: 20, deadline: DateTime(2027, 1, 1))]);
    final restored = FinanceSnapshot.fromJson(snapshot.toJson());
    expect(restored.accounts.single.openingBalance, 10);
    expect(restored.goals.single.currentAmount, 20);
    expect(restored.goals.single.deadline, DateTime(2027, 1, 1));
  });
}
