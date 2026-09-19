import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/people/domain/people_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';

/// مستودع مالي بتقدر تتحكّم متى `load()` بترجع — يحاكي حدث Realtime
/// بطيء الوصول (شبكة، أو رد Postgres متأخر) بالتوازي مع كتابة متفائلة
/// محلية سريعة.
class DelayableFinanceRepository implements FinanceRepository {
  FinanceSnapshot snapshot = const FinanceSnapshot();
  Completer<void>? loadGate;

  @override
  Future<FinanceSnapshot> load() async {
    // بيلتقط اللقطة **لحظة الاستدعاء** — نفس سلوك استعلام Postgres
    // حقيقي بيبدأ بلحظة معيّنة، بغض النظر إنه الرد وصل متأخر. لو
    // قرأنا `snapshot` بعد فك القفل، كنا فعلياً نقرأ آخر حالة (مو
    // القديمة اللي المفروض هالتحميل "يشوفها")، وهذا بيخفي أي سباق حقيقي.
    final captured = snapshot;
    if (loadGate != null) await loadGate!.future;
    return captured;
  }

  @override
  Future<void> save(FinanceSnapshot s) async => snapshot = s;
  @override
  Future<void> saveMeta(FinanceSnapshot s) async => snapshot = s;
  @override
  Future<void> upsertRecord(FinanceCollection c, String id, Map<String, dynamic> d, {DateTime? expectedUpdatedAt}) async {}
  @override
  Future<void> deleteRecord(FinanceCollection c, String id) async {}
}

class DelayablePeopleRepository implements PeopleRepository {
  DelayablePeopleRepository(this.people);
  List<Person> people;
  Completer<void>? loadGate;

  @override
  Future<List<Person>> loadPeople() async {
    // نفس ملاحظة DelayableFinanceRepository.load(): نلتقط اللائحة لحظة
    // الاستدعاء، قبل الانتظار على البوابة.
    final captured = people;
    if (loadGate != null) await loadGate!.future;
    return captured;
  }

  @override
  Future<void> savePeople(List<Person> people) async => this.people = people;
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
  Future<void> deletePerson(String personId) async => people = people.where((item) => item.id != personId).toList();
  @override
  Future<void> upsertTransaction(String personId, DebtTransaction transaction, {DateTime? expectedUpdatedAt}) async {}
  @override
  Future<void> deleteTransaction(String personId, String transactionId) async {}
}

void main() {
  group('FinanceController — realtime reload vs. optimistic write race', () {
    test('a slow realtime-triggered load() started before a fast local write does not clobber it', () async {
      final repo = DelayableFinanceRepository();
      final controller = FinanceController(repo);
      await controller.load();

      // يحاكي حدث Realtime وصل ويبدأ `load()` — بس بيضل معلّق (شبكة بطيئة).
      final gate = Completer<void>();
      repo.loadGate = gate;
      final staleLoad = controller.load();

      // بالتوازي، كتابة متفائلة محلية سريعة بتخلص وتحدّث `state` فوراً.
      repo.loadGate = null; // الكتابة الجديدة ما لازم تستنى نفس البوابة
      await controller.addAccount(name: 'كاش', type: AccountType.cash);
      expect(controller.state.value!.accounts, hasLength(1));

      // هلق نفك القفل عن `load()` القديمة المعلّقة — كانت قرأت لقطة
      // فاضية (قبل إضافة الحساب) لأنها بدأت قبل الكتابة.
      gate.complete();
      await staleLoad;

      // لو ما في حماية جيل، هون كان `state` بيرجع لـ0 حسابات (نتيجة
      // `load()` القديمة القارئة لقطة فاضية) رغم إنه فعلياً في حساب
      // انضاف بعدها. الحماية لازم تمنع هالتراجع.
      expect(controller.state.value!.accounts, hasLength(1),
          reason: 'نتيجة load() القديمة ما لازم تمحي الكتابة الأحدث');
    });

    test('a slow realtime-triggered load() started after the local write correctly wins and reflects it', () async {
      final repo = DelayableFinanceRepository();
      final controller = FinanceController(repo);
      await controller.load();

      await controller.addAccount(name: 'كاش', type: AccountType.cash);
      expect(controller.state.value!.accounts, hasLength(1));

      // حدث Realtime بيوصل بعد الكتابة — `load()` هلق بيقرأ لقطة فيها
      // الحساب (لأن المستودع تحدّث فعلاً)، وهاد لازم يضل ينعكس عادي.
      await controller.load();
      expect(controller.state.value!.accounts, hasLength(1));
    });

    test('two overlapping realtime reloads: the stale first one never commits, even though it finishes last', () async {
      final repo = DelayableFinanceRepository();
      final controller = FinanceController(repo);
      await controller.load();

      // أول حدث Realtime بيوصل، يبدأ load()، وبيضل معلّق (شبكة بطيئة) —
      // بيلاحظ المستودع بحالته الحالية (فاضي، صفر حسابات).
      final firstGate = Completer<void>();
      repo.loadGate = firstGate;
      final firstLoad = controller.load();

      // قبل ما يخلص، المستودع يتغيّر (مثلاً جهاز تاني ضاف حساباً)، وحدث
      // Realtime ثاني بيوصل ويبدأ load() جديد بيقرأ الحالة الجديدة.
      repo.snapshot = FinanceSnapshot(accounts: [Account(id: 'a1', name: 'حساب من جهاز آخر', type: AccountType.cash, currency: 'JOD', openingBalance: 0)]);
      final secondGate = Completer<void>();
      repo.loadGate = secondGate;
      final secondLoad = controller.load();
      secondGate.complete();
      await secondLoad;
      expect(controller.state.value!.accounts, hasLength(1),
          reason: 'الحمل الثاني (الأحدث) لازم ينعكس فوراً');

      // الأول يخلص أخيراً (متأخر رغم إنه بدأ أول) — كان قرأ لقطة فاضية
      // قبل ما يتغيّر المستودع.
      firstGate.complete();
      await firstLoad;

      // النتيجة القديمة (فاضية) ما لازم تمحي نتيجة الحمل الأحدث، رغم
      // إنها خلصت بعده زمنياً.
      expect(controller.state.value!.accounts, hasLength(1),
          reason: 'نتيجة الحمل الأول القديمة ما لازم تكتب فوق نتيجة الحمل الأحدث');
    });
  });

  group('PeopleController — realtime reload vs. optimistic write race', () {
    test('a slow realtime-triggered load() started before a fast local write does not clobber it', () async {
      final repo = DelayablePeopleRepository([]);
      final controller = PeopleController(repo);
      await controller.load();

      final gate = Completer<void>();
      repo.loadGate = gate;
      final staleLoad = controller.load();

      repo.loadGate = null;
      await controller.addPerson('سارة');
      expect(controller.state.value, hasLength(1));

      gate.complete();
      await staleLoad;

      expect(controller.state.value, hasLength(1),
          reason: 'نتيجة load() القديمة ما لازم تمحي إضافة الشخص الأحدث');
    });

    test('a slow realtime-triggered load() started after the local write correctly wins and reflects it', () async {
      final repo = DelayablePeopleRepository([]);
      final controller = PeopleController(repo);
      await controller.load();

      await controller.addPerson('سارة');
      expect(controller.state.value, hasLength(1));

      await controller.load();
      expect(controller.state.value, hasLength(1));
    });

    test('a failed optimistic write rolls back to its own previous state even if a reload committed in between', () async {
      // ترتيب زمني: كتابة متفائلة تبدأ وتُحجب (شبكة بطيئة)، حدث Realtime
      // يبدأ ويخلص load() بالتوازي (بيانات لسا بلا الكتابة)، وبعدين
      // الكتابة الأصلية تفشل. النتيجة الصح: state يرجع لحالة ما قبل
      // الكتابة الفاشلة — رقم الجيل يمنع أي كتابة state قديمة (تراجع
      // ناجح أو نتيجة تحميل) من الكتابة فوق حالة أحدث.
      final repo = FailingWritePeopleRepository([_person('1', 'أحمد')]);
      final controller = PeopleController(repo);
      await controller.load();
      expect(controller.state.value, hasLength(1));

      repo.failNextUpsert = true;
      await expectLater(controller.addPerson('سارة'), throwsA(isA<Exception>()));

      // الكتابة فشلت — state لازم يرجع بالضبط لحالة "أحمد فقط" الأصلية،
      // بلا "سارة" الجزئية وبلا أي أثر من عملية load() تانية جرت بالنص.
      expect(controller.state.value!.map((p) => p.name), ['أحمد']);
    });
  });
}

Person _person(String id, String name) => Person(id: id, name: name, initials: name.substring(0, 1), colorValue: 0xFFE3ECFF, transactions: []);

/// مستودع بيقدر يفشل عند upsertPerson تحديداً — يحاكي فشل كتابة شبكة
/// حقيقي (RLS رفض، انقطاع اتصال) بدل نجاح دايم.
class FailingWritePeopleRepository implements PeopleRepository {
  FailingWritePeopleRepository(this.people);
  List<Person> people;
  bool failNextUpsert = false;

  @override
  Future<List<Person>> loadPeople() async => people;
  @override
  Future<void> savePeople(List<Person> people) async => this.people = people;
  @override
  Future<void> upsertPerson(Person person) async {
    if (failNextUpsert) {
      failNextUpsert = false;
      throw Exception('network failure');
    }
    people = [...people, person];
  }

  @override
  Future<void> deletePerson(String personId) async => people = people.where((item) => item.id != personId).toList();
  @override
  Future<void> upsertTransaction(String personId, DebtTransaction transaction, {DateTime? expectedUpdatedAt}) async {}
  @override
  Future<void> deleteTransaction(String personId, String transactionId) async {}
}
