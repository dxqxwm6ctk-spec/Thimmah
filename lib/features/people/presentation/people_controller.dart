import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/data/identifiers.dart';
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
  // لازم الاثنين: مستخدم مسجّل **و** Supabase مهيّأ. بلا الفحص الثاني
  // بينهار `supabaseClient` عند أول قراءة لو ما انمرّرت المفاتيح.
  final cloudReady = ref.watch(supabaseEnabledProvider) && isSupabaseReady;
  return auth.status == AuthStatus.authenticated && cloudReady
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
      );
    });

class PeopleController extends StateNotifier<AsyncValue<List<Person>>> {
  PeopleController(this.repository, [ReminderService? reminders])
    : reminderService = reminders ?? NoopReminderService(),
      super(const AsyncLoading()) {
    load();
  }

  final PeopleRepository repository;
  final ReminderService reminderService;

  Future<void> load() async {
    try {
      state = AsyncData(await repository.loadPeople());
    } catch (error, stackTrace) {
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
    person.name = cleanName;
    person.initials = String.fromCharCode(cleanName.runes.first);
    person.updatedAt = DateTime.now();
    await _mutate(updated, () => repository.upsertPerson(person));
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
    final previous = state;
    try {
      await operation();
      state = AsyncData(next);
    } catch (error, stackTrace) {
      state = previous;
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// كتابة المجموعة كاملة — **لاستعادة النسخة الاحتياطية فقط**.
  ///
  /// ممنوع استعمالها بالتحرير العادي: هي اللي كانت تعيد كتابة الشجرة
  /// كلها عند أي تعديل، وتفقد تعديلات الأجهزة الأخرى. للتحرير استعمل
  /// [_mutate] مع عملية مستودع دقيقة.
  Future<void> _save(List<Person> people) async {
    final previous = state;
    state = const AsyncLoading();
    try {
      await repository.savePeople(people);
      state = AsyncData(people);
    } catch (error, stackTrace) {
      state = previous;
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
