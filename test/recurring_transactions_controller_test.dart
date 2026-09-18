import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';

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
  Future<void> upsertRecord(FinanceCollection c, String id, Map<String, dynamic> d, {DateTime? expectedUpdatedAt}) async { ops.add('upsert:${c.name}'); }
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
    await controller.addAccount(name: 'ك', type: AccountType.cash);
  });

  FinanceSnapshot get() => controller.state.value!;

  test('adding a recurring rule writes meta only', () async {
    final accountId = get().accounts.single.id;
    repo.ops.clear();
    await controller.addRecurringTransaction(name: 'راتب', amount: 500, type: FinanceTransactionType.income, categoryId: 'salary', accountId: accountId, recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1));
    expect(repo.ops.first, 'saveMeta');
    expect(get().recurringTransactions.single.name, 'راتب');
  });

  test('adding a recurring rule immediately materializes any already-due occurrences', () async {
    final accountId = get().accounts.single.id;
    await controller.addRecurringTransaction(name: 'راتب', amount: 500, type: FinanceTransactionType.income, categoryId: 'salary', accountId: accountId, recurrence: Recurrence.monthly, startDate: DateTime.now().subtract(const Duration(days: 1)));
    expect(get().transactions, hasLength(1));
    expect(get().transactions.single.amount, 500);
  });

  test('adding a recurring rule with a future start date materializes nothing yet', () async {
    final accountId = get().accounts.single.id;
    await controller.addRecurringTransaction(name: 'راتب', amount: 500, type: FinanceTransactionType.income, categoryId: 'salary', accountId: accountId, recurrence: Recurrence.monthly, startDate: DateTime.now().add(const Duration(days: 30)));
    expect(get().transactions, isEmpty);
  });

  test('rejects an empty name, non-positive amount, unknown account, or endDate before startDate', () async {
    final accountId = get().accounts.single.id;
    expect(() => controller.addRecurringTransaction(name: ' ', amount: 10, type: FinanceTransactionType.expense, categoryId: 'c', accountId: accountId, recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1)), throwsA(isA<FormatException>()));
    expect(() => controller.addRecurringTransaction(name: 'x', amount: 0, type: FinanceTransactionType.expense, categoryId: 'c', accountId: accountId, recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1)), throwsA(isA<FormatException>()));
    expect(() => controller.addRecurringTransaction(name: 'x', amount: 10, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'ghost', recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1)), throwsA(isA<FormatException>()));
    expect(() => controller.addRecurringTransaction(name: 'x', amount: 10, type: FinanceTransactionType.expense, categoryId: 'c', accountId: accountId, recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1), endDate: DateTime(2025, 1, 1)), throwsA(isA<FormatException>()));
  });

  test('deactivating a rule preserves already-generated transactions', () async {
    final accountId = get().accounts.single.id;
    await controller.addRecurringTransaction(name: 'راتب', amount: 500, type: FinanceTransactionType.income, categoryId: 'salary', accountId: accountId, recurrence: Recurrence.monthly, startDate: DateTime.now().subtract(const Duration(days: 1)));
    final generatedCount = get().transactions.length;
    final rule = get().recurringTransactions.single;

    await controller.deactivateRecurringTransaction(rule.id);

    expect(get().recurringTransactions.single.active, isFalse);
    expect(get().transactions, hasLength(generatedCount), reason: 'deactivating must not delete or alter transactions already generated');
  });

  test('deactivated rules generate no further transactions on reload', () async {
    final accountId = get().accounts.single.id;
    await controller.addRecurringTransaction(name: 'راتب', amount: 500, type: FinanceTransactionType.income, categoryId: 'salary', accountId: accountId, recurrence: Recurrence.daily, startDate: DateTime.now().subtract(const Duration(days: 5)));
    final rule = get().recurringTransactions.single;
    await controller.deactivateRecurringTransaction(rule.id);
    final countAfterDeactivate = get().transactions.length;

    await controller.load(); // يحاكي إعادة فتح التطبيق

    expect(get().transactions, hasLength(countAfterDeactivate));
  });

  test('deleting a rule removes only the rule, not its generated transactions', () async {
    final accountId = get().accounts.single.id;
    await controller.addRecurringTransaction(name: 'راتب', amount: 500, type: FinanceTransactionType.income, categoryId: 'salary', accountId: accountId, recurrence: Recurrence.monthly, startDate: DateTime.now().subtract(const Duration(days: 1)));
    final transactionCountBefore = get().transactions.length;
    final rule = get().recurringTransactions.single;

    await controller.deleteRecurringTransaction(rule.id);

    expect(get().recurringTransactions, isEmpty);
    expect(get().transactions, hasLength(transactionCountBefore));
  });

  test('reloading repeatedly never duplicates generated transactions', () async {
    final accountId = get().accounts.single.id;
    await controller.addRecurringTransaction(name: 'اشتراك', amount: 20, type: FinanceTransactionType.expense, categoryId: 'c', accountId: accountId, recurrence: Recurrence.daily, startDate: DateTime.now().subtract(const Duration(days: 3)));
    final countAfterFirstLoad = get().transactions.length;

    await controller.load();
    await controller.load();
    await controller.load();

    expect(get().transactions, hasLength(countAfterFirstLoad), reason: 'repeated loads (repeated app opens) must not regenerate already-materialized occurrences');
  });

  test('updateRecurringTransaction rejects an unknown rule id', () async {
    expect(
      () => controller.updateRecurringTransaction(RecurringTransaction(id: 'ghost', name: 'x', amount: 10, type: FinanceTransactionType.expense, categoryId: 'c', accountId: get().accounts.single.id, recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1))),
      throwsA(isA<FormatException>()),
    );
  });

  test('updateRecurringTransaction changes fields and can trigger materialization for a newly-active rule', () async {
    final accountId = get().accounts.single.id;
    await controller.addRecurringTransaction(name: 'x', amount: 10, type: FinanceTransactionType.expense, categoryId: 'c', accountId: accountId, recurrence: Recurrence.monthly, startDate: DateTime.now().add(const Duration(days: 30)));
    final rule = get().recurringTransactions.single;
    expect(get().transactions, isEmpty);

    await controller.updateRecurringTransaction(RecurringTransaction(id: rule.id, name: 'معدّل', amount: 15, type: rule.type, categoryId: rule.categoryId, accountId: rule.accountId, recurrence: rule.recurrence, startDate: DateTime.now().subtract(const Duration(days: 1))));

    expect(get().recurringTransactions.single.name, 'معدّل');
    expect(get().transactions, isNotEmpty, reason: 'moving the start date into the past should materialize the now-due occurrence');
  });
}
