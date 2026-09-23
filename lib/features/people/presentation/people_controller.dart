import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audit/audit_entry.dart';
import '../../../core/audit/audit_providers.dart';
import '../../../core/audit/audit_repository.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/data/identifiers.dart';
import '../../../core/entitlement/sync_policy.dart';
import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/notifications/reminder_service.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/supabase/supabase_client.dart';
import '../data/supabase_people_repository.dart';
import '../data/local_people_repository.dart';
import '../domain/people_repository.dart';
import '../domain/person.dart';

final peopleRepositoryProvider = Provider<PeopleRepository>((ref) {
  final auth = ref.watch(authControllerProvider);
  final preferences = ref.watch(sharedPreferencesProvider);
  // لازم الثلاثة: مستخدم مسجّل، Supabase مهيّأ، وما فعّل «محلي فقط»
  // من الإعدادات. بلا فحص Supabase بينهار `supabaseClient` عند أول
  // قراءة لو ما انمرّرت المفاتيح؛ `syncPolicyProvider` بيغطّي
  // «محلي فقط» بمكان واحد بدل ما يتكرّر هون وبـ`finance_controller.dart`.
  final cloudReady = ref.watch(supabaseEnabledProvider) && isSupabaseReady;
  final wantsCloud = ref.watch(syncPolicyProvider).mode == StorageMode.cloud;
  return auth.status == AuthStatus.authenticated && cloudReady && wantsCloud
      ? SupabasePeopleRepository(auth.user!.uid)
      : LocalPeopleRepository(preferences);
});
final reminderServiceProvider = Provider<ReminderService>(
  (ref) => NoopReminderService(),
);

final peopleControllerProvider =
    StateNotifierProvider<PeopleController, AsyncValue<List<Person>>>((ref) {
      return PeopleController(
        ref.watch(peopleRepositoryProvider),
        ref.watch(reminderServiceProvider),
        ref.watch(auditRepositoryProvider),
      );
    });

class PeopleController extends StateNotifier<AsyncValue<List<Person>>> {
  PeopleController(this.repository, [ReminderService? reminders, AuditRepository? audit])
    : reminderService = reminders ?? NoopReminderService(),
      auditRepository = audit,
      super(const AsyncLoading()) {
    load();
  }

  final PeopleRepository repository;
  final ReminderService reminderService;
  final AuditRepository? auditRepository;

  /// عدّاد يتزايد مع كل عملية بتكتب `state` — الحماية من سباق التزامن
  /// اللي دخل مع المزامنة اللحظية (Sprint 8): `load()` ممكن ينطلق من
  /// حدث Realtime بالتوازي مع كتابة متفائلة محلية جارية (`addPerson`
  /// إلخ). بلا هالحماية، لو رجعت `load()` القديمة بعد ما الكتابة
  /// المحلية الأحدث خلّصت، بتكتب فوقها ببيانات قديمة بصمت.
  ///
  /// كل عملية بتاخد رقم جيلها عند البدء، وقبل ما تكتب `state` بتتأكد
  /// إنها لسا أحدث عملية انطلقت — غير هيك بتتجاهل نتيجتها (مش خطأ،
  /// عملية أحدث فازت وهاد المتوقّع).
  int _generation = 0;

  /// يسجّل فعلاً بسجل التدقيق — بلا ما يوقف العملية الأصلية لو فشل.
  /// سجل التدقيق مساعد لفهم تاريخ التعديلات، مش شرطاً لنجاح أي عملية
  /// مالية؛ فشل شبكة هون ما لازم يمنع المستخدم من تسجيل دَين.
  void _recordAudit(AuditAction action, {required String entityType, required String entityId, required AuditEvent event, Map<String, String> args = const {}, Map<String, dynamic>? metadata}) {
    final repository = auditRepository;
    if (repository == null) return;
    repository.record(AuditEntry(id: newId(), action: action, entityType: entityType, entityId: entityId, event: event, args: args, metadata: metadata, createdAt: DateTime.now())).catchError((_) {});
  }

  Future<void> load() async {
    final generation = ++_generation;
    try {
      final people = await repository.loadPeople();
      if (!mounted || generation != _generation) return;
      state = AsyncData(people);
    } catch (error, stackTrace) {
      if (!mounted || generation != _generation) return;
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> addPerson(String name) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw const FormatException('اكتب اسم الشخص');
    final people = _currentPeople();
    if (people.any((person) => person.name == cleanName)) {
      throw const FormatException('هذا الشخص موجود مسبقاً');
    }
    final person = Person(
      id: newId(),
      name: cleanName,
      initials: String.fromCharCode(cleanName.runes.first),
      colorValue: 0xFFE3ECFF,
      transactions: [],
      updatedAt: DateTime.now(),
    );
    await _mutate([...people, person], () => repository.upsertPerson(person));
    _recordAudit(AuditAction.created, entityType: 'person', entityId: person.id, event: AuditEvent.personCreated, args: {'name': person.name});
  }

  Future<void> replacePeople(List<Person> people) async {
    final ids = <String>{};
    for (final person in people) {
      if (person.id.isEmpty || !ids.add(person.id)) {
        throw const FormatException('ملف البيانات غير صالح');
      }
      for (final transaction in person.transactions) {
        if (transaction.amount <= 0) {
          throw const FormatException('ملف البيانات غير صالح');
        }
      }
    }
    final incomingIds = people.map((person) => person.id).toSet();
    for (final existing in _currentPeople()) {
      if (!incomingIds.contains(existing.id)) {
        await repository.deletePerson(existing.id);
      }
    }
    await _save(
      people.map((person) => Person.fromJson(person.toJson())).toList(),
    );
    for (final person in people) {
      for (final transaction in person.transactions) {
        await _syncReminder(transaction);
      }
    }
  }

  Future<void> updatePerson(String id, String name) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw const FormatException('اكتب اسم الشخص');
    final updated = _currentPeople();
    final person = _findPerson(updated, id);
    if (updated.any((item) => item.id != id && item.name == cleanName)) {
      throw const FormatException('هذا الشخص موجود مسبقاً');
    }
    final previousName = person.name;
    person.name = cleanName;
    person.initials = String.fromCharCode(cleanName.runes.first);
    person.updatedAt = DateTime.now();
    await _mutate(updated, () => repository.upsertPerson(person));
    _recordAudit(AuditAction.updated, entityType: 'person', entityId: person.id, event: AuditEvent.personRenamed, args: {'from': previousName, 'to': cleanName});
  }

  Future<void> deletePerson(String id) async {
    final people = _currentPeople();
    final person = _findPerson(people, id);
    for (final transaction in person.transactions) {
      await reminderService.cancel(transaction.id);
    }
    await _mutate(
      people.where((item) => item.id != id).toList(),
      () => repository.deletePerson(id),
    );
    _recordAudit(AuditAction.deleted, entityType: 'person', entityId: id, event: AuditEvent.personDeleted, args: {'name': person.name}, metadata: {'transactionCount': person.transactions.length});
  }

  Future<void> addDebt({
    required String personId,
    required double amount,
    required DebtDirection direction,
    String note = 'دين جديد',
    DateTime? dueDate,
    DateTime? reminderAt,
    bool reminderEnabled = false,
  }) async {
    if (amount <= 0) {
      throw const FormatException('المبلغ يجب أن يكون أكبر من صفر');
    }
    final people = _currentPeople();
    final person = _findPerson(people, personId);
    final transaction = DebtTransaction(
      id: newId(),
      note: note.trim().isEmpty ? 'دين جديد' : note.trim(),
      amount: amount,
      date: DateTime.now(),
      direction: direction,
      dueDate: dueDate,
      reminderAt: reminderAt,
      reminderEnabled: reminderEnabled,
      updatedAt: DateTime.now(),
    );
    person.transactions.insert(0, transaction);
    await _mutate(
      people,
      () => repository.upsertTransaction(personId, transaction),
    );
    await _syncReminder(transaction);
    // الاتجاه كرمز لا كنص مترجم — الترجمة بتصير وقت العرض
    // (`audit_summary.dart`).
    _recordAudit(AuditAction.created, entityType: 'debtTransaction', entityId: transaction.id, event: AuditEvent.debtCreated, args: {'name': person.name, 'direction': direction.name}, metadata: {'amount': amount, 'personId': personId});
  }

  Future<void> addPayment({
    required String personId,
    required double amount,
    String note = 'دفعة',
  }) async {
    if (amount <= 0) {
      throw const FormatException('المبلغ يجب أن يكون أكبر من صفر');
    }
    final people = _currentPeople();
    final person = _findPerson(people, personId);
    if (amount > person.remainingBalance + 0.01) {
      throw const FormatException('المبلغ أكبر من المتبقي');
    }
    final direction = person.balance >= 0
        ? DebtDirection.owedToMe
        : DebtDirection.owedByMe;
    final payment = DebtTransaction(
      id: newId(),
      note: note.trim().isEmpty ? 'دفعة' : note.trim(),
      amount: amount,
      date: DateTime.now(),
      direction: direction,
      kind: TransactionKind.payment,
      updatedAt: DateTime.now(),
    );
    person.transactions.insert(0, payment);
    await _mutate(
      people,
      () => repository.upsertTransaction(personId, payment),
    );
    final settled = person.isSettled;
    _recordAudit(
      settled ? AuditAction.settled : AuditAction.created,
      entityType: 'debtTransaction',
      entityId: payment.id,
      event: settled ? AuditEvent.debtSettled : AuditEvent.paymentRecorded,
      args: {'name': person.name},
      metadata: {'amount': amount, 'personId': personId},
    );
  }

  Future<void> updateTransactionSchedule({
    required String personId,
    required String transactionId,
    DateTime? dueDate,
    DateTime? reminderAt,
    bool reminderEnabled = false,
  }) async {
    final people = _currentPeople();
    final person = _findPerson(people, personId);
    final index = person.transactions.indexWhere(
      (item) => item.id == transactionId,
    );
    if (index < 0) throw const FormatException('العملية غير موجودة');
    final current = person.transactions[index];
    final updated = current.copyWith(
      dueDate: dueDate,
      reminderAt: reminderAt,
      reminderEnabled: reminderEnabled,
      clearDueDate: dueDate == null,
      clearReminderAt: reminderAt == null,
      updatedAt: DateTime.now(),
    );
    person.transactions[index] = updated;
    // `expectedUpdatedAt` هو شرط التزامن: لو تعدّلت العملية من جهاز آخر
    // بعد ما قرأناها، بترتمي ConcurrentModificationConflict وما بتنكتب.
    await _mutate(
      people,
      () => repository.upsertTransaction(
        personId,
        updated,
        expectedUpdatedAt: current.updatedAt,
      ),
    );
    await _syncReminder(updated);
  }

  Future<void> _syncReminder(DebtTransaction transaction) async {
    if (!transaction.reminderEnabled ||
        transaction.reminderAt == null ||
        transaction.reminderAt!.isBefore(DateTime.now())) {
      await reminderService.cancel(transaction.id);
      return;
    }
    await reminderService.schedule(
      id: transaction.id,
      title: 'ذمّتي',
      body: transaction.note,
      at: transaction.reminderAt!,
    );
  }

  List<Person> _currentPeople() =>
      state.valueOrNull
          ?.map((person) => Person.fromJson(person.toJson()))
          .toList() ??
      [];

  Person _findPerson(List<Person> people, String id) {
    for (final person in people) {
      if (person.id == id) return person;
    }
    throw const FormatException('الشخص غير موجود');
  }

  /// ينفّذ عملية مستودع دقيقة ويحدّث الحالة، ويرجّع الحالة السابقة لو فشلت.
  ///
  /// بديل `_save(wholeList)` اللي كان يعيد كتابة كل البيانات عند أي تعديل.
  Future<void> _mutate(
    List<Person> next,
    Future<void> Function() operation,
  ) async {
    final generation = ++_generation;
    final previous = state;
    try {
      await operation();
      // عملية أحدث (كتابة تانية، أو `load()` من حدث Realtime) بدأت
      // وخلصت أثناء ما كنا ننتظر — هالنتيجة صارت قديمة، منتجاهلها بلا
      // ما نلمس `state` حتى ما نرجّعها للخلف فوق نتيجة أحدث. `mounted`
      // بيحمي من حالة ثانية: الكونترولر تصرّف (dispose) أثناء الانتظار
      // — كتابة `state` بعدها بترمي "Bad state: used after dispose".
      if (!mounted || generation != _generation) return;
      state = AsyncData(next);
    } catch (error, stackTrace) {
      if (mounted && generation == _generation) state = previous;
      // بلا هالسطر، فشل كتابة سحابية (RLS، شبكة، توكن منتهي) كان بيختفي
      // كلياً — الواجهة بتعرض رسالة عامة والمستخدم ما إله طريقة يشوف
      // السبب الحقيقي، ولا إحنا. Crashlytics بيلتقط الاستثناء الفعلي.
      reportSyncFailure('PeopleController._mutate', error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// كتابة المجموعة كاملة — **لاستعادة النسخة الاحتياطية فقط**.
  ///
  /// ممنوع استعمالها بالتحرير العادي: هي اللي كانت تعيد كتابة الشجرة
  /// كلها عند أي تعديل، وتفقد تعديلات الأجهزة الأخرى. للتحرير استعمل
  /// [_mutate] مع عملية مستودع دقيقة.
  Future<void> _save(List<Person> people) async {
    final generation = ++_generation;
    final previous = state;
    state = const AsyncLoading();
    try {
      await repository.savePeople(people);
      if (!mounted || generation != _generation) return;
      state = AsyncData(people);
    } catch (error, stackTrace) {
      if (mounted && generation == _generation) state = previous;
      reportSyncFailure('PeopleController._save', error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
