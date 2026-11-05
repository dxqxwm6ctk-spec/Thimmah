import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audit/audit_entry.dart';
import '../../../core/audit/audit_providers.dart';
import '../../../core/audit/audit_repository.dart';
import '../../../core/data/identifiers.dart';
import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/notifications/reminder_service.dart';
import '../../../core/settings/settings_controller.dart';
import '../data/local_people_repository.dart';
import '../domain/people_repository.dart';
import '../domain/person.dart';

final peopleRepositoryProvider = Provider<PeopleRepository>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  // Ø§Ù„Ø­ÙØ¸ Ù…Ø­Ù„ÙŠ Ø¨Ø§Ù„ÙƒØ§Ù…Ù„ Ø­Ø§Ù„ÙŠØ§Ù‹ Ø¨Ù†Ø§Ø¡Ù‹ Ø¹Ù„Ù‰ Ø·Ù„Ø¨ Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… Ù„Ù…Ù†Ø¹ Ø£Ø®Ø·Ø§Ø¡ ØªØ¹Ø°Ø± Ø§Ù„Ø¥Ø¶Ø§ÙØ©
  return LocalPeopleRepository(preferences);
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

  /// Ø¹Ø¯Ù‘Ø§Ø¯ ÙŠØªØ²Ø§ÙŠØ¯ Ù…Ø¹ ÙƒÙ„ Ø¹Ù…Ù„ÙŠØ© Ø¨ØªÙƒØªØ¨ `state` â€” Ø§Ù„Ø­Ù…Ø§ÙŠØ© Ù…Ù† Ø³Ø¨Ø§Ù‚ Ø§Ù„ØªØ²Ø§Ù…Ù†
  /// Ø§Ù„Ù„ÙŠ Ø¯Ø®Ù„ Ù…Ø¹ Ø§Ù„Ù…Ø²Ø§Ù…Ù†Ø© Ø§Ù„Ù„Ø­Ø¸ÙŠØ© (Sprint 8): `load()` Ù…Ù…ÙƒÙ† ÙŠÙ†Ø·Ù„Ù‚ Ù…Ù†
  /// Ø­Ø¯Ø« Realtime Ø¨Ø§Ù„ØªÙˆØ§Ø²ÙŠ Ù…Ø¹ ÙƒØªØ§Ø¨Ø© Ù…ØªÙØ§Ø¦Ù„Ø© Ù…Ø­Ù„ÙŠØ© Ø¬Ø§Ø±ÙŠØ© (`addPerson`
  /// Ø¥Ù„Ø®). Ø¨Ù„Ø§ Ù‡Ø§Ù„Ø­Ù…Ø§ÙŠØ©ØŒ Ù„Ùˆ Ø±Ø¬Ø¹Øª `load()` Ø§Ù„Ù‚Ø¯ÙŠÙ…Ø© Ø¨Ø¹Ø¯ Ù…Ø§ Ø§Ù„ÙƒØªØ§Ø¨Ø©
  /// Ø§Ù„Ù…Ø­Ù„ÙŠØ© Ø§Ù„Ø£Ø­Ø¯Ø« Ø®Ù„Ù‘ØµØªØŒ Ø¨ØªÙƒØªØ¨ ÙÙˆÙ‚Ù‡Ø§ Ø¨Ø¨ÙŠØ§Ù†Ø§Øª Ù‚Ø¯ÙŠÙ…Ø© Ø¨ØµÙ…Øª.
  ///
  /// ÙƒÙ„ Ø¹Ù…Ù„ÙŠØ© Ø¨ØªØ§Ø®Ø¯ Ø±Ù‚Ù… Ø¬ÙŠÙ„Ù‡Ø§ Ø¹Ù†Ø¯ Ø§Ù„Ø¨Ø¯Ø¡ØŒ ÙˆÙ‚Ø¨Ù„ Ù…Ø§ ØªÙƒØªØ¨ `state` Ø¨ØªØªØ£ÙƒØ¯
  /// Ø¥Ù†Ù‡Ø§ Ù„Ø³Ø§ Ø£Ø­Ø¯Ø« Ø¹Ù…Ù„ÙŠØ© Ø§Ù†Ø·Ù„Ù‚Øª â€” ØºÙŠØ± Ù‡ÙŠÙƒ Ø¨ØªØªØ¬Ø§Ù‡Ù„ Ù†ØªÙŠØ¬ØªÙ‡Ø§ (Ù…Ø´ Ø®Ø·Ø£ØŒ
  /// Ø¹Ù…Ù„ÙŠØ© Ø£Ø­Ø¯Ø« ÙØ§Ø²Øª ÙˆÙ‡Ø§Ø¯ Ø§Ù„Ù…ØªÙˆÙ‚Ù‘Ø¹).
  int _generation = 0;

  /// ÙŠØ³Ø¬Ù‘Ù„ ÙØ¹Ù„Ø§Ù‹ Ø¨Ø³Ø¬Ù„ Ø§Ù„ØªØ¯Ù‚ÙŠÙ‚ â€” Ø¨Ù„Ø§ Ù…Ø§ ÙŠÙˆÙ‚Ù Ø§Ù„Ø¹Ù…Ù„ÙŠØ© Ø§Ù„Ø£ØµÙ„ÙŠØ© Ù„Ùˆ ÙØ´Ù„.
  /// Ø³Ø¬Ù„ Ø§Ù„ØªØ¯Ù‚ÙŠÙ‚ Ù…Ø³Ø§Ø¹Ø¯ Ù„ÙÙ‡Ù… ØªØ§Ø±ÙŠØ® Ø§Ù„ØªØ¹Ø¯ÙŠÙ„Ø§ØªØŒ Ù…Ø´ Ø´Ø±Ø·Ø§Ù‹ Ù„Ù†Ø¬Ø§Ø­ Ø£ÙŠ Ø¹Ù…Ù„ÙŠØ©
  /// Ù…Ø§Ù„ÙŠØ©Ø› ÙØ´Ù„ Ø´Ø¨ÙƒØ© Ù‡ÙˆÙ† Ù…Ø§ Ù„Ø§Ø²Ù… ÙŠÙ…Ù†Ø¹ Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… Ù…Ù† ØªØ³Ø¬ÙŠÙ„ Ø¯ÙŽÙŠÙ†.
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
    if (cleanName.isEmpty) throw const FormatException('Ø§ÙƒØªØ¨ Ø§Ø³Ù… Ø§Ù„Ø´Ø®Øµ');
    final people = _currentPeople();
    if (people.any((person) => person.name == cleanName)) {
      throw const FormatException('Ù‡Ø°Ø§ Ø§Ù„Ø´Ø®Øµ Ù…ÙˆØ¬ÙˆØ¯ Ù…Ø³Ø¨Ù‚Ø§Ù‹');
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
        throw const FormatException('Ù…Ù„Ù Ø§Ù„Ø¨ÙŠØ§Ù†Ø§Øª ØºÙŠØ± ØµØ§Ù„Ø­');
      }
      for (final transaction in person.transactions) {
        if (transaction.amount <= 0) {
          throw const FormatException('Ù…Ù„Ù Ø§Ù„Ø¨ÙŠØ§Ù†Ø§Øª ØºÙŠØ± ØµØ§Ù„Ø­');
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
    if (cleanName.isEmpty) throw const FormatException('Ø§ÙƒØªØ¨ Ø§Ø³Ù… Ø§Ù„Ø´Ø®Øµ');
    final updated = _currentPeople();
    final person = _findPerson(updated, id);
    if (updated.any((item) => item.id != id && item.name == cleanName)) {
      throw const FormatException('Ù‡Ø°Ø§ Ø§Ù„Ø´Ø®Øµ Ù…ÙˆØ¬ÙˆØ¯ Ù…Ø³Ø¨Ù‚Ø§Ù‹');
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
    String note = 'Ø¯ÙŠÙ† Ø¬Ø¯ÙŠØ¯',
    DateTime? dueDate,
    DateTime? reminderAt,
    bool reminderEnabled = false,
  }) async {
    if (amount <= 0) {
      throw const FormatException('Ø§Ù„Ù…Ø¨Ù„Øº ÙŠØ¬Ø¨ Ø£Ù† ÙŠÙƒÙˆÙ† Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    }
    final people = _currentPeople();
    final person = _findPerson(people, personId);
    final transaction = DebtTransaction(
      id: newId(),
      note: note.trim().isEmpty ? 'Ø¯ÙŠÙ† Ø¬Ø¯ÙŠØ¯' : note.trim(),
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
    // Ø§Ù„Ø§ØªØ¬Ø§Ù‡ ÙƒØ±Ù…Ø² Ù„Ø§ ÙƒÙ†Øµ Ù…ØªØ±Ø¬Ù… â€” Ø§Ù„ØªØ±Ø¬Ù…Ø© Ø¨ØªØµÙŠØ± ÙˆÙ‚Øª Ø§Ù„Ø¹Ø±Ø¶
    // (`audit_summary.dart`).
    _recordAudit(AuditAction.created, entityType: 'debtTransaction', entityId: transaction.id, event: AuditEvent.debtCreated, args: {'name': person.name, 'direction': direction.name}, metadata: {'amount': amount, 'personId': personId});
  }

  Future<void> addPayment({
    required String personId,
    required double amount,
    String note = 'Ø¯ÙØ¹Ø©',
  }) async {
    if (amount <= 0) {
      throw const FormatException('Ø§Ù„Ù…Ø¨Ù„Øº ÙŠØ¬Ø¨ Ø£Ù† ÙŠÙƒÙˆÙ† Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    }
    final people = _currentPeople();
    final person = _findPerson(people, personId);
    if (amount > person.remainingBalance + 0.01) {
      throw const FormatException('Ø§Ù„Ù…Ø¨Ù„Øº Ø£ÙƒØ¨Ø± Ù…Ù† Ø§Ù„Ù…ØªØ¨Ù‚ÙŠ');
    }
    final direction = person.balance >= 0
        ? DebtDirection.owedToMe
        : DebtDirection.owedByMe;
    final payment = DebtTransaction(
      id: newId(),
      note: note.trim().isEmpty ? 'Ø¯ÙØ¹Ø©' : note.trim(),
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
    if (index < 0) throw const FormatException('Ø§Ù„Ø¹Ù…Ù„ÙŠØ© ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯Ø©');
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
    // `expectedUpdatedAt` Ù‡Ùˆ Ø´Ø±Ø· Ø§Ù„ØªØ²Ø§Ù…Ù†: Ù„Ùˆ ØªØ¹Ø¯Ù‘Ù„Øª Ø§Ù„Ø¹Ù…Ù„ÙŠØ© Ù…Ù† Ø¬Ù‡Ø§Ø² Ø¢Ø®Ø±
    // Ø¨Ø¹Ø¯ Ù…Ø§ Ù‚Ø±Ø£Ù†Ø§Ù‡Ø§ØŒ Ø¨ØªØ±ØªÙ…ÙŠ ConcurrentModificationConflict ÙˆÙ…Ø§ Ø¨ØªÙ†ÙƒØªØ¨.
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
      title: 'Ø°Ù…Ù‘ØªÙŠ',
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
    throw const FormatException('Ø§Ù„Ø´Ø®Øµ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
  }

  /// ÙŠÙ†ÙÙ‘Ø° Ø¹Ù…Ù„ÙŠØ© Ù…Ø³ØªÙˆØ¯Ø¹ Ø¯Ù‚ÙŠÙ‚Ø© ÙˆÙŠØ­Ø¯Ù‘Ø« Ø§Ù„Ø­Ø§Ù„Ø©ØŒ ÙˆÙŠØ±Ø¬Ù‘Ø¹ Ø§Ù„Ø­Ø§Ù„Ø© Ø§Ù„Ø³Ø§Ø¨Ù‚Ø© Ù„Ùˆ ÙØ´Ù„Øª.
  ///
  /// Ø¨Ø¯ÙŠÙ„ `_save(wholeList)` Ø§Ù„Ù„ÙŠ ÙƒØ§Ù† ÙŠØ¹ÙŠØ¯ ÙƒØªØ§Ø¨Ø© ÙƒÙ„ Ø§Ù„Ø¨ÙŠØ§Ù†Ø§Øª Ø¹Ù†Ø¯ Ø£ÙŠ ØªØ¹Ø¯ÙŠÙ„.
  Future<void> _mutate(
    List<Person> next,
    Future<void> Function() operation,
  ) async {
    final generation = ++_generation;
    final previous = state;
    // ØªØ­Ø¯ÙŠØ« Ù…ØªÙØ§Ø¦Ù„ ÙÙˆØ±ÙŠ (Local-first): Ù†Ø­Ø¯Ù‘Ø« Ø§Ù„ÙˆØ§Ø¬Ù‡Ø© ÙÙˆØ±Ø§Ù‹ (0ms) Ù„ÙŠØ±Ø§Ù‡Ø§ Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… Ù„Ø­Ø¸ÙŠØ§Ù‹
    if (mounted) state = AsyncData(next);
    try {
      await operation();
      if (!mounted || generation != _generation) return;
    } catch (error, stackTrace) {
      if (mounted && generation == _generation) state = previous;
      reportSyncFailure('PeopleController._mutate', error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// ÙƒØªØ§Ø¨Ø© Ø§Ù„Ù…Ø¬Ù…ÙˆØ¹Ø© ÙƒØ§Ù…Ù„Ø© â€” **Ù„Ø§Ø³ØªØ¹Ø§Ø¯Ø© Ø§Ù„Ù†Ø³Ø®Ø© Ø§Ù„Ø§Ø­ØªÙŠØ§Ø·ÙŠØ© ÙÙ‚Ø·**.
  ///
  /// Ù…Ù…Ù†ÙˆØ¹ Ø§Ø³ØªØ¹Ù…Ø§Ù„Ù‡Ø§ Ø¨Ø§Ù„ØªØ­Ø±ÙŠØ± Ø§Ù„Ø¹Ø§Ø¯ÙŠ: Ù‡ÙŠ Ø§Ù„Ù„ÙŠ ÙƒØ§Ù†Øª ØªØ¹ÙŠØ¯ ÙƒØªØ§Ø¨Ø© Ø§Ù„Ø´Ø¬Ø±Ø©
  /// ÙƒÙ„Ù‡Ø§ Ø¹Ù†Ø¯ Ø£ÙŠ ØªØ¹Ø¯ÙŠÙ„ØŒ ÙˆØªÙÙ‚Ø¯ ØªØ¹Ø¯ÙŠÙ„Ø§Øª Ø§Ù„Ø£Ø¬Ù‡Ø²Ø© Ø§Ù„Ø£Ø®Ø±Ù‰. Ù„Ù„ØªØ­Ø±ÙŠØ± Ø§Ø³ØªØ¹Ù…Ù„
  /// [_mutate] Ù…Ø¹ Ø¹Ù…Ù„ÙŠØ© Ù…Ø³ØªÙˆØ¯Ø¹ Ø¯Ù‚ÙŠÙ‚Ø©.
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
