import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/audit/audit_entry.dart';
import '../../../core/audit/audit_providers.dart';
import '../../../core/audit/audit_repository.dart';
import '../../../core/data/identifiers.dart';
import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/notifications/reminder_service.dart';
import '../../../core/settings/settings_controller.dart';
import '../data/cached_finance_repository.dart';
import '../data/local_finance_repository.dart';
import '../domain/account_reconciliation.dart';
import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';
import '../domain/recurring_transaction_engine.dart';
import '../../../shared/widgets/app_page.dart' show formatDate, formatMoney;
import '../../people/presentation/people_controller.dart' show reminderServiceProvider;

final financeRepositoryProvider = Provider<FinanceRepository>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  // Ø§Ù„Ø­ÙØ¸ Ù…Ø­Ù„ÙŠ Ø¨Ø§Ù„ÙƒØ§Ù…Ù„ Ø­Ø§Ù„ÙŠØ§Ù‹ Ø¨Ù†Ø§Ø¡Ù‹ Ø¹Ù„Ù‰ Ø·Ù„Ø¨ Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… Ù„Ù…Ù†Ø¹ Ø£ÙŠ Ø£Ø®Ø·Ø§Ø¡ Ø´Ø¨ÙƒØ© Ø£Ùˆ Ø³Ø­Ø§Ø¨ÙŠØ©
  return LocalFinanceRepository(preferences);
});
final financeControllerProvider = StateNotifierProvider<FinanceController, AsyncValue<FinanceSnapshot>>((ref) {
  final repository = ref.watch(financeRepositoryProvider);
  final controller = FinanceController(
    repository,
    ref.watch(reminderServiceProvider),
    ref.watch(auditRepositoryProvider),
  );
  // Ø±Ø¨Ø· onRemoteRefresh Ø¨Ø¹Ø¯ Ø¨Ù†Ø§Ø¡ Ø§Ù„Ù€controller â€” ÙŠÙƒØ³Ø± Ø§Ù„Ø¯Ø§Ø¦Ø±Ø© Ø§Ù„Ù…Ø±Ø¬Ø¹ÙŠØ©:
  // Ø§Ù„Ù€provider ÙŠÙÙ†Ø´Ø¦ Ø§Ù„Ù€cache Ø«Ù… ÙŠÙØ³Ù„Ù‘Ù…Ù‡ callback Ø§Ù„Ù€controller.
  if (repository is CachedFinanceRepository) {
    repository.onRemoteRefreshBound = controller.applyRemoteSnapshot;
  }
  return controller;
});

class FinanceController extends StateNotifier<AsyncValue<FinanceSnapshot>> {
  FinanceController(this.repository, [ReminderService? reminders, AuditRepository? audit])
    : reminderService = reminders ?? NoopReminderService(),
      auditRepository = audit,
      super(const AsyncLoading()) {
    load();
  }
  final FinanceRepository repository;
  final ReminderService reminderService;
  final AuditRepository? auditRepository;

  /// Ø¹Ø¯Ù‘Ø§Ø¯ ÙŠØªØ²Ø§ÙŠØ¯ Ù…Ø¹ ÙƒÙ„ Ø¹Ù…Ù„ÙŠØ© Ø¨ØªÙƒØªØ¨ `state` â€” Ø§Ù„Ø­Ù…Ø§ÙŠØ© Ù…Ù† Ø³Ø¨Ø§Ù‚ Ø§Ù„ØªØ²Ø§Ù…Ù†
  /// Ø§Ù„Ù„ÙŠ Ø¯Ø®Ù„ Ù…Ø¹ Ø§Ù„Ù…Ø²Ø§Ù…Ù†Ø© Ø§Ù„Ù„Ø­Ø¸ÙŠØ© (Sprint 8): `load()` Ù…Ù…ÙƒÙ† ÙŠÙ†Ø·Ù„Ù‚ Ù…Ù†
  /// Ø­Ø¯Ø« Realtime Ø¨Ø§Ù„ØªÙˆØ§Ø²ÙŠ Ù…Ø¹ ÙƒØªØ§Ø¨Ø© Ù…ØªÙØ§Ø¦Ù„Ø© Ù…Ø­Ù„ÙŠØ© Ø¬Ø§Ø±ÙŠØ© (`addTransaction`
  /// Ø¥Ù„Ø®). Ø¨Ù„Ø§ Ù‡Ø§Ù„Ø­Ù…Ø§ÙŠØ©ØŒ Ù„Ùˆ Ø±Ø¬Ø¹Øª `load()` Ø§Ù„Ù‚Ø¯ÙŠÙ…Ø© Ø¨Ø¹Ø¯ Ù…Ø§ Ø§Ù„ÙƒØªØ§Ø¨Ø©
  /// Ø§Ù„Ù…Ø­Ù„ÙŠØ© Ø§Ù„Ø£Ø­Ø¯Ø« Ø®Ù„Ù‘ØµØªØŒ Ø¨ØªÙƒØªØ¨ ÙÙˆÙ‚Ù‡Ø§ Ø¨Ø¨ÙŠØ§Ù†Ø§Øª Ù‚Ø¯ÙŠÙ…Ø© Ø¨ØµÙ…Øª.
  ///
  /// ÙƒÙ„ Ø¹Ù…Ù„ÙŠØ© Ø¨ØªØ§Ø®Ø¯ Ø±Ù‚Ù… Ø¬ÙŠÙ„Ù‡Ø§ Ø¹Ù†Ø¯ Ø§Ù„Ø¨Ø¯Ø¡ØŒ ÙˆÙ‚Ø¨Ù„ Ù…Ø§ ØªÙƒØªØ¨ `state` Ø¨ØªØªØ£ÙƒØ¯
  /// Ø¥Ù†Ù‡Ø§ Ù„Ø³Ø§ Ø£Ø­Ø¯Ø« Ø¹Ù…Ù„ÙŠØ© Ø§Ù†Ø·Ù„Ù‚Øª â€” ØºÙŠØ± Ù‡ÙŠÙƒ Ø¨ØªØªØ¬Ø§Ù‡Ù„ Ù†ØªÙŠØ¬ØªÙ‡Ø§ (Ù…Ø´ Ø®Ø·Ø£ØŒ
  /// Ø¹Ù…Ù„ÙŠØ© Ø£Ø­Ø¯Ø« ÙØ§Ø²Øª ÙˆÙ‡Ø§Ø¯ Ø§Ù„Ù…ØªÙˆÙ‚Ù‘Ø¹).
  int _generation = 0;

  /// ÙŠØ³Ø¬Ù‘Ù„ ÙØ¹Ù„Ø§Ù‹ Ø¨Ø³Ø¬Ù„ Ø§Ù„ØªØ¯Ù‚ÙŠÙ‚ â€” Ø¨Ù„Ø§ Ù…Ø§ ÙŠÙˆÙ‚Ù Ø§Ù„Ø¹Ù…Ù„ÙŠØ© Ø§Ù„Ø£ØµÙ„ÙŠØ© Ù„Ùˆ ÙØ´Ù„.
  void _recordAudit(AuditAction action, {required String entityType, required String entityId, required AuditEvent event, Map<String, String> args = const {}, Map<String, dynamic>? metadata}) {
    final repository = auditRepository;
    if (repository == null) return;
    repository.record(AuditEntry(id: newId(), action: action, entityType: entityType, entityId: entityId, event: event, args: args, metadata: metadata, createdAt: DateTime.now())).catchError((_) {});
  }
  Future<void> load() async {
    final generation = ++_generation;
    try {
      final snapshot = await repository.load();
      if (!mounted || generation != _generation) return;
      state = AsyncData(snapshot);
      await _materializeRecurring(snapshot);
    } catch (error, stack) {
      if (!mounted || generation != _generation) return;
      state = AsyncError(error, stack);
    }
  }

  /// ÙŠÙØ³ØªØ¯Ø¹Ù‰ Ù…Ù† [CachedFinanceRepository] Ø¹Ù†Ø¯ Ù†Ø¬Ø§Ø­ Ø§Ù„ØªØ­Ø¯ÙŠØ« Ø§Ù„Ø³Ø­Ø§Ø¨ÙŠ Ø§Ù„Ø®Ù„ÙÙŠ.
  ///
  /// Ø¨ÙŠØ·Ø¨Ù‘Ù‚ Ø§Ù„Ø¨ÙŠØ§Ù†Ø§Øª Ø§Ù„Ø·Ø§Ø²Ø¬Ø© Ù…Ø¨Ø§Ø´Ø±Ø© Ø¨Ø¯Ù„ Ø¥Ø¹Ø§Ø¯Ø© `load()` ÙƒØ§Ù…Ù„Ø© â€” ÙŠØªØ¬Ù†Ù‘Ø¨
  /// Ù‚Ø±Ø§Ø¡Ø© Ø«Ø§Ù†ÙŠØ© Ù…Ù† Ø§Ù„Ù…Ø­Ù„ÙŠ ÙˆØ­Ù„Ù‚Ø© ØªØ­Ø¯ÙŠØ« Ù…ÙƒØ±Ø±Ø©. Ø¢Ù…Ù† Ø¶Ø¯ Ø³Ø¨Ø§Ù‚ Ø§Ù„ØªØ²Ø§Ù…Ù†:
  /// Ù„Ùˆ Ø¬Ø§Ø¡ Ø­Ø¯Ø« Realtime Ø£Ø³Ø±Ø¹ (generation Ø£Ø¹Ù„Ù‰) Ø¨Ù†ØªØ¬Ø§Ù‡Ù„ Ù‡Ø§Ù„ØªØ­Ø¯ÙŠØ«.
  void applyRemoteSnapshot(FinanceSnapshot snapshot) {
    if (!mounted) return;
    ++_generation;
    state = AsyncData(snapshot);
    // Ù†Ø´ØºÙ‘Ù„ _materializeRecurring Ø¨Ø§Ù„Ø®Ù„ÙÙŠØ© Ø¨Ù„Ø§ Ø§Ù†ØªØ¸Ø§Ø± â€” Ø¨ØªØ¯ÙŠØ± generation
    // Ø¨Ø¯Ø§Ø®Ù„Ù‡Ø§ØŒ ÙˆÙ„Ùˆ Ø¬Ø§Ø¡ Ø­Ø¯Ø« Ø£Ø­Ø¯Ø« (Realtime) Ø¨ØªØªØ¬Ø§Ù‡Ù„ Ù†ØªÙŠØ¬ØªÙ‡Ø§ ØªÙ„Ù‚Ø§Ø¦ÙŠØ§Ù‹.
    _materializeRecurring(snapshot).catchError((_) {});
  }

  /// ÙŠØ­ÙˆÙ‘Ù„ Ù‚ÙˆØ§Ø¹Ø¯ Ø§Ù„ØªÙƒØ±Ø§Ø± Ø§Ù„Ù…Ø³ØªØ­Ù‚Ø© Ù„Ø¹Ù…Ù„ÙŠØ§Øª ÙØ¹Ù„ÙŠØ© â€” ÙŠÙØ³ØªØ¯Ø¹Ù‰ Ø¨Ø¹Ø¯ ÙƒÙ„ ØªØ­Ù…ÙŠÙ„.
  /// Ø¢Ù…Ù† Ø¶Ø¯ Ø§Ù„ØªÙƒØ±Ø§Ø±: `materializeDueTransactions` Ø¨ØªØªØ¬Ø§Ù‡Ù„ Ø£ÙŠ Ù…Ù†Ø§Ø³Ø¨Ø©
  /// Ù…Ø¹Ø±Ù‘ÙÙ‡Ø§ Ù…ÙˆØ¬ÙˆØ¯ Ø£ØµÙ„Ø§Ù‹ Ø¨Ù‚Ø§Ø¦Ù…Ø© Ø§Ù„Ø¹Ù…Ù„ÙŠØ§ØªØŒ ÙØªØ´ØºÙŠÙ„Ù‡Ø§ Ø§Ù„Ù…ØªÙƒØ±Ø± (ÙƒÙ„ ÙØªØ­ ØªØ·Ø¨ÙŠÙ‚)
  /// Ù…Ø§ Ø¨ÙŠÙ†ØªØ¬ Ø¹Ù…Ù„ÙŠØ§Øª Ù…ÙƒØ±Ø±Ø©.
  Future<void> _materializeRecurring(FinanceSnapshot snapshot) async {
    final due = materializeDueTransactions(rules: snapshot.recurringTransactions, existingIds: snapshot.transactions.map((item) => item.id).toSet(), asOf: DateTime.now());
    if (due.isEmpty) return;
    final generation = ++_generation;
    final transactions = [...snapshot.transactions];
    for (final transaction in due) {
      try {
        await repository.upsertRecord(FinanceCollection.transactions, transaction.id, transaction.toJson());
        transactions.insert(0, transaction);
      } catch (error, stackTrace) {
        // ÙØ´Ù„ ÙƒØªØ§Ø¨Ø© Ù…Ù†Ø§Ø³Ø¨Ø© ÙˆØ§Ø­Ø¯Ø© Ù…Ø§ Ù„Ø§Ø²Ù… ÙŠÙˆÙ‚Ù Ø§Ù„Ø¨Ø§Ù‚ÙŠ â€” Ø¨ØªØ±Ø¬Ø¹ Ø¨Ø§Ù„ØªØ­Ù…ÙŠÙ„
        // Ø§Ù„ØªØ§Ù„ÙŠ ÙˆØªØªØ¬Ø³Ù‘Ø¯ ÙˆÙ‚ØªÙ‡Ø§ØŒ Ù„Ø£Ù†Ù‡Ø§ Ù…Ø§ Ø§Ù†ÙƒØªØ¨Øª ÙÙ…Ø§ Ø±Ø­ ØªÙØ­Ø³Ø¨ "Ù…ÙˆØ¬ÙˆØ¯Ø©".
        // Ø¨Ø³ Ù„Ø§Ø²Ù… ÙŠØªØ³Ø¬Ù‘Ù„ØŒ Ù„Ø§ ÙŠØ®ØªÙÙŠ Ø¨ØµÙ…Øª â€” ØªÙƒØ±Ø§Ø± Ø§Ù„ÙØ´Ù„ Ù…Ø¹Ù†Ø§Ù‡ Ù…Ø´ÙƒÙ„Ø© Ø­Ù‚ÙŠÙ‚ÙŠØ©
        // (ØµÙ„Ø§Ø­ÙŠØ§ØªØŒ Ø´Ø¨ÙƒØ©) ØªØ³ØªØ§Ù‡Ù„ Ù…Ù„Ø§Ø­Ø¸Ø© Ù‚Ø¨Ù„ Ù…Ø§ ÙŠØ´ØªÙƒÙŠ Ù…Ø³ØªØ®Ø¯Ù….
        reportSyncFailure('materialize recurring transaction ${transaction.id}', error, stackTrace);
      }
    }
    // Ø¹Ù…Ù„ÙŠØ© Ø£Ø­Ø¯Ø« (ÙƒØªØ§Ø¨Ø© ØªØ§Ù†ÙŠØ©ØŒ Ø£Ùˆ `load()` Ù…Ù† Ø­Ø¯Ø« Realtime) Ø¨Ø¯Ø£Øª Ø£Ø«Ù†Ø§Ø¡
    // Ù…Ø§ ÙƒÙ†Ø§ Ù†ÙˆÙ„Ù‘Ø¯ Ø§Ù„Ù…Ø¹Ø§Ù…Ù„Ø§Øª Ø§Ù„Ù…Ø³ØªØ­Ù‚Ø© â€” Ù…Ù†ØªØ¬Ø§Ù‡Ù„ Ø§Ù„Ù†ØªÙŠØ¬Ø© Ø§Ù„Ù‚Ø¯ÙŠÙ…Ø©.
    if (mounted && generation == _generation) {
      state = AsyncData(FinanceSnapshot(accounts: snapshot.accounts, transactions: transactions, categories: snapshot.categories, bills: snapshot.bills, subscriptions: snapshot.subscriptions, budgets: snapshot.budgets, goals: snapshot.goals, templates: snapshot.templates, recurringTransactions: snapshot.recurringTransactions));
    }
  }

  Future<void> addCategory({required String name, required FinanceCategoryType type, int iconCode = 0xe574 /* Icons.category_outlined */, String? parentId}) async {
    if (name.trim().isEmpty) throw const FormatException('Ø§Ø³Ù… Ø§Ù„ØªØµÙ†ÙŠÙ Ù…Ø·Ù„ÙˆØ¨');
    final category = FinanceCategory(id: _id(), name: name.trim(), iconCode: iconCode, type: type, parentId: parentId);
    await _saveMeta(_copy(categories: [..._snapshot.categories, category]));
  }

  Future<void> updateCategory(FinanceCategory category) async {
    if (category.name.trim().isEmpty) throw const FormatException('Ø§Ø³Ù… Ø§Ù„ØªØµÙ†ÙŠÙ Ù…Ø·Ù„ÙˆØ¨');
    final index = _snapshot.categories.indexWhere((item) => item.id == category.id);
    if (index < 0) throw const FormatException('Ø§Ù„ØªØµÙ†ÙŠÙ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    final categories = [..._snapshot.categories]..[index] = category;
    await _saveMeta(_copy(categories: categories));
  }

  /// ÙŠØ¤Ø±Ø´Ù ØªØµÙ†ÙŠÙØ§Ù‹ Ø¨Ø¯Ù„ Ø­Ø°ÙÙ‡ â€” Ø§Ù„Ø¹Ù…Ù„ÙŠØ§Øª ÙˆØ§Ù„ÙÙˆØ§ØªÙŠØ± ÙˆØ§Ù„Ø§Ø´ØªØ±Ø§ÙƒØ§Øª ÙˆØ§Ù„Ù…ÙŠØ²Ø§Ù†ÙŠØ§Øª
  /// Ø§Ù„Ù‚Ø¯ÙŠÙ…Ø© Ø¨ØªØ¶Ù„ ØªØ­Ù…Ù„ `categoryId` Ø§Ù„Ù‚Ø¯ÙŠÙ… Ø¨Ù…Ø¹Ù†Ø§Ù‡ Ø§Ù„Ø£ØµÙ„ÙŠØŒ ÙˆØ¨Ø³ Ù…Ø§ Ø¨ÙŠØ¸Ù‡Ø±
  /// ÙƒØ®ÙŠØ§Ø± Ø¹Ù†Ø¯ Ø¥Ø¶Ø§ÙØ© Ø³Ø¬Ù„ Ø¬Ø¯ÙŠØ¯.
  Future<void> archiveCategory(String id) async {
    final index = _snapshot.categories.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('Ø§Ù„ØªØµÙ†ÙŠÙ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    final current = _snapshot.categories[index];
    final categories = [..._snapshot.categories]..[index] = FinanceCategory(id: current.id, name: current.name, iconCode: current.iconCode, type: current.type, parentId: current.parentId, active: false);
    await _saveMeta(_copy(categories: categories));
  }

  Future<void> unarchiveCategory(String id) async {
    final index = _snapshot.categories.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('Ø§Ù„ØªØµÙ†ÙŠÙ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    final current = _snapshot.categories[index];
    final categories = [..._snapshot.categories]..[index] = FinanceCategory(id: current.id, name: current.name, iconCode: current.iconCode, type: current.type, parentId: current.parentId, active: true);
    await _saveMeta(_copy(categories: categories));
  }

  Future<void> addAccount({required String name, required AccountType type, double openingBalance = 0}) async {
    if (name.trim().isEmpty) throw const FormatException('Ø§Ø³Ù… Ø§Ù„Ø­Ø³Ø§Ø¨ Ù…Ø·Ù„ÙˆØ¨');
    final account = Account(id: _id(), name: name.trim(), type: type, currency: 'JOD', openingBalance: openingBalance);
    await _saveMeta(_copy(accounts: [..._snapshot.accounts, account]));
    _recordAudit(AuditAction.created, entityType: 'account', entityId: account.id, event: AuditEvent.accountCreated, args: {'name': account.name});
  }
  /// ÙŠØ±Ø¬Ù‘Ø¹ Ù…Ø¹Ø±Ù‘Ù Ø§Ù„Ø¹Ù…Ù„ÙŠØ© Ø§Ù„Ø¬Ø¯ÙŠØ¯Ø© â€” Ø§Ù„Ø¥ÙŠØ¬Ø§Ø±Ø§Øª (`RentController`) Ø¨ØªØ­ÙØ¸Ù‡
  /// Ù„ØªØ±Ø¨Ø· Ø§Ù„Ø¯ÙØ¹Ø© Ø¨Ø­Ø±ÙƒØªÙ‡Ø§ Ø¨Ù€Â«Ø§Ù„Ù…Ø§Ù„Â» Ø¨Ø§Ù„Ø§ØªØ¬Ø§Ù‡ÙŠÙ†.
  Future<String> addTransaction({required double amount, required FinanceTransactionType type, required String categoryId, required String accountId, DateTime? date, String note = '', String? toAccountId}) async {
    if (amount <= 0) throw const FormatException('Ø£Ø¯Ø®Ù„ Ù…Ø¨Ù„ØºØ§Ù‹ Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('Ø§Ù„Ø­Ø³Ø§Ø¨ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    if (type == FinanceTransactionType.transfer && (toAccountId == null || toAccountId == accountId)) throw const FormatException('Ø§Ø®ØªØ± Ø­Ø³Ø§Ø¨Ø§Ù‹ Ù…Ø®ØªÙ„ÙØ§Ù‹ Ù„Ù„ØªØ­ÙˆÙŠÙ„');
    if (type == FinanceTransactionType.transfer && !_snapshot.accounts.any((item) => item.id == toAccountId)) throw const FormatException('Ø§Ù„Ø­Ø³Ø§Ø¨ Ø§Ù„Ù…Ø­ÙˆÙ„ Ø¥Ù„ÙŠÙ‡ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    final resolvedCategoryId = await _resolveCategoryId(categoryId, type);
    final transaction = FinanceTransaction(id: _id(), amount: amount, type: type, categoryId: resolvedCategoryId, accountId: accountId, date: date ?? DateTime.now(), note: note.trim(), toAccountId: toAccountId, createdAt: DateTime.now());
    await _upsert(_copy(transactions: [transaction, ..._snapshot.transactions]), FinanceCollection.transactions, transaction.id, transaction.toJson());
    _recordAudit(AuditAction.created, entityType: 'financeTransaction', entityId: transaction.id, event: AuditEvent.transactionCreated, args: {'type': type.name, 'amount': formatMoney(amount)}, metadata: {'amount': amount, 'type': type.name});
    return transaction.id;
  }

  /// Ù…Ø¹Ø±Ù‘Ù ØªØµÙ†ÙŠÙ Ø¨Ø§Ù„Ø§Ø³Ù…ØŒ ÙˆÙŠÙ†Ø´Ø¦Ù‡ Ù…Ø±Ø© ÙˆØ­Ø¯Ø© Ù„Ùˆ Ù…Ø§ ÙƒØ§Ù† Ù…ÙˆØ¬ÙˆØ¯Ø§Ù‹ â€” Ù†ÙØ³ ÙÙƒØ±Ø©
  /// `_reconciliationCategoryId` Ø¨Ø³ ØªØµÙ†ÙŠÙ Ø¸Ø§Ù‡Ø± Ø¹Ø§Ø¯ÙŠ (Â«Ø¥ÙŠØ¬Ø§Ø±Ø§ØªÂ»ØŒ Â«Ø³ÙƒÙ†Â»)
  /// ÙŠÙ‚Ø¯Ø± Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… ÙŠØ®ØªØ§Ø±Ù‡ ÙŠØ¯ÙˆÙŠØ§Ù‹ ÙƒÙ…Ø§Ù†.
  Future<String> ensureCategoryId({required String name, required FinanceCategoryType type, int iconCode = 0xe574}) async {
    final existing = _snapshot.categories.where((item) => item.name == name && (item.type == type || item.type == FinanceCategoryType.both)).firstOrNull;
    if (existing != null) return existing.id;
    final category = FinanceCategory(id: _id(), name: name, iconCode: iconCode, type: type);
    await _saveMeta(_copy(categories: [..._snapshot.categories, category]));
    return category.id;
  }
  Future<String> _resolveCategoryId(String categoryId, FinanceTransactionType type) async {
    // مطابقة المعرّف بلا شرط `active`: تصنيف التسوية مخفي (`active: false`)
    // عمداً، وبدون هيك كان كل تسوية حساب تنشئ تصنيفاً جديداً اسمه UUID.
    final existing = _snapshot.categories.where((item) => item.id == categoryId).firstOrNull;
    if (existing != null) return existing.id;
    final categoryType = type == FinanceTransactionType.income ? FinanceCategoryType.income : type == FinanceTransactionType.transfer ? FinanceCategoryType.both : FinanceCategoryType.expense;
    final name = categoryId.trim().isEmpty ? (categoryType == FinanceCategoryType.income ? 'Income' : 'Other') : categoryId;
    return ensureCategoryId(name: name, type: categoryType);
  }

  Future<void> addBill({required String name, required double amount, required DateTime dueDate, required String accountId, String categoryId = 'bills', Recurrence? recurrence, bool reminderEnabled = false, DateTime? reminderAt}) async {
    if (name.trim().isEmpty) throw const FormatException('Ø§Ø³Ù… Ø§Ù„ÙØ§ØªÙˆØ±Ø© Ù…Ø·Ù„ÙˆØ¨');
    if (amount <= 0) throw const FormatException('Ø£Ø¯Ø®Ù„ Ù…Ø¨Ù„ØºØ§Ù‹ Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('Ø§Ù„Ø­Ø³Ø§Ø¨ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    if (reminderEnabled && reminderAt == null) throw const FormatException('Ø§Ø®ØªØ± ÙˆÙ‚Øª Ø§Ù„ØªØ°ÙƒÙŠØ±');
    final resolvedCategoryId = await ensureCategoryId(name: categoryId == 'bills' ? 'Bills' : categoryId, type: FinanceCategoryType.expense);
    final bill = Bill(id: _id(), name: name.trim(), amount: amount, dueDate: dueDate, categoryId: resolvedCategoryId, accountId: accountId, recurrence: recurrence, reminderEnabled: reminderEnabled, reminderAt: reminderAt);
    await _upsert(_copy(bills: [..._snapshot.bills, bill]), FinanceCollection.bills, bill.id, bill.toJson());
    await _syncBillReminder(bill);
  }
  Future<void> addSubscription({required String name, required double amount, required DateTime nextPayment, required String accountId, Recurrence recurrence = Recurrence.monthly}) async {
    if (name.trim().isEmpty) throw const FormatException('Ø§Ø³Ù… Ø§Ù„Ø§Ø´ØªØ±Ø§Ùƒ Ù…Ø·Ù„ÙˆØ¨');
    if (amount <= 0) throw const FormatException('Ø£Ø¯Ø®Ù„ Ù…Ø¨Ù„ØºØ§Ù‹ Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('Ø§Ù„Ø­Ø³Ø§Ø¨ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    final categoryId = await ensureCategoryId(name: 'Subscriptions', type: FinanceCategoryType.expense);
    final subscription = Subscription(id: _id(), name: name.trim(), amount: amount, nextPayment: nextPayment, categoryId: categoryId, accountId: accountId, recurrence: recurrence);
    await _upsert(_copy(subscriptions: [..._snapshot.subscriptions, subscription]), FinanceCollection.subscriptions, subscription.id, subscription.toJson());
  }
  Future<void> addBudget({required String categoryId, required double amount, DateTime? month}) async {
    if (amount <= 0) throw const FormatException('Ø£Ø¯Ø®Ù„ Ù…ÙŠØ²Ø§Ù†ÙŠØ© Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    final resolvedCategoryId = await ensureCategoryId(name: categoryId, type: FinanceCategoryType.expense);
    await _saveMeta(_copy(budgets: [..._snapshot.budgets, Budget(id: _id(), categoryId: resolvedCategoryId, amount: amount, month: month ?? DateTime.now())]));
  }

  Future<void> updateBudget(Budget budget) async {
    if (budget.amount <= 0) throw const FormatException('Ø£Ø¯Ø®Ù„ Ù…ÙŠØ²Ø§Ù†ÙŠØ© Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    final index = _snapshot.budgets.indexWhere((item) => item.id == budget.id);
    if (index < 0) throw const FormatException('Ø§Ù„Ù…ÙŠØ²Ø§Ù†ÙŠØ© ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯Ø©');
    final budgets = [..._snapshot.budgets]..[index] = budget;
    await _saveMeta(_copy(budgets: budgets));
  }

  Future<void> deleteBudget(String id) async => _saveMeta(_copy(budgets: _snapshot.budgets.where((item) => item.id != id).toList()));
  Future<void> addGoal({required String name, required double target, required DateTime deadline}) async { if (name.trim().isEmpty || target <= 0) throw const FormatException('Ø£Ø¯Ø®Ù„ Ø§Ø³Ù… Ø§Ù„Ù‡Ø¯Ù ÙˆØ§Ù„Ù…Ø¨Ù„Øº'); await _saveMeta(_copy(goals: [..._snapshot.goals, Goal(id: _id(), name: name.trim(), targetAmount: target, currentAmount: 0, deadline: deadline)])); }

  Future<void> updateGoal(Goal goal) async {
    final index = _snapshot.goals.indexWhere((item) => item.id == goal.id);
    if (index < 0) throw const FormatException('Ø§Ù„Ù‡Ø¯Ù ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    final goals = [..._snapshot.goals]..[index] = goal;
    await _saveMeta(_copy(goals: goals));
  }

  Future<void> deleteGoal(String id) async {
    final goals = _snapshot.goals.where((item) => item.id != id).toList();
    await _saveMeta(_copy(goals: goals));
  }

  Future<void> completeGoal(String id) async {
    final index = _snapshot.goals.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('Ø§Ù„Ù‡Ø¯Ù ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    final goal = _snapshot.goals[index];
    await updateGoal(Goal(id: goal.id, name: goal.name, targetAmount: goal.targetAmount, currentAmount: goal.targetAmount, deadline: goal.deadline, description: goal.description));
  }

  // ØªØ¹Ø¯ÙŠÙ„ ÙˆØ­Ø°Ù Ø§Ù„ÙÙˆØ§ØªÙŠØ± ÙˆØ§Ù„Ø§Ø´ØªØ±Ø§ÙƒØ§Øª: Ù…Ø§ ÙƒØ§Ù†Øª Ù…ÙˆØ¬ÙˆØ¯Ø© Ù‚Ø¨Ù„ØŒ ÙˆØ¨ØªÙƒÙ…Ù‘Ù„
  // Ø³Ø·Ø­ Ø§Ù„Ù€CRUD Ø­ØªÙ‰ Ù…Ø§ ÙŠØ¶Ø·Ø± Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… ÙŠØ­Ø°Ù ÙˆÙŠØ¹ÙŠØ¯ Ø§Ù„Ø¥Ù†Ø´Ø§Ø¡.

  // `expectedUpdatedAt` Ø¨ÙƒÙ„ ØªØ¹Ø¯ÙŠÙ„ Ù‡Ùˆ Ø´Ø±Ø· Ø§Ù„ØªØ²Ø§Ù…Ù† Ø§Ù„ØªÙØ§Ø¤Ù„ÙŠ: Ù„Ùˆ ØªØºÙŠÙ‘Ø±
  // Ø§Ù„Ø³Ø¬Ù„ Ù…Ù† Ø¬Ù‡Ø§Ø² Ø¢Ø®Ø± Ø¨Ø¹Ø¯ Ù…Ø§ Ù‚Ø±Ø£Ù†Ø§Ù‡ØŒ Ø¨ØªØ±ØªÙ…ÙŠ ConcurrentModificationConflict
  // ÙˆÙ…Ø§ Ø¨ØªÙ†ÙƒØªØ¨ â€” Ù†ÙØ³ Ù†Ù…Ø· `PeopleController.updateTransactionSchedule`.

  Future<void> updateBill(Bill bill) async {
    final index = _snapshot.bills.indexWhere((item) => item.id == bill.id);
    if (index < 0) throw const FormatException('Ø§Ù„ÙØ§ØªÙˆØ±Ø© ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯Ø©');
    if (bill.reminderEnabled && bill.reminderAt == null) throw const FormatException('Ø§Ø®ØªØ± ÙˆÙ‚Øª Ø§Ù„ØªØ°ÙƒÙŠØ±');
    final current = _snapshot.bills[index];
    final updated = Bill(id: bill.id, name: bill.name, amount: bill.amount, dueDate: bill.dueDate, categoryId: bill.categoryId, accountId: bill.accountId, recurrence: bill.recurrence, paid: bill.paid, reminderEnabled: bill.reminderEnabled, reminderAt: bill.reminderAt, note: bill.note, updatedAt: DateTime.now());
    final bills = [..._snapshot.bills]..[index] = updated;
    await _upsert(_copy(bills: bills), FinanceCollection.bills, updated.id, updated.toJson(), expectedUpdatedAt: current.updatedAt);
    await _syncBillReminder(updated);
  }

  Future<void> toggleBillPaid(String id, {bool? markPaid, bool recordExpense = false}) async {
    final index = _snapshot.bills.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final current = _snapshot.bills[index];
    final newPaid = markPaid ?? !current.paid;
    final updated = Bill(
      id: current.id,
      name: current.name,
      amount: current.amount,
      dueDate: current.dueDate,
      categoryId: current.categoryId,
      accountId: current.accountId,
      recurrence: current.recurrence,
      paid: newPaid,
      reminderEnabled: current.reminderEnabled,
      reminderAt: current.reminderAt,
      note: current.note,
      updatedAt: DateTime.now(),
    );
    final bills = [..._snapshot.bills]..[index] = updated;
    await _upsert(_copy(bills: bills), FinanceCollection.bills, updated.id, updated.toJson(), expectedUpdatedAt: current.updatedAt);
    await _syncBillReminder(updated);

    if (newPaid && recordExpense) {
      await addTransaction(
        amount: current.amount,
        type: FinanceTransactionType.expense,
        categoryId: current.categoryId,
        accountId: current.accountId,
        date: DateTime.now(),
        note: 'فاتورة: ${current.name}',
      );
    }
  }

  Future<void> deleteBill(String id) async {
    await _delete(_copy(bills: _snapshot.bills.where((item) => item.id != id).toList()), FinanceCollection.bills, id);
    await reminderService.cancel(id);
  }

  /// ÙŠØ¬Ø¯ÙˆÙ„ Ø£Ùˆ ÙŠÙ„ØºÙŠ ØªØ°ÙƒÙŠØ± Ø§Ù„ÙØ§ØªÙˆØ±Ø© Ø­Ø³Ø¨ `reminderEnabled` â€” Ù†ÙØ³ Ù†Ù…Ø·
  /// `PeopleController._syncReminder`. Ø¨ÙŠÙ„ØºÙŠ Ø£ÙŠØ¶Ø§Ù‹ Ù„Ùˆ Ø§Ù„ÙØ§ØªÙˆØ±Ø© Ø§Ù†Ø³Ø¯Ø¯Øª
  /// Ø£Ùˆ Ù…ÙˆØ¹Ø¯ Ø§Ù„ØªØ°ÙƒÙŠØ± ØµØ§Ø± Ø¨Ø§Ù„Ù…Ø§Ø¶ÙŠØŒ Ø­ØªÙ‰ Ù…Ø§ ÙŠØ¸Ù„ Ø¥Ø´Ø¹Ø§Ø± Ù‚Ø¯ÙŠÙ… Ù…Ø¹Ù„Ù‘Ù‚.
  Future<void> _syncBillReminder(Bill bill) async {
    if (bill.paid || !bill.reminderEnabled || bill.reminderAt == null || bill.reminderAt!.isBefore(DateTime.now())) {
      await reminderService.cancel(bill.id);
      return;
    }
    await reminderService.schedule(id: bill.id, title: 'ÙØ§ØªÙˆØ±Ø© ${bill.name}', body: 'Ù…ÙˆØ¹Ø¯ Ø§Ù„ØªØ³Ø¯ÙŠØ¯ ${formatDate(bill.dueDate)} â€” ${formatMoney(bill.amount)}', at: bill.reminderAt!);
  }

  Future<void> updateSubscription(Subscription subscription) async {
    final index = _snapshot.subscriptions.indexWhere((item) => item.id == subscription.id);
    if (index < 0) throw const FormatException('Ø§Ù„Ø§Ø´ØªØ±Ø§Ùƒ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    final current = _snapshot.subscriptions[index];
    final updated = Subscription(id: subscription.id, name: subscription.name, amount: subscription.amount, nextPayment: subscription.nextPayment, categoryId: subscription.categoryId, accountId: subscription.accountId, recurrence: subscription.recurrence, active: subscription.active, updatedAt: DateTime.now());
    final subscriptions = [..._snapshot.subscriptions]..[index] = updated;
    await _upsert(_copy(subscriptions: subscriptions), FinanceCollection.subscriptions, updated.id, updated.toJson(), expectedUpdatedAt: current.updatedAt);
  }

  Future<void> deleteSubscription(String id) async =>
      _delete(_copy(subscriptions: _snapshot.subscriptions.where((item) => item.id != id).toList()), FinanceCollection.subscriptions, id);

  Future<void> updateTransaction(FinanceTransaction transaction) async {
    final index = _snapshot.transactions.indexWhere((item) => item.id == transaction.id);
    if (index < 0) throw const FormatException('Ø§Ù„Ø¹Ù…Ù„ÙŠØ© ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯Ø©');
    if (transaction.amount <= 0) throw const FormatException('Ø£Ø¯Ø®Ù„ Ù…Ø¨Ù„ØºØ§Ù‹ Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    final current = _snapshot.transactions[index];
    final updated = FinanceTransaction(id: transaction.id, amount: transaction.amount, type: transaction.type, categoryId: transaction.categoryId, accountId: transaction.accountId, date: transaction.date, note: transaction.note, toAccountId: transaction.toAccountId, personId: transaction.personId, createdAt: transaction.createdAt ?? current.createdAt, updatedAt: DateTime.now());
    final transactions = [..._snapshot.transactions]..[index] = updated;
    await _upsert(_copy(transactions: transactions), FinanceCollection.transactions, updated.id, updated.toJson(), expectedUpdatedAt: current.updatedAt);
    _recordAudit(AuditAction.updated, entityType: 'financeTransaction', entityId: updated.id, event: AuditEvent.transactionUpdated, args: {'from': formatMoney(current.amount), 'to': formatMoney(updated.amount)});
  }

  Future<void> deleteTransaction(String id) async {
    final current = _snapshot.transactions.where((item) => item.id == id).firstOrNull;
    await _delete(_copy(transactions: _snapshot.transactions.where((item) => item.id != id).toList()), FinanceCollection.transactions, id);
    if (current != null) _recordAudit(AuditAction.deleted, entityType: 'financeTransaction', entityId: id, event: AuditEvent.transactionDeleted, args: {'amount': formatMoney(current.amount)});
  }

  /// ÙŠØ³ÙˆÙ‘ÙŠ Ø­Ø³Ø§Ø¨Ø§Ù‹ Ù…Ø¹ Ø±ØµÙŠØ¯Ù‡ Ø§Ù„ÙØ¹Ù„ÙŠ Ø¨Ø¥Ù†Ø´Ø§Ø¡ Ø¹Ù…Ù„ÙŠØ© ØªØµØ­ÙŠØ­ÙŠØ© ØµØ±ÙŠØ­Ø© â€” Ù„Ø§ ÙŠØ¹Ø¯Ù‘Ù„
  /// Ø£Ùˆ ÙŠØ­Ø°Ù Ø£ÙŠ Ø¹Ù…Ù„ÙŠØ© Ø³Ø§Ø¨Ù‚Ø©ØŒ Ø­ØªÙ‰ ÙŠØ¶Ù„ Ø§Ù„Ø³Ø¬Ù„ Ù‚Ø§Ø¨Ù„Ø§Ù‹ Ù„Ù„ØªØ¯Ù‚ÙŠÙ‚. Ù„Ùˆ Ø§Ù„Ø­Ø³Ø§Ø¨
  /// Ø£ØµÙ„Ø§Ù‹ Ù…ØªÙˆØ§Ø²Ù†ØŒ Ù…Ø§ Ø¨ÙŠÙ†Ø´Ø¦ Ø´ÙŠ.
  Future<void> reconcileAccount({required String accountId, required double actualBalance, String note = 'ØªØ³ÙˆÙŠØ© Ø§Ù„Ø­Ø³Ø§Ø¨'}) async {
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('Ø§Ù„Ø­Ø³Ø§Ø¨ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    final diff = computeReconciliationDiff(finance: _snapshot, accountId: accountId, actualBalance: actualBalance);
    if (diff.isBalanced) return;
    final categoryId = await _reconciliationCategoryId();
    await addTransaction(amount: diff.adjustmentAmount, type: diff.adjustmentType!, categoryId: categoryId, accountId: accountId, note: note);
  }

  /// ÙŠØ±Ø¬Ù‘Ø¹ Ù…Ø¹Ø±Ù‘Ù ØªØµÙ†ÙŠÙ Ø§Ù„ØªØ³ÙˆÙŠØ© Ø§Ù„Ø­Ù‚ÙŠÙ‚ÙŠ (UUID)ØŒ ÙˆÙŠÙ†Ø´Ø¦Ù‡ Ù…Ø±Ø© ÙˆØ­Ø¯Ø© Ù„Ùˆ Ù…Ø§
  /// ÙƒØ§Ù† Ù…ÙˆØ¬ÙˆØ¯Ø§Ù‹ Ø¨Ø¹Ø¯. `active: false` Ø­ØªÙ‰ Ù…Ø§ ÙŠØ¸Ù‡Ø± ÙƒØ®ÙŠØ§Ø± Ø¹Ø§Ø¯ÙŠ Ø¨Ù‚Ø§Ø¦Ù…Ø©
  /// Ø§Ø®ØªÙŠØ§Ø± ØªØµÙ†ÙŠÙ Ù„Ø¹Ù…Ù„ÙŠØ© ÙŠØ¯ÙˆÙŠØ© â€” Ø§Ø³ØªØ¹Ù…Ø§Ù„Ù‡ Ø§Ù„ÙˆØ­ÙŠØ¯ Ù…Ù† Ù‡ÙˆÙ†.
  Future<String> _reconciliationCategoryId() async {
    final existing = _snapshot.categories.where((item) => item.name == reconciliationCategoryName).firstOrNull;
    if (existing != null) return existing.id;
    final category = FinanceCategory(id: _id(), name: reconciliationCategoryName, iconCode: 0xe574, type: FinanceCategoryType.both, active: false);
    await _saveMeta(_copy(categories: [..._snapshot.categories, category]));
    return category.id;
  }

  Future<void> addTemplate({required String name, required double amount, required FinanceTransactionType type, required String categoryId, required String accountId, String note = ''}) async {
    if (name.trim().isEmpty) throw const FormatException('Ø§Ø³Ù… Ø§Ù„Ù‚Ø§Ù„Ø¨ Ù…Ø·Ù„ÙˆØ¨');
    if (amount <= 0) throw const FormatException('Ø£Ø¯Ø®Ù„ Ù…Ø¨Ù„ØºØ§Ù‹ Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    final template = TransactionTemplate(id: _id(), name: name.trim(), amount: amount, type: type, categoryId: categoryId, accountId: accountId, note: note.trim());
    await _saveMeta(_copy(templates: [..._snapshot.templates, template]));
  }

  Future<void> deleteTemplate(String id) async => _saveMeta(_copy(templates: _snapshot.templates.where((item) => item.id != id).toList()));

  /// ÙŠÙ†Ø´Ø¦ Ø¹Ù…Ù„ÙŠØ© ÙØ¹Ù„ÙŠØ© Ù…Ù† Ù‚Ø§Ù„Ø¨ Ù…Ø­ÙÙˆØ¸ â€” Ù†ÙØ³ Ù…Ø³Ø§Ø± `addTransaction` Ø§Ù„Ø¹Ø§Ø¯ÙŠØŒ
  /// ÙÙ‚Ø· Ø§Ù„Ù‚ÙŠÙ… Ù…Ø¹Ø¨Ù‘Ø£Ø© Ù…Ø³Ø¨Ù‚Ø§Ù‹ Ù…Ù† Ø§Ù„Ù‚Ø§Ù„Ø¨.
  Future<void> addTransactionFromTemplate(TransactionTemplate template, {DateTime? date}) => addTransaction(amount: template.amount, type: template.type, categoryId: template.categoryId, accountId: template.accountId, date: date, note: template.note);

  Future<void> addRecurringTransaction({required String name, required double amount, required FinanceTransactionType type, required String categoryId, required String accountId, required Recurrence recurrence, required DateTime startDate, DateTime? endDate, String note = ''}) async {
    if (name.trim().isEmpty) throw const FormatException('Ø§Ø³Ù… Ù‚Ø§Ø¹Ø¯Ø© Ø§Ù„ØªÙƒØ±Ø§Ø± Ù…Ø·Ù„ÙˆØ¨');
    if (amount <= 0) throw const FormatException('Ø£Ø¯Ø®Ù„ Ù…Ø¨Ù„ØºØ§Ù‹ Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    if (endDate != null && endDate.isBefore(startDate)) throw const FormatException('ØªØ§Ø±ÙŠØ® Ø§Ù„Ø§Ù†ØªÙ‡Ø§Ø¡ ÙŠØ¬Ø¨ Ø£Ù† ÙŠÙƒÙˆÙ† Ø¨Ø¹Ø¯ ØªØ§Ø±ÙŠØ® Ø§Ù„Ø¨Ø¯Ø¡');
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('Ø§Ù„Ø­Ø³Ø§Ø¨ ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯');
    final rule = RecurringTransaction(id: _id(), name: name.trim(), amount: amount, type: type, categoryId: categoryId, accountId: accountId, recurrence: recurrence, startDate: startDate, endDate: endDate, note: note.trim());
    await _saveMeta(_copy(recurringTransactions: [..._snapshot.recurringTransactions, rule]));
    await _materializeRecurring(_snapshot);
    _recordAudit(AuditAction.created, entityType: 'recurringTransaction', entityId: rule.id, event: AuditEvent.recurringRuleCreated, args: {'name': rule.name}, metadata: {'amount': amount, 'type': type.name});
  }

  Future<void> updateRecurringTransaction(RecurringTransaction rule) async {
    if (rule.name.trim().isEmpty) throw const FormatException('Ø§Ø³Ù… Ù‚Ø§Ø¹Ø¯Ø© Ø§Ù„ØªÙƒØ±Ø§Ø± Ù…Ø·Ù„ÙˆØ¨');
    if (rule.amount <= 0) throw const FormatException('Ø£Ø¯Ø®Ù„ Ù…Ø¨Ù„ØºØ§Ù‹ Ø£ÙƒØ¨Ø± Ù…Ù† ØµÙØ±');
    if (rule.endDate != null && rule.endDate!.isBefore(rule.startDate)) throw const FormatException('ØªØ§Ø±ÙŠØ® Ø§Ù„Ø§Ù†ØªÙ‡Ø§Ø¡ ÙŠØ¬Ø¨ Ø£Ù† ÙŠÙƒÙˆÙ† Ø¨Ø¹Ø¯ ØªØ§Ø±ÙŠØ® Ø§Ù„Ø¨Ø¯Ø¡');
    final index = _snapshot.recurringTransactions.indexWhere((item) => item.id == rule.id);
    if (index < 0) throw const FormatException('Ù‚Ø§Ø¹Ø¯Ø© Ø§Ù„ØªÙƒØ±Ø§Ø± ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯Ø©');
    final rules = [..._snapshot.recurringTransactions]..[index] = rule;
    await _saveMeta(_copy(recurringTransactions: rules));
    if (rule.active) await _materializeRecurring(_snapshot);
  }

  /// ÙŠÙˆÙ‚Ù Ù‚Ø§Ø¹Ø¯Ø© Ø§Ù„ØªÙƒØ±Ø§Ø± Ø¨Ø¯Ù„ Ø­Ø°ÙÙ‡Ø§ â€” Ø§Ù„Ø¹Ù…Ù„ÙŠØ§Øª Ø§Ù„Ù…ØªÙˆÙ„Ù‘Ø¯Ø© Ø£ØµÙ„Ø§Ù‹ Ø¨ØªØ¶Ù„ Ø¨Ø³Ø¬Ù„
  /// Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… Ø¨Ù„Ø§ Ù…Ø³Ø§Ø³ØŒ ÙˆÙ…Ø§ÙÙŠ ØªÙˆÙ„ÙŠØ¯ Ø¬Ø¯ÙŠØ¯ Ø¨Ø¹Ø¯Ù‡Ø§.
  Future<void> deactivateRecurringTransaction(String id) async {
    final index = _snapshot.recurringTransactions.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('Ù‚Ø§Ø¹Ø¯Ø© Ø§Ù„ØªÙƒØ±Ø§Ø± ØºÙŠØ± Ù…ÙˆØ¬ÙˆØ¯Ø©');
    final current = _snapshot.recurringTransactions[index];
    final rules = [..._snapshot.recurringTransactions]..[index] = RecurringTransaction(id: current.id, name: current.name, amount: current.amount, type: current.type, categoryId: current.categoryId, accountId: current.accountId, recurrence: current.recurrence, startDate: current.startDate, endDate: current.endDate, note: current.note, active: false);
    await _saveMeta(_copy(recurringTransactions: rules));
  }

  Future<void> deleteRecurringTransaction(String id) async {
    final current = _snapshot.recurringTransactions.where((item) => item.id == id).firstOrNull;
    await _saveMeta(_copy(recurringTransactions: _snapshot.recurringTransactions.where((item) => item.id != id).toList()));
    if (current != null) _recordAudit(AuditAction.deleted, entityType: 'recurringTransaction', entityId: id, event: AuditEvent.recurringRuleDeleted, args: {'name': current.name});
  }

  Future<void> replaceSnapshot(FinanceSnapshot snapshot) async => _save(snapshot);

  FinanceSnapshot get _snapshot => state.valueOrNull ?? const FinanceSnapshot();
  FinanceSnapshot _copy({List<Account>? accounts, List<FinanceTransaction>? transactions, List<FinanceCategory>? categories, List<Bill>? bills, List<Subscription>? subscriptions, List<Budget>? budgets, List<Goal>? goals, List<TransactionTemplate>? templates, List<RecurringTransaction>? recurringTransactions}) => FinanceSnapshot(accounts: accounts ?? _snapshot.accounts, transactions: transactions ?? _snapshot.transactions, categories: categories ?? _snapshot.categories, bills: bills ?? _snapshot.bills, subscriptions: subscriptions ?? _snapshot.subscriptions, budgets: budgets ?? _snapshot.budgets, goals: goals ?? _snapshot.goals, templates: templates ?? _snapshot.templates, recurringTransactions: recurringTransactions ?? _snapshot.recurringTransactions);
  /// ÙƒØªØ§Ø¨Ø© Ù…Ø³ØªÙ†Ø¯ meta ÙÙ‚Ø· (Ø­Ø³Ø§Ø¨Ø§Øª/ØªØµÙ†ÙŠÙØ§Øª/Ù…ÙŠØ²Ø§Ù†ÙŠØ§Øª/Ø£Ù‡Ø¯Ø§Ù).
  Future<void> _saveMeta(FinanceSnapshot snapshot) => _apply(snapshot, () => repository.saveMeta(snapshot));

  /// ÙƒØªØ§Ø¨Ø© Ø³Ø¬Ù„ ÙˆØ§Ø­Ø¯ Ø¨Ù„Ø§ Ù„Ù…Ø³ Ø¨Ø§Ù‚ÙŠ Ø§Ù„Ø³Ø¬Ù„Ø§Øª.
  Future<void> _upsert(FinanceSnapshot snapshot, FinanceCollection collection, String id, Map<String, dynamic> data, {DateTime? expectedUpdatedAt}) =>
      _apply(snapshot, () => repository.upsertRecord(collection, id, data, expectedUpdatedAt: expectedUpdatedAt));

  Future<void> _delete(FinanceSnapshot snapshot, FinanceCollection collection, String id) =>
      _apply(snapshot, () => repository.deleteRecord(collection, id));

  Future<void> _apply(FinanceSnapshot snapshot, Future<void> Function() operation) async {
    final generation = ++_generation;
    final previous = state;
    // ØªØ­Ø¯ÙŠØ« Ù…ØªÙØ§Ø¦Ù„ ÙÙˆØ±ÙŠ (Local-first): Ù†Ø­Ø¯Ù‘Ø« Ø§Ù„ÙˆØ§Ø¬Ù‡Ø© ÙÙˆØ±Ø§Ù‹ (0ms) Ù„ØªÙƒÙˆÙ† Ø§Ø³ØªØ¬Ø§Ø¨Ø© Ø³Ø±ÙŠØ¹Ø© Ø¬Ø¯Ø§Ù‹ Ù„Ù„Ù…Ø³ØªØ®Ø¯Ù…
    if (mounted) state = AsyncData(snapshot);
    try {
      await operation();
      if (!mounted || generation != _generation) return;
    } catch (error, stack) {
      if (mounted && generation == _generation) state = previous;
      reportSyncFailure('FinanceController._apply', error, stack);
      Error.throwWithStackTrace(error, stack);
    }
  }

  /// ÙƒØªØ§Ø¨Ø© Ø§Ù„Ù„Ù‚Ø·Ø© ÙƒØ§Ù…Ù„Ø© â€” **Ù„Ø§Ø³ØªØ¹Ø§Ø¯Ø© Ø§Ù„Ù†Ø³Ø®Ø© Ø§Ù„Ø§Ø­ØªÙŠØ§Ø·ÙŠØ© ÙÙ‚Ø·** (`replaceSnapshot`).
  /// Ù„Ù„ØªØ­Ø±ÙŠØ± Ø§Ù„Ø¹Ø§Ø¯ÙŠ Ø§Ø³ØªØ¹Ù…Ù„ `_saveMeta` Ø£Ùˆ `_upsert` Ø£Ùˆ `_delete`.
  Future<void> _save(FinanceSnapshot snapshot) async {
    final generation = ++_generation;
    final previous = state;
    state = const AsyncLoading();
    try {
      await repository.save(snapshot);
      if (!mounted || generation != _generation) return;
      state = AsyncData(snapshot);
    } catch (error, stack) {
      if (mounted && generation == _generation) state = previous;
      reportSyncFailure('FinanceController._save', error, stack);
      Error.throwWithStackTrace(error, stack);
    }
  }
  // ÙƒØ§Ù† `microsecondsSinceEpoch_ØªØ³Ù„Ø³Ù„`ØŒ ÙˆØ§Ù„ØªØ³Ù„Ø³Ù„ Ø¨ÙŠØªØµÙÙ‘Ø± Ù…Ø¹ ÙƒÙ„ ØªØ´ØºÙŠÙ„ â€”
  // ÙŠØ¹Ù†ÙŠ Ù…Ø¹Ø±Ù‘ÙØ§Øª Ù…ØªÙƒØ±Ù‘Ø±Ø© Ø¨ÙŠÙ† Ø§Ù„Ø¬Ù„Ø³Ø§Øª. UUID v4 Ø¨ÙŠØ­Ù„Ù‘Ù‡Ø§ Ù†Ù‡Ø§Ø¦ÙŠØ§Ù‹.
  String _id() => newId();

}
