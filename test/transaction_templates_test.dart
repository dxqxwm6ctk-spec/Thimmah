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

  test('adding a template writes meta only', () async {
    final accountId = get().accounts.single.id;
    repo.ops.clear();
    await controller.addTemplate(name: 'قهوة', amount: 3, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId);
    expect(repo.ops, ['saveMeta']);
    final template = get().templates.single;
    expect(template.name, 'قهوة');
    expect(template.amount, 3);
    expect(template.type, FinanceTransactionType.expense);
  });

  test('adding a template rejects an empty name or non-positive amount', () async {
    final accountId = get().accounts.single.id;
    expect(() => controller.addTemplate(name: '  ', amount: 3, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId), throwsA(isA<FormatException>()));
    expect(() => controller.addTemplate(name: 'قهوة', amount: 0, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId), throwsA(isA<FormatException>()));
    expect(get().templates, isEmpty);
  });

  test('deleting a template removes only that template', () async {
    final accountId = get().accounts.single.id;
    await controller.addTemplate(name: 'قهوة', amount: 3, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId);
    await controller.addTemplate(name: 'راتب', amount: 500, type: FinanceTransactionType.income, categoryId: 'salary', accountId: accountId);
    final toDelete = get().templates.first;

    await controller.deleteTemplate(toDelete.id);

    expect(get().templates, hasLength(1));
    expect(get().templates.single.id, isNot(toDelete.id));
  });

  test('creating a transaction from a template copies all its fields', () async {
    final accountId = get().accounts.single.id;
    await controller.addTemplate(name: 'قهوة', amount: 3.5, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId, note: 'قهوة الصباح');
    final template = get().templates.single;

    await controller.addTransactionFromTemplate(template);

    final transaction = get().transactions.single;
    expect(transaction.amount, 3.5);
    expect(transaction.type, FinanceTransactionType.expense);
    // معرّف تصنيف غير موجود بيتحوّل لتصنيف حقيقي بنفس الاسم (FinanceController._resolveCategoryId).
    expect(get().categoryFor(transaction.categoryId)?.name, 'food');
    expect(transaction.accountId, accountId);
    expect(transaction.note, 'قهوة الصباح');
  });

  test('creating a transaction from a template one-taps repeatedly without mutating the template', () async {
    final accountId = get().accounts.single.id;
    await controller.addTemplate(name: 'قهوة', amount: 3, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId);
    final template = get().templates.single;

    await controller.addTransactionFromTemplate(template);
    await controller.addTransactionFromTemplate(template);
    await controller.addTransactionFromTemplate(template);

    expect(get().transactions, hasLength(3));
    expect(get().templates, hasLength(1), reason: 'using a template must not consume or alter it');
    expect(get().transactions.map((t) => t.id).toSet(), hasLength(3), reason: 'each use must get a distinct id');
  });

  test('a template respects the same validation as a normal transaction (invalid account)', () async {
    const template = TransactionTemplate(id: 't1', name: 'قهوة', amount: 3, type: FinanceTransactionType.expense, categoryId: 'food', accountId: 'ghost-account');
    expect(() => controller.addTransactionFromTemplate(template), throwsA(isA<FormatException>()));
  });
}
