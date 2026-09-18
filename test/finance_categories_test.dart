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
  });

  FinanceSnapshot get() => controller.state.value!;

  test('adding a category writes meta only and defaults to active', () async {
    await controller.addCategory(name: 'طعام', type: FinanceCategoryType.expense);
    expect(repo.ops, ['saveMeta']);
    final category = get().categories.single;
    expect(category.name, 'طعام');
    expect(category.type, FinanceCategoryType.expense);
    expect(category.active, isTrue);
  });

  test('adding a category rejects an empty name', () async {
    expect(() => controller.addCategory(name: '  ', type: FinanceCategoryType.expense), throwsA(isA<FormatException>()));
    expect(get().categories, isEmpty);
  });

  test('updating a category rejects an unknown id', () async {
    expect(
      () => controller.updateCategory(const FinanceCategory(id: 'ghost', name: 'x', iconCode: 0, type: FinanceCategoryType.expense)),
      throwsA(isA<FormatException>()),
    );
  });

  test('updating a category changes its fields in place', () async {
    await controller.addCategory(name: 'طعام', type: FinanceCategoryType.expense);
    final category = get().categories.single;
    await controller.updateCategory(FinanceCategory(id: category.id, name: 'مطاعم', iconCode: category.iconCode, type: FinanceCategoryType.both, parentId: category.parentId, active: category.active));
    final updated = get().categories.single;
    expect(updated.name, 'مطاعم');
    expect(updated.type, FinanceCategoryType.both);
  });

  test('archiving a category marks it inactive without deleting it', () async {
    await controller.addCategory(name: 'ترفيه', type: FinanceCategoryType.expense);
    final category = get().categories.single;
    await controller.archiveCategory(category.id);
    expect(get().categories.single.active, isFalse);
    expect(get().categories.single.id, category.id, reason: 'archiving must not delete the record');
  });

  test('unarchiving restores a category to active', () async {
    await controller.addCategory(name: 'ترفيه', type: FinanceCategoryType.expense);
    final category = get().categories.single;
    await controller.archiveCategory(category.id);
    await controller.unarchiveCategory(category.id);
    expect(get().categories.single.active, isTrue);
  });

  test('archiving a category preserves its meaning on existing transactions', () async {
    await controller.addCategory(name: 'مواصلات', type: FinanceCategoryType.expense);
    final category = get().categories.single;
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = get().accounts.single.id;
    await controller.addTransaction(amount: 10, type: FinanceTransactionType.expense, categoryId: category.id, accountId: accountId);

    await controller.archiveCategory(category.id);

    // العملية القديمة لسا شايلة نفس categoryId — ما انمسحت ولا انغيّرت.
    expect(get().transactions.single.categoryId, category.id);
    expect(get().categories.single.active, isFalse);
  });

  test('archive and unarchive reject an unknown id', () async {
    expect(() => controller.archiveCategory('ghost'), throwsA(isA<FormatException>()));
    expect(() => controller.unarchiveCategory('ghost'), throwsA(isA<FormatException>()));
  });
}
