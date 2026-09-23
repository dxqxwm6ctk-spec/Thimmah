import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/core/audit/audit_entry.dart';
import 'package:thimmah/core/audit/audit_repository.dart';
import 'package:thimmah/core/audit/local_audit_repository.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/people/domain/people_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';

/// مستودع تدقيق بالذاكرة — بيثبت الترتيب والسقف بلا تبعية على
/// SharedPreferences أو Supabase.
class MemoryAuditRepository implements AuditRepository {
  final List<AuditEntry> entries = [];

  @override
  Future<void> record(AuditEntry entry) async => entries.insert(0, entry);

  @override
  Future<List<AuditEntry>> loadHistory() async => List.unmodifiable(entries);
}

/// مستودع تدقيق بيفشل دايماً — يثبت إن فشل التدقيق ما بيوقف العملية
/// المالية الأصلية (`AuditRepository.record` موثّق إنه ما لازم يرمي
/// بشكل يوقف الاستدعاء، والـcontrollers بتتجاهل الفشل عمداً بـ`catchError`).
class FailingAuditRepository implements AuditRepository {
  int recordAttempts = 0;
  @override
  Future<void> record(AuditEntry entry) async {
    recordAttempts++;
    throw Exception('فشل الشبكة');
  }

  @override
  Future<List<AuditEntry>> loadHistory() async => [];
}

class MemoryPeopleRepository implements PeopleRepository {
  MemoryPeopleRepository(this.people);
  List<Person> people;

  @override
  Future<List<Person>> loadPeople() async => people;
  @override
  Future<void> savePeople(List<Person> people) async => this.people = people;
  @override
  Future<void> upsertPerson(Person person) async {
    final index = people.indexWhere((item) => item.id == person.id);
    if (index < 0) {
      people = [...people, person];
    } else {
      final existing = people[index];
      existing.name = person.name;
      existing.initials = person.initials;
      existing.colorValue = person.colorValue;
      existing.updatedAt = person.updatedAt;
    }
  }

  @override
  Future<void> deletePerson(String personId) async => people = people.where((item) => item.id != personId).toList();

  @override
  Future<void> upsertTransaction(String personId, DebtTransaction transaction, {DateTime? expectedUpdatedAt}) async {
    final person = people.firstWhere((item) => item.id == personId);
    final index = person.transactions.indexWhere((item) => item.id == transaction.id);
    if (index < 0) {
      person.transactions.insert(0, transaction);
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

class MemoryFinanceRepository implements FinanceRepository {
  FinanceSnapshot snapshot = const FinanceSnapshot();
  @override
  Future<FinanceSnapshot> load() async => snapshot;
  @override
  Future<void> save(FinanceSnapshot s) async => snapshot = s;
  @override
  Future<void> saveMeta(FinanceSnapshot s) async => snapshot = s;
  @override
  Future<void> upsertRecord(FinanceCollection c, String id, Map<String, dynamic> d, {DateTime? expectedUpdatedAt}) async {}
  @override
  Future<void> deleteRecord(FinanceCollection c, String id) async {}
}

Person _person(String id, String name) => Person(id: id, name: name, initials: name.substring(0, 1), colorValue: 0xFFE3ECFF, transactions: []);

void main() {
  group('AuditEntry JSON round-trip', () {
    test('serializes and deserializes all fields, including optional metadata', () {
      final entry = AuditEntry(
        id: 'a1',
        action: AuditAction.updated,
        entityType: 'person',
        entityId: 'p1',
        event: AuditEvent.personRenamed,
        args: const {'from': 'أحمد', 'to': 'أحمد الجديد'},
        metadata: const {'amount': 42.5},
        createdAt: DateTime(2026, 9, 19, 10, 30),
      );
      final restored = AuditEntry.fromJson(entry.toJson());
      expect(restored.id, entry.id);
      expect(restored.action, entry.action);
      expect(restored.entityType, entry.entityType);
      expect(restored.entityId, entry.entityId);
      expect(restored.event, entry.event);
      expect(restored.args, entry.args);
      expect(restored.metadata, entry.metadata);
      expect(restored.createdAt, entry.createdAt);
    });

    test('round-trips with null metadata and null createdAt', () {
      const entry = AuditEntry(id: 'a2', action: AuditAction.deleted, entityType: 'account', entityId: 'acc1', event: AuditEvent.personDeleted);
      final restored = AuditEntry.fromJson(entry.toJson());
      expect(restored.metadata, isNull);
      expect(restored.createdAt, isNull);
    });
  });

  group('LocalAuditRepository', () {
    late SharedPreferences preferences;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      preferences = await SharedPreferences.getInstance();
    });

    test('records are returned newest-first', () async {
      final repository = LocalAuditRepository(preferences);
      await repository.record(AuditEntry(id: '1', action: AuditAction.created, entityType: 'person', entityId: 'p1', event: AuditEvent.personCreated, createdAt: DateTime(2026, 1, 1)));
      await repository.record(AuditEntry(id: '2', action: AuditAction.created, entityType: 'person', entityId: 'p2', event: AuditEvent.personCreated, createdAt: DateTime(2026, 1, 2)));
      await repository.record(AuditEntry(id: '3', action: AuditAction.created, entityType: 'person', entityId: 'p3', event: AuditEvent.personCreated, createdAt: DateTime(2026, 1, 3)));

      final history = await repository.loadHistory();
      expect(history.map((e) => e.id).toList(), ['3', '2', '1']);
    });

    test('caps stored history at 500 entries, dropping the oldest', () async {
      final repository = LocalAuditRepository(preferences);
      for (var i = 0; i < 501; i++) {
        await repository.record(AuditEntry(id: 'e$i', action: AuditAction.created, entityType: 'person', entityId: 'p$i', event: AuditEvent.personCreated));
      }
      final history = await repository.loadHistory();
      expect(history.length, 500);
      // أحدث سجل (e500) لازم يضل، وأقدم سجل (e0) لازم يطيح.
      expect(history.first.id, 'e500');
      expect(history.any((entry) => entry.id == 'e0'), isFalse);
    });

    test('persists across repository instances backed by the same preferences store', () async {
      final first = LocalAuditRepository(preferences);
      await first.record(AuditEntry(id: '1', action: AuditAction.settled, entityType: 'debtTransaction', entityId: 'd1', event: AuditEvent.debtSettled));

      final second = LocalAuditRepository(preferences);
      final history = await second.loadHistory();
      expect(history.single.id, '1');
    });

    test('an empty store returns an empty list, not an error', () async {
      final repository = LocalAuditRepository(preferences);
      expect(await repository.loadHistory(), isEmpty);
    });
  });

  group('PeopleController audit wiring', () {
    test('addPerson records a created entry', () async {
      final audit = MemoryAuditRepository();
      final controller = PeopleController(MemoryPeopleRepository([]), null, audit);
      await controller.load();
      await controller.addPerson('سارة');
      await Future<void>.delayed(Duration.zero);

      expect(audit.entries, hasLength(1));
      expect(audit.entries.single.action, AuditAction.created);
      expect(audit.entries.single.entityType, 'person');
      expect(audit.entries.single.args.values, contains('سارة'));
    });

    test('deletePerson records a deleted entry with the transaction count', () async {
      final audit = MemoryAuditRepository();
      final controller = PeopleController(MemoryPeopleRepository([_person('1', 'أحمد')]), null, audit);
      await controller.load();
      await controller.deletePerson('1');
      await Future<void>.delayed(Duration.zero);

      expect(audit.entries, hasLength(1));
      expect(audit.entries.single.action, AuditAction.deleted);
      expect(audit.entries.single.metadata?['transactionCount'], 0);
    });

    test('a full payment records a settled entry instead of a generic created one', () async {
      final audit = MemoryAuditRepository();
      final people = [
        Person(id: '1', name: 'أحمد', initials: 'أ', colorValue: 0xFFE3ECFF, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 100, date: DateTime(2026, 9, 1), direction: DebtDirection.owedToMe),
        ]),
      ];
      final controller = PeopleController(MemoryPeopleRepository(people), null, audit);
      await controller.load();
      await controller.addPayment(personId: '1', amount: 100);
      await Future<void>.delayed(Duration.zero);

      expect(audit.entries, hasLength(1));
      expect(audit.entries.single.action, AuditAction.settled);
    });

    test('a partial payment records a created entry, not settled', () async {
      final audit = MemoryAuditRepository();
      final people = [
        Person(id: '1', name: 'أحمد', initials: 'أ', colorValue: 0xFFE3ECFF, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 100, date: DateTime(2026, 9, 1), direction: DebtDirection.owedToMe),
        ]),
      ];
      final controller = PeopleController(MemoryPeopleRepository(people), null, audit);
      await controller.load();
      await controller.addPayment(personId: '1', amount: 30);
      await Future<void>.delayed(Duration.zero);

      expect(audit.entries.single.action, AuditAction.created);
    });

    test('a failing audit repository does not block the underlying mutation', () async {
      final audit = FailingAuditRepository();
      final controller = PeopleController(MemoryPeopleRepository([]), null, audit);
      await controller.load();

      // ما لازم ترمي — التسجيل بيفشل بصمت بالخلفية (catchError).
      await controller.addPerson('سارة');
      expect(controller.state.value!.single.name, 'سارة');
    });

    test('no audit repository configured (guest/local mode) is a safe no-op', () async {
      final controller = PeopleController(MemoryPeopleRepository([]));
      await controller.load();
      await controller.addPerson('سارة');
      expect(controller.state.value!.single.name, 'سارة');
    });
  });

  group('FinanceController audit wiring', () {
    test('addAccount records a created entry', () async {
      final audit = MemoryAuditRepository();
      final controller = FinanceController(MemoryFinanceRepository(), null, audit);
      await controller.load();
      await controller.addAccount(name: 'كاش', type: AccountType.cash);
      await Future<void>.delayed(Duration.zero);

      expect(audit.entries, hasLength(1));
      expect(audit.entries.single.action, AuditAction.created);
      expect(audit.entries.single.entityType, 'account');
    });

    test('addTransaction records a created entry with amount and type metadata', () async {
      final audit = MemoryAuditRepository();
      final controller = FinanceController(MemoryFinanceRepository(), null, audit);
      await controller.load();
      await controller.addAccount(name: 'كاش', type: AccountType.cash);
      final accountId = controller.state.value!.accounts.single.id;
      audit.entries.clear();

      await controller.addTransaction(amount: 50, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId);
      await Future<void>.delayed(Duration.zero);

      expect(audit.entries, hasLength(1));
      expect(audit.entries.single.entityType, 'financeTransaction');
      expect(audit.entries.single.metadata?['amount'], 50);
      expect(audit.entries.single.metadata?['type'], 'expense');
    });

    test('deleteTransaction records a deleted entry with the pre-deletion amount', () async {
      final audit = MemoryAuditRepository();
      final controller = FinanceController(MemoryFinanceRepository(), null, audit);
      await controller.load();
      await controller.addAccount(name: 'كاش', type: AccountType.cash);
      final accountId = controller.state.value!.accounts.single.id;
      await controller.addTransaction(amount: 20, type: FinanceTransactionType.income, categoryId: 'income', accountId: accountId);
      final transactionId = controller.state.value!.transactions.single.id;
      audit.entries.clear();

      await controller.deleteTransaction(transactionId);
      await Future<void>.delayed(Duration.zero);

      expect(audit.entries, hasLength(1));
      expect(audit.entries.single.action, AuditAction.deleted);
      expect(audit.entries.single.args.values.join(), contains('20'));
    });

    test('deleting an already-absent transaction id does not throw and records nothing', () async {
      final audit = MemoryAuditRepository();
      final controller = FinanceController(MemoryFinanceRepository(), null, audit);
      await controller.load();
      await controller.deleteTransaction('ghost');
      await Future<void>.delayed(Duration.zero);
      expect(audit.entries, isEmpty);
    });

    test('a failing audit repository does not block adding a transaction', () async {
      final audit = FailingAuditRepository();
      final controller = FinanceController(MemoryFinanceRepository(), null, audit);
      await controller.load();
      await controller.addAccount(name: 'كاش', type: AccountType.cash);
      final accountId = controller.state.value!.accounts.single.id;

      await controller.addTransaction(amount: 15, type: FinanceTransactionType.expense, categoryId: 'food', accountId: accountId);
      expect(controller.state.value!.transactions.single.amount, 15);
    });
  });
}
