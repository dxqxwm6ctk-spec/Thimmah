import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/core/sync/local_data_migration.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/people/domain/people_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';

/// مستودع أشخاص بالذاكرة — نفس نمط `MemoryPeopleRepository` بـ
/// `people_controller_test.dart`، بس مستقل هون حتى ما نربط ملفات
/// الاختبار ببعض.
class MemoryPeopleRepository implements PeopleRepository {
  MemoryPeopleRepository([List<Person>? seed]) : people = seed ?? [];
  List<Person> people;

  @override
  Future<List<Person>> loadPeople() async => people;

  @override
  Future<void> savePeople(List<Person> value) async => people = value;

  @override
  Future<void> upsertPerson(Person person) async {
    final index = people.indexWhere((item) => item.id == person.id);
    if (index < 0) {
      people = [...people, person];
    } else {
      people[index] = person;
    }
  }

  @override
  Future<void> deletePerson(String personId) async {
    people = people.where((item) => item.id != personId).toList();
  }

  @override
  Future<void> upsertTransaction(String personId, DebtTransaction transaction, {DateTime? expectedUpdatedAt}) async {
    final person = people.firstWhere((item) => item.id == personId);
    final index = person.transactions.indexWhere((item) => item.id == transaction.id);
    if (index < 0) {
      person.transactions.add(transaction);
    } else {
      person.transactions[index] = transaction;
    }
  }

  @override
  Future<void> deleteTransaction(String personId, String transactionId) async {
    final person = people.firstWhere((item) => item.id == personId);
    person.transactions.removeWhere((item) => item.id == transactionId);
  }
}

/// مستودع مالي بالذاكرة — يكفي لاختبار `save`/`saveMeta`/`upsertRecord`
/// بلا اتصال Supabase حقيقي.
class MemoryFinanceRepository implements FinanceRepository {
  MemoryFinanceRepository([FinanceSnapshot? seed]) : snapshot = seed ?? const FinanceSnapshot();
  FinanceSnapshot snapshot;

  @override
  Future<FinanceSnapshot> load() async => snapshot;

  @override
  Future<void> save(FinanceSnapshot value) async => snapshot = value;

  @override
  Future<void> saveMeta(FinanceSnapshot value) async => snapshot = FinanceSnapshot(
        accounts: value.accounts,
        categories: value.categories,
        transactions: snapshot.transactions,
        bills: snapshot.bills,
        subscriptions: snapshot.subscriptions,
        budgets: value.budgets,
        goals: value.goals,
        templates: value.templates,
        recurringTransactions: value.recurringTransactions,
      );

  @override
  Future<void> upsertRecord(FinanceCollection collection, String id, Map<String, dynamic> data, {DateTime? expectedUpdatedAt}) async {
    switch (collection) {
      case FinanceCollection.transactions:
        final items = snapshot.transactions.where((item) => item.id != id).toList()..add(FinanceTransaction.fromJson(data));
        snapshot = FinanceSnapshot(accounts: snapshot.accounts, categories: snapshot.categories, transactions: items, bills: snapshot.bills, subscriptions: snapshot.subscriptions, budgets: snapshot.budgets, goals: snapshot.goals, templates: snapshot.templates, recurringTransactions: snapshot.recurringTransactions);
      case FinanceCollection.bills:
        final items = snapshot.bills.where((item) => item.id != id).toList()..add(Bill.fromJson(data));
        snapshot = FinanceSnapshot(accounts: snapshot.accounts, categories: snapshot.categories, transactions: snapshot.transactions, bills: items, subscriptions: snapshot.subscriptions, budgets: snapshot.budgets, goals: snapshot.goals, templates: snapshot.templates, recurringTransactions: snapshot.recurringTransactions);
      case FinanceCollection.subscriptions:
        final items = snapshot.subscriptions.where((item) => item.id != id).toList()..add(Subscription.fromJson(data));
        snapshot = FinanceSnapshot(accounts: snapshot.accounts, categories: snapshot.categories, transactions: snapshot.transactions, bills: snapshot.bills, subscriptions: items, budgets: snapshot.budgets, goals: snapshot.goals, templates: snapshot.templates, recurringTransactions: snapshot.recurringTransactions);
    }
  }

  @override
  Future<void> deleteRecord(FinanceCollection collection, String id) async {}
}

Person _person(String id, String name) => Person(id: id, name: name, initials: name.substring(0, 1), colorValue: 0xFFE3ECFF, transactions: [
      DebtTransaction(id: 'd$id', note: 'دين', amount: 10, date: DateTime(2026, 1, 1), direction: DebtDirection.owedToMe),
    ]);

void main() {
  group('SupabaseLocalDataMigration', () {
    test('checkCloudData reports false when the cloud account is empty', () async {
      final migration = SupabaseLocalDataMigration(
        localPeople: MemoryPeopleRepository(),
        localFinance: MemoryFinanceRepository(),
        cloudPeople: MemoryPeopleRepository(),
        cloudFinance: MemoryFinanceRepository(),
      );
      expect((await migration.checkCloudData()).hasCloudData, isFalse);
    });

    test('checkCloudData reports true when the cloud already has people', () async {
      final migration = SupabaseLocalDataMigration(
        localPeople: MemoryPeopleRepository(),
        localFinance: MemoryFinanceRepository(),
        cloudPeople: MemoryPeopleRepository([_person('1', 'سيف')]),
        cloudFinance: MemoryFinanceRepository(),
      );
      expect((await migration.checkCloudData()).hasCloudData, isTrue);
    });

    test('checkCloudData reports true when the cloud already has finance data', () async {
      final migration = SupabaseLocalDataMigration(
        localPeople: MemoryPeopleRepository(),
        localFinance: MemoryFinanceRepository(),
        cloudPeople: MemoryPeopleRepository(),
        cloudFinance: MemoryFinanceRepository(FinanceSnapshot(accounts: [Account(id: 'a1', name: 'نقد', type: AccountType.cash, currency: 'JOD', openingBalance: 50)])),
      );
      expect((await migration.checkCloudData()).hasCloudData, isTrue);
    });

    test('migrateToCloud copies local people and their transactions into an empty cloud account', () async {
      final localPeople = MemoryPeopleRepository([_person('1', 'سيف')]);
      final cloudPeople = MemoryPeopleRepository();
      final migration = SupabaseLocalDataMigration(
        localPeople: localPeople,
        localFinance: MemoryFinanceRepository(),
        cloudPeople: cloudPeople,
        cloudFinance: MemoryFinanceRepository(),
      );

      await migration.migrateToCloud();

      expect(cloudPeople.people, hasLength(1));
      expect(cloudPeople.people.single.name, 'سيف');
      expect(cloudPeople.people.single.transactions, hasLength(1));
    });

    test('migrateToCloud does not touch the local repository — it stays a backup', () async {
      final localPeople = MemoryPeopleRepository([_person('1', 'سيف')]);
      final migration = SupabaseLocalDataMigration(
        localPeople: localPeople,
        localFinance: MemoryFinanceRepository(),
        cloudPeople: MemoryPeopleRepository(),
        cloudFinance: MemoryFinanceRepository(),
      );

      await migration.migrateToCloud();

      expect(localPeople.people, hasLength(1), reason: 'المحلي لازم يضل موجود كنسخة احتياطية');
    });

    test('mergeIntoCloud keeps existing cloud records and adds only new local ones — cloud wins on id clash', () async {
      final cloudVersion = _person('shared', 'الاسم السحابي');
      final localVersion = _person('shared', 'الاسم المحلي'); // نفس الـid، قيمة مختلفة
      final localOnly = _person('local-only', 'شخص محلي فقط');

      final localPeople = MemoryPeopleRepository([cloudVersion, localOnly]..[0] = localVersion);
      final cloudPeople = MemoryPeopleRepository([cloudVersion]);
      final migration = SupabaseLocalDataMigration(
        localPeople: localPeople,
        localFinance: MemoryFinanceRepository(),
        cloudPeople: cloudPeople,
        cloudFinance: MemoryFinanceRepository(),
      );

      await migration.mergeIntoCloud();

      expect(cloudPeople.people, hasLength(2));
      final shared = cloudPeople.people.firstWhere((p) => p.id == 'shared');
      expect(shared.name, 'الاسم السحابي', reason: 'نفس المعرّف موجود بالطرفين — يفوز السحاب');
      expect(cloudPeople.people.any((p) => p.id == 'local-only'), isTrue, reason: 'السجل المحلي الجديد لازم ينضاف بلا ما يلمس السحاب');
    });

    test('mergeIntoCloud merges finance snapshots by id the same way', () async {
      final cloudAccount = Account(id: 'acc-1', name: 'حساب سحابي', type: AccountType.bank, currency: 'JOD', openingBalance: 100);
      final localOnlyAccount = Account(id: 'acc-2', name: 'حساب محلي', type: AccountType.cash, currency: 'JOD', openingBalance: 20);

      final localFinance = MemoryFinanceRepository(FinanceSnapshot(accounts: [cloudAccount, localOnlyAccount]));
      final cloudFinance = MemoryFinanceRepository(FinanceSnapshot(accounts: [cloudAccount]));
      final migration = SupabaseLocalDataMigration(
        localPeople: MemoryPeopleRepository(),
        localFinance: localFinance,
        cloudPeople: MemoryPeopleRepository(),
        cloudFinance: cloudFinance,
      );

      await migration.mergeIntoCloud();

      final result = await cloudFinance.load();
      expect(result.accounts.map((a) => a.id), containsAll(['acc-1', 'acc-2']));
    });
  });
}
