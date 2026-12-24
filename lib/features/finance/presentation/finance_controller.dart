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
  // الحفظ محلي بالكامل حالياً بناءً على طلب المستخدم لمنع أي أخطاء شبكة أو سحابية
  return LocalFinanceRepository(preferences);
});
final financeControllerProvider = StateNotifierProvider<FinanceController, AsyncValue<FinanceSnapshot>>((ref) {
  final repository = ref.watch(financeRepositoryProvider);
  final controller = FinanceController(
    repository,
    ref.watch(reminderServiceProvider),
    ref.watch(auditRepositoryProvider),
  );
  // ربط onRemoteRefresh بعد بناء الـcontroller — يكسر الدائرة المرجعية:
  // الـprovider يُنشئ الـcache ثم يُسلّمه callback الـcontroller.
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

  /// عدّاد يتزايد مع كل عملية بتكتب `state` — الحماية من سباق التزامن
  /// اللي دخل مع المزامنة اللحظية (Sprint 8): `load()` ممكن ينطلق من
  /// حدث Realtime بالتوازي مع كتابة متفائلة محلية جارية (`addTransaction`
  /// إلخ). بلا هالحماية، لو رجعت `load()` القديمة بعد ما الكتابة
  /// المحلية الأحدث خلّصت، بتكتب فوقها ببيانات قديمة بصمت.
  ///
  /// كل عملية بتاخد رقم جيلها عند البدء، وقبل ما تكتب `state` بتتأكد
  /// إنها لسا أحدث عملية انطلقت — غير هيك بتتجاهل نتيجتها (مش خطأ،
  /// عملية أحدث فازت وهاد المتوقّع).
  int _generation = 0;

  /// يسجّل فعلاً بسجل التدقيق — بلا ما يوقف العملية الأصلية لو فشل.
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

  /// يُستدعى من [CachedFinanceRepository] عند نجاح التحديث السحابي الخلفي.
  ///
  /// بيطبّق البيانات الطازجة مباشرة بدل إعادة `load()` كاملة — يتجنّب
  /// قراءة ثانية من المحلي وحلقة تحديث مكررة. آمن ضد سباق التزامن:
  /// لو جاء حدث Realtime أسرع (generation أعلى) بنتجاهل هالتحديث.
  void applyRemoteSnapshot(FinanceSnapshot snapshot) {
    if (!mounted) return;
    ++_generation;
    state = AsyncData(snapshot);
    // نشغّل _materializeRecurring بالخلفية بلا انتظار — بتدير generation
    // بداخلها، ولو جاء حدث أحدث (Realtime) بتتجاهل نتيجتها تلقائياً.
    _materializeRecurring(snapshot).catchError((_) {});
  }

  /// يحوّل قواعد التكرار المستحقة لعمليات فعلية — يُستدعى بعد كل تحميل.
  /// آمن ضد التكرار: `materializeDueTransactions` بتتجاهل أي مناسبة
  /// معرّفها موجود أصلاً بقائمة العمليات، فتشغيلها المتكرر (كل فتح تطبيق)
  /// ما بينتج عمليات مكررة.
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
        // فشل كتابة مناسبة واحدة ما لازم يوقف الباقي — بترجع بالتحميل
        // التالي وتتجسّد وقتها، لأنها ما انكتبت فما رح تُحسب "موجودة".
        // بس لازم يتسجّل، لا يختفي بصمت — تكرار الفشل معناه مشكلة حقيقية
        // (صلاحيات، شبكة) تستاهل ملاحظة قبل ما يشتكي مستخدم.
        reportSyncFailure('materialize recurring transaction ${transaction.id}', error, stackTrace);
      }
    }
    // عملية أحدث (كتابة تانية، أو `load()` من حدث Realtime) بدأت أثناء
    // ما كنا نولّد المعاملات المستحقة — منتجاهل النتيجة القديمة.
    if (mounted && generation == _generation) {
      state = AsyncData(FinanceSnapshot(accounts: snapshot.accounts, transactions: transactions, categories: snapshot.categories, bills: snapshot.bills, subscriptions: snapshot.subscriptions, budgets: snapshot.budgets, goals: snapshot.goals, templates: snapshot.templates, recurringTransactions: snapshot.recurringTransactions));
    }
  }

  Future<void> addCategory({required String name, required FinanceCategoryType type, int iconCode = 0xe574 /* Icons.category_outlined */, String? parentId}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم التصنيف مطلوب');
    final category = FinanceCategory(id: _id(), name: name.trim(), iconCode: iconCode, type: type, parentId: parentId);
    await _saveMeta(_copy(categories: [..._snapshot.categories, category]));
  }

  Future<void> updateCategory(FinanceCategory category) async {
    if (category.name.trim().isEmpty) throw const FormatException('اسم التصنيف مطلوب');
    final index = _snapshot.categories.indexWhere((item) => item.id == category.id);
    if (index < 0) throw const FormatException('التصنيف غير موجود');
    final categories = [..._snapshot.categories]..[index] = category;
    await _saveMeta(_copy(categories: categories));
  }

  /// يؤرشف تصنيفاً بدل حذفه — العمليات والفواتير والاشتراكات والميزانيات
  /// القديمة بتضل تحمل `categoryId` القديم بمعناه الأصلي، وبس ما بيظهر
  /// كخيار عند إضافة سجل جديد.
  Future<void> archiveCategory(String id) async {
    final index = _snapshot.categories.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('التصنيف غير موجود');
    final current = _snapshot.categories[index];
    final categories = [..._snapshot.categories]..[index] = FinanceCategory(id: current.id, name: current.name, iconCode: current.iconCode, type: current.type, parentId: current.parentId, active: false);
    await _saveMeta(_copy(categories: categories));
  }

  Future<void> unarchiveCategory(String id) async {
    final index = _snapshot.categories.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('التصنيف غير موجود');
    final current = _snapshot.categories[index];
    final categories = [..._snapshot.categories]..[index] = FinanceCategory(id: current.id, name: current.name, iconCode: current.iconCode, type: current.type, parentId: current.parentId, active: true);
    await _saveMeta(_copy(categories: categories));
  }

  Future<void> addAccount({required String name, required AccountType type, double openingBalance = 0}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم الحساب مطلوب');
    final account = Account(id: _id(), name: name.trim(), type: type, currency: 'JOD', openingBalance: openingBalance);
    await _saveMeta(_copy(accounts: [..._snapshot.accounts, account]));
    _recordAudit(AuditAction.created, entityType: 'account', entityId: account.id, event: AuditEvent.accountCreated, args: {'name': account.name});
  }
  /// يرجّع معرّف العملية الجديدة — الإيجارات (`RentController`) بتحفظه
  /// لتربط الدفعة بحركتها بـ«المال» بالاتجاهين.
  Future<String> addTransaction({required double amount, required FinanceTransactionType type, required String categoryId, required String accountId, DateTime? date, String note = '', String? toAccountId}) async {
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('الحساب غير موجود');
    if (type == FinanceTransactionType.transfer && (toAccountId == null || toAccountId == accountId)) throw const FormatException('اختر حساباً مختلفاً للتحويل');
    if (type == FinanceTransactionType.transfer && !_snapshot.accounts.any((item) => item.id == toAccountId)) throw const FormatException('الحساب المحول إليه غير موجود');
    final resolvedCategoryId = await _resolveCategoryId(categoryId, type);
    final transaction = FinanceTransaction(id: _id(), amount: amount, type: type, categoryId: resolvedCategoryId, accountId: accountId, date: date ?? DateTime.now(), note: note.trim(), toAccountId: toAccountId, createdAt: DateTime.now());
    await _upsert(_copy(transactions: [transaction, ..._snapshot.transactions]), FinanceCollection.transactions, transaction.id, transaction.toJson());
    _recordAudit(AuditAction.created, entityType: 'financeTransaction', entityId: transaction.id, event: AuditEvent.transactionCreated, args: {'type': type.name, 'amount': formatMoney(amount)}, metadata: {'amount': amount, 'type': type.name});
    return transaction.id;
  }

  /// معرّف تصنيف بالاسم، وينشئه مرة وحدة لو ما كان موجوداً — نفس فكرة
  /// `_reconciliationCategoryId` بس تصنيف ظاهر عادي («إيجارات»، «سكن»)
  /// يقدر المستخدم يختاره يدوياً كمان.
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
    if (name.trim().isEmpty) throw const FormatException('اسم الفاتورة مطلوب');
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('الحساب غير موجود');
    if (reminderEnabled && reminderAt == null) throw const FormatException('اختر وقت التذكير');
    final resolvedCategoryId = await ensureCategoryId(name: categoryId == 'bills' ? 'Bills' : categoryId, type: FinanceCategoryType.expense);
    final bill = Bill(id: _id(), name: name.trim(), amount: amount, dueDate: dueDate, categoryId: resolvedCategoryId, accountId: accountId, recurrence: recurrence, reminderEnabled: reminderEnabled, reminderAt: reminderAt);
    await _upsert(_copy(bills: [..._snapshot.bills, bill]), FinanceCollection.bills, bill.id, bill.toJson());
    await _syncBillReminder(bill);
  }
  Future<void> addSubscription({required String name, required double amount, required DateTime nextPayment, required String accountId, Recurrence recurrence = Recurrence.monthly}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم الاشتراك مطلوب');
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('الحساب غير موجود');
    final categoryId = await ensureCategoryId(name: 'Subscriptions', type: FinanceCategoryType.expense);
    final subscription = Subscription(id: _id(), name: name.trim(), amount: amount, nextPayment: nextPayment, categoryId: categoryId, accountId: accountId, recurrence: recurrence);
    await _upsert(_copy(subscriptions: [..._snapshot.subscriptions, subscription]), FinanceCollection.subscriptions, subscription.id, subscription.toJson());
  }
  Future<void> addBudget({required String categoryId, required double amount, DateTime? month}) async {
    if (amount <= 0) throw const FormatException('أدخل ميزانية أكبر من صفر');
    final resolvedCategoryId = await ensureCategoryId(name: categoryId, type: FinanceCategoryType.expense);
    await _saveMeta(_copy(budgets: [..._snapshot.budgets, Budget(id: _id(), categoryId: resolvedCategoryId, amount: amount, month: month ?? DateTime.now())]));
  }

  Future<void> updateBudget(Budget budget) async {
    if (budget.amount <= 0) throw const FormatException('أدخل ميزانية أكبر من صفر');
    final index = _snapshot.budgets.indexWhere((item) => item.id == budget.id);
    if (index < 0) throw const FormatException('الميزانية غير موجودة');
    final budgets = [..._snapshot.budgets]..[index] = budget;
    await _saveMeta(_copy(budgets: budgets));
  }

  Future<void> deleteBudget(String id) async => _saveMeta(_copy(budgets: _snapshot.budgets.where((item) => item.id != id).toList()));
  Future<void> addGoal({required String name, required double target, required DateTime deadline}) async { if (name.trim().isEmpty || target <= 0) throw const FormatException('أدخل اسم الهدف والمبلغ'); await _saveMeta(_copy(goals: [..._snapshot.goals, Goal(id: _id(), name: name.trim(), targetAmount: target, currentAmount: 0, deadline: deadline)])); }

  Future<void> updateGoal(Goal goal) async {
    final index = _snapshot.goals.indexWhere((item) => item.id == goal.id);
    if (index < 0) throw const FormatException('الهدف غير موجود');
    final goals = [..._snapshot.goals]..[index] = goal;
    await _saveMeta(_copy(goals: goals));
  }

  Future<void> deleteGoal(String id) async {
    final goals = _snapshot.goals.where((item) => item.id != id).toList();
    await _saveMeta(_copy(goals: goals));
  }

  Future<void> completeGoal(String id) async {
    final index = _snapshot.goals.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('الهدف غير موجود');
    final goal = _snapshot.goals[index];
    await updateGoal(Goal(id: goal.id, name: goal.name, targetAmount: goal.targetAmount, currentAmount: goal.targetAmount, deadline: goal.deadline, description: goal.description));
  }

  // تعديل وحذف الفواتير والاشتراكات: ما كانت موجودة قبل، وبتكمّل
  // سطح الـCRUD حتى ما يضطر المستخدم يحذف ويعيد الإنشاء.

  // `expectedUpdatedAt` بكل تعديل هو شرط التزامن التفاؤلي: لو تغيّر
  // السجل من جهاز آخر بعد ما قرأناه، بترتمي ConcurrentModificationConflict
  // وما بتنكتب — نفس نمط `PeopleController.updateTransactionSchedule`.

  Future<void> updateBill(Bill bill) async {
    final index = _snapshot.bills.indexWhere((item) => item.id == bill.id);
    if (index < 0) throw const FormatException('الفاتورة غير موجودة');
    if (bill.reminderEnabled && bill.reminderAt == null) throw const FormatException('اختر وقت التذكير');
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

  /// يجدول أو يلغي تذكير الفاتورة حسب `reminderEnabled` — نفس نمط
  /// `PeopleController._syncReminder`. بيلغي أيضاً لو الفاتورة انسددت
  /// أو موعد التذكير صار بالماضي، حتى ما يظل إشعار قديم معلّق.
  Future<void> _syncBillReminder(Bill bill) async {
    if (bill.paid || !bill.reminderEnabled || bill.reminderAt == null || bill.reminderAt!.isBefore(DateTime.now())) {
      await reminderService.cancel(bill.id);
      return;
    }
    await reminderService.schedule(id: bill.id, title: 'فاتورة ${bill.name}', body: 'موعد التسديد ${formatDate(bill.dueDate)} — ${formatMoney(bill.amount)}', at: bill.reminderAt!);
  }

  Future<void> updateSubscription(Subscription subscription) async {
    final index = _snapshot.subscriptions.indexWhere((item) => item.id == subscription.id);
    if (index < 0) throw const FormatException('الاشتراك غير موجود');
    final current = _snapshot.subscriptions[index];
    final updated = Subscription(id: subscription.id, name: subscription.name, amount: subscription.amount, nextPayment: subscription.nextPayment, categoryId: subscription.categoryId, accountId: subscription.accountId, recurrence: subscription.recurrence, active: subscription.active, updatedAt: DateTime.now());
    final subscriptions = [..._snapshot.subscriptions]..[index] = updated;
    await _upsert(_copy(subscriptions: subscriptions), FinanceCollection.subscriptions, updated.id, updated.toJson(), expectedUpdatedAt: current.updatedAt);
  }

  Future<void> deleteSubscription(String id) async =>
      _delete(_copy(subscriptions: _snapshot.subscriptions.where((item) => item.id != id).toList()), FinanceCollection.subscriptions, id);

  Future<void> updateTransaction(FinanceTransaction transaction) async {
    final index = _snapshot.transactions.indexWhere((item) => item.id == transaction.id);
    if (index < 0) throw const FormatException('العملية غير موجودة');
    if (transaction.amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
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

  /// يسوّي حساباً مع رصيده الفعلي بإنشاء عملية تصحيحية صريحة — لا يعدّل
  /// أو يحذف أي عملية سابقة، حتى يضل السجل قابلاً للتدقيق. لو الحساب
  /// أصلاً متوازن، ما بينشئ شي.
  Future<void> reconcileAccount({required String accountId, required double actualBalance, String note = 'تسوية الحساب'}) async {
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('الحساب غير موجود');
    final diff = computeReconciliationDiff(finance: _snapshot, accountId: accountId, actualBalance: actualBalance);
    if (diff.isBalanced) return;
    final categoryId = await _reconciliationCategoryId();
    await addTransaction(amount: diff.adjustmentAmount, type: diff.adjustmentType!, categoryId: categoryId, accountId: accountId, note: note);
  }

  /// يرجّع معرّف تصنيف التسوية الحقيقي (UUID)، وينشئه مرة وحدة لو ما
  /// كان موجوداً بعد. `active: false` حتى ما يظهر كخيار عادي بقائمة
  /// اختيار تصنيف لعملية يدوية — استعماله الوحيد من هون.
  Future<String> _reconciliationCategoryId() async {
    final existing = _snapshot.categories.where((item) => item.name == reconciliationCategoryName).firstOrNull;
    if (existing != null) return existing.id;
    final category = FinanceCategory(id: _id(), name: reconciliationCategoryName, iconCode: 0xe574, type: FinanceCategoryType.both, active: false);
    await _saveMeta(_copy(categories: [..._snapshot.categories, category]));
    return category.id;
  }

  Future<void> addTemplate({required String name, required double amount, required FinanceTransactionType type, required String categoryId, required String accountId, String note = ''}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم القالب مطلوب');
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    final template = TransactionTemplate(id: _id(), name: name.trim(), amount: amount, type: type, categoryId: categoryId, accountId: accountId, note: note.trim());
    await _saveMeta(_copy(templates: [..._snapshot.templates, template]));
  }

  Future<void> deleteTemplate(String id) async => _saveMeta(_copy(templates: _snapshot.templates.where((item) => item.id != id).toList()));

  /// ينشئ عملية فعلية من قالب محفوظ — نفس مسار `addTransaction` العادي،
  /// فقط القيم معبّأة مسبقاً من القالب.
  Future<void> addTransactionFromTemplate(TransactionTemplate template, {DateTime? date}) => addTransaction(amount: template.amount, type: template.type, categoryId: template.categoryId, accountId: template.accountId, date: date, note: template.note);

  Future<void> addRecurringTransaction({required String name, required double amount, required FinanceTransactionType type, required String categoryId, required String accountId, required Recurrence recurrence, required DateTime startDate, DateTime? endDate, String note = ''}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم قاعدة التكرار مطلوب');
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    if (endDate != null && endDate.isBefore(startDate)) throw const FormatException('تاريخ الانتهاء يجب أن يكون بعد تاريخ البدء');
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('الحساب غير موجود');
    final rule = RecurringTransaction(id: _id(), name: name.trim(), amount: amount, type: type, categoryId: categoryId, accountId: accountId, recurrence: recurrence, startDate: startDate, endDate: endDate, note: note.trim());
    await _saveMeta(_copy(recurringTransactions: [..._snapshot.recurringTransactions, rule]));
    await _materializeRecurring(_snapshot);
    _recordAudit(AuditAction.created, entityType: 'recurringTransaction', entityId: rule.id, event: AuditEvent.recurringRuleCreated, args: {'name': rule.name}, metadata: {'amount': amount, 'type': type.name});
  }

  Future<void> updateRecurringTransaction(RecurringTransaction rule) async {
    if (rule.name.trim().isEmpty) throw const FormatException('اسم قاعدة التكرار مطلوب');
    if (rule.amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    if (rule.endDate != null && rule.endDate!.isBefore(rule.startDate)) throw const FormatException('تاريخ الانتهاء يجب أن يكون بعد تاريخ البدء');
    final index = _snapshot.recurringTransactions.indexWhere((item) => item.id == rule.id);
    if (index < 0) throw const FormatException('قاعدة التكرار غير موجودة');
    final rules = [..._snapshot.recurringTransactions]..[index] = rule;
    await _saveMeta(_copy(recurringTransactions: rules));
    if (rule.active) await _materializeRecurring(_snapshot);
  }

  /// يوقف قاعدة التكرار بدل حذفها — العمليات المتولّدة أصلاً بتضل بسجل
  /// المستخدم بلا مساس، ومافي توليد جديد بعدها.
  Future<void> deactivateRecurringTransaction(String id) async {
    final index = _snapshot.recurringTransactions.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('قاعدة التكرار غير موجودة');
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
  /// كتابة مستند meta فقط (حسابات/تصنيفات/ميزانيات/أهداف).
  Future<void> _saveMeta(FinanceSnapshot snapshot) => _apply(snapshot, () => repository.saveMeta(snapshot));

  /// كتابة سجل واحد بلا لمس باقي السجلات.
  Future<void> _upsert(FinanceSnapshot snapshot, FinanceCollection collection, String id, Map<String, dynamic> data, {DateTime? expectedUpdatedAt}) =>
      _apply(snapshot, () => repository.upsertRecord(collection, id, data, expectedUpdatedAt: expectedUpdatedAt));

  Future<void> _delete(FinanceSnapshot snapshot, FinanceCollection collection, String id) =>
      _apply(snapshot, () => repository.deleteRecord(collection, id));

  Future<void> _apply(FinanceSnapshot snapshot, Future<void> Function() operation) async {
    final generation = ++_generation;
    final previous = state;
    // تحديث متفائل فوري (Local-first): نحدّث الواجهة فوراً (0ms) لتكون استجابة سريعة جداً للمستخدم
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

  /// كتابة اللقطة كاملة — **لاستعادة النسخة الاحتياطية فقط** (`replaceSnapshot`).
  /// للتحرير العادي استعمل `_saveMeta` أو `_upsert` أو `_delete`.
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
  // كان `microsecondsSinceEpoch_تسلسل`، والتسلسل بيتصفّر مع كل تشغيل —
  // يعني معرّفات متكرّرة بين الجلسات. UUID v4 بيحلّها نهائياً.
  String _id() => newId();

}
