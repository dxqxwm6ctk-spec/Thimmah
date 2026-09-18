import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/account_reconciliation.dart';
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
  group('computeReconciliationDiff', () {
    test('a balanced account has zero difference and no adjustment type', () {
      final finance = FinanceSnapshot(accounts: const [Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 100)]);
      final diff = computeReconciliationDiff(finance: finance, accountId: 'a1', actualBalance: 100);
      expect(diff.isBalanced, isTrue);
      expect(diff.adjustmentType, isNull);
      expect(diff.difference, 0);
    });

    test('actual balance higher than recorded suggests an income adjustment', () {
      final finance = FinanceSnapshot(accounts: const [Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 100)]);
      final diff = computeReconciliationDiff(finance: finance, accountId: 'a1', actualBalance: 150);
      expect(diff.isBalanced, isFalse);
      expect(diff.adjustmentType, FinanceTransactionType.income);
      expect(diff.adjustmentAmount, 50);
    });

    test('actual balance lower than recorded suggests an expense adjustment', () {
      final finance = FinanceSnapshot(accounts: const [Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 100)]);
      final diff = computeReconciliationDiff(finance: finance, accountId: 'a1', actualBalance: 70);
      expect(diff.isBalanced, isFalse);
      expect(diff.adjustmentType, FinanceTransactionType.expense);
      expect(diff.adjustmentAmount, 30);
    });

    test('a difference under one cent counts as balanced (floating point tolerance)', () {
      final finance = FinanceSnapshot(accounts: const [Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 100)]);
      final diff = computeReconciliationDiff(finance: finance, accountId: 'a1', actualBalance: 100.005);
      expect(diff.isBalanced, isTrue);
    });
  });

  group('FinanceController.reconcileAccount', () {
    late OpsFinanceRepository repo;
    late FinanceController controller;

    setUp(() async {
      repo = OpsFinanceRepository();
      controller = FinanceController(repo);
      await controller.load();
      await controller.addAccount(name: 'كاش', type: AccountType.cash, openingBalance: 100);
    });

    FinanceSnapshot get() => controller.state.value!;

    test('creates an income adjustment transaction when actual balance is higher', () async {
      final accountId = get().accounts.single.id;
      await controller.reconcileAccount(accountId: accountId, actualBalance: 150);

      final transaction = get().transactions.single;
      expect(transaction.type, FinanceTransactionType.income);
      expect(transaction.amount, 50);
      expect(transaction.categoryId, reconciliationCategoryId);
      expect(transaction.accountId, accountId);
    });

    test('creates an expense adjustment transaction when actual balance is lower', () async {
      final accountId = get().accounts.single.id;
      await controller.reconcileAccount(accountId: accountId, actualBalance: 60);

      final transaction = get().transactions.single;
      expect(transaction.type, FinanceTransactionType.expense);
      expect(transaction.amount, 40);
      expect(transaction.categoryId, reconciliationCategoryId);
    });

    test('does not create any transaction when the account is already balanced', () async {
      final accountId = get().accounts.single.id;
      await controller.reconcileAccount(accountId: accountId, actualBalance: 100);
      expect(get().transactions, isEmpty);
    });

    test('never modifies or removes existing transactions — only adds an adjustment', () async {
      final accountId = get().accounts.single.id;
      await controller.addTransaction(amount: 20, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId);
      final originalTransaction = get().transactions.single;

      await controller.reconcileAccount(accountId: accountId, actualBalance: 200);

      expect(get().transactions, hasLength(2));
      expect(get().transactions.any((item) => item.id == originalTransaction.id && item.amount == originalTransaction.amount), isTrue,
          reason: 'reconciliation must be additive — it never rewrites history');
    });

    test('rejects reconciling a non-existent account', () async {
      expect(() => controller.reconcileAccount(accountId: 'ghost', actualBalance: 100), throwsA(isA<FormatException>()));
    });

    test('the adjustment brings the recorded balance in line with the actual balance', () async {
      final accountId = get().accounts.single.id;
      await controller.reconcileAccount(accountId: accountId, actualBalance: 250);
      expect(get().balanceFor(accountId), 250);
    });
  });
}
