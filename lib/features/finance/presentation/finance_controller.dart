import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/data/identifiers.dart';
import '../../../core/settings/settings_controller.dart';
import '../data/firebase_finance_repository.dart';
import '../data/local_finance_repository.dart';
import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';

final financeRepositoryProvider = Provider<FinanceRepository>((ref) {
  final auth = ref.watch(authControllerProvider);
  final preferences = ref.watch(sharedPreferencesProvider);
  return auth.status == AuthStatus.authenticated ? FirebaseFinanceRepository(auth.user!.uid) : LocalFinanceRepository(preferences);
});
final financeControllerProvider = StateNotifierProvider<FinanceController, AsyncValue<FinanceSnapshot>>((ref) => FinanceController(ref.watch(financeRepositoryProvider)));

class FinanceController extends StateNotifier<AsyncValue<FinanceSnapshot>> {
  FinanceController(this.repository) : super(const AsyncLoading()) { load(); }
  final FinanceRepository repository;
  Future<void> load() async { try { state = AsyncData(await repository.load()); } catch (error, stack) { state = AsyncError(error, stack); } }

  Future<void> addAccount({required String name, required AccountType type, double openingBalance = 0}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم الحساب مطلوب');
    await _saveMeta(_copy(accounts: [..._snapshot.accounts, Account(id: _id(), name: name.trim(), type: type, currency: 'JOD', openingBalance: openingBalance)]));
  }
  Future<void> addTransaction({required double amount, required FinanceTransactionType type, required String categoryId, required String accountId, DateTime? date, String note = '', String? toAccountId}) async {
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('الحساب غير موجود');
    if (type == FinanceTransactionType.transfer && (toAccountId == null || toAccountId == accountId)) throw const FormatException('اختر حساباً مختلفاً للتحويل');
    if (type == FinanceTransactionType.transfer && !_snapshot.accounts.any((item) => item.id == toAccountId)) throw const FormatException('الحساب المحول إليه غير موجود');
    final transaction = FinanceTransaction(id: _id(), amount: amount, type: type, categoryId: categoryId, accountId: accountId, date: date ?? DateTime.now(), note: note.trim(), toAccountId: toAccountId, createdAt: DateTime.now());
    await _upsert(_copy(transactions: [transaction, ..._snapshot.transactions]), FinanceCollection.transactions, transaction.id, transaction.toJson());
  }
  Future<void> addBill({required String name, required double amount, required DateTime dueDate, required String accountId, String categoryId = 'bills'}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم الفاتورة مطلوب');
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    final bill = Bill(id: _id(), name: name.trim(), amount: amount, dueDate: dueDate, categoryId: categoryId, accountId: accountId);
    await _upsert(_copy(bills: [..._snapshot.bills, bill]), FinanceCollection.bills, bill.id, bill.toJson());
  }
  Future<void> addSubscription({required String name, required double amount, required DateTime nextPayment, required String accountId, Recurrence recurrence = Recurrence.monthly}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم الاشتراك مطلوب');
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    final subscription = Subscription(id: _id(), name: name.trim(), amount: amount, nextPayment: nextPayment, categoryId: 'subscriptions', accountId: accountId, recurrence: recurrence);
    await _upsert(_copy(subscriptions: [..._snapshot.subscriptions, subscription]), FinanceCollection.subscriptions, subscription.id, subscription.toJson());
  }
  Future<void> addBudget({required String categoryId, required double amount, DateTime? month}) async { if (amount <= 0) throw const FormatException('أدخل ميزانية أكبر من صفر'); await _saveMeta(_copy(budgets: [..._snapshot.budgets, Budget(id: _id(), categoryId: categoryId, amount: amount, month: month ?? DateTime.now())])); }
  Future<void> addGoal({required String name, required double target, required DateTime deadline}) async { if (name.trim().isEmpty || target <= 0) throw const FormatException('أدخل اسم الهدف والمبلغ'); await _saveMeta(_copy(goals: [..._snapshot.goals, Goal(id: _id(), name: name.trim(), targetAmount: target, currentAmount: 0, deadline: deadline)])); }
  // تعديل وحذف الفواتير والاشتراكات: ما كانت موجودة قبل، وبتكمّل
  // سطح الـCRUD حتى ما يضطر المستخدم يحذف ويعيد الإنشاء.

  Future<void> updateBill(Bill bill) async {
    final index = _snapshot.bills.indexWhere((item) => item.id == bill.id);
    if (index < 0) throw const FormatException('الفاتورة غير موجودة');
    final bills = [..._snapshot.bills]..[index] = bill;
    await _upsert(_copy(bills: bills), FinanceCollection.bills, bill.id, bill.toJson());
  }

  Future<void> deleteBill(String id) async =>
      _delete(_copy(bills: _snapshot.bills.where((item) => item.id != id).toList()), FinanceCollection.bills, id);

  Future<void> updateSubscription(Subscription subscription) async {
    final index = _snapshot.subscriptions.indexWhere((item) => item.id == subscription.id);
    if (index < 0) throw const FormatException('الاشتراك غير موجود');
    final subscriptions = [..._snapshot.subscriptions]..[index] = subscription;
    await _upsert(_copy(subscriptions: subscriptions), FinanceCollection.subscriptions, subscription.id, subscription.toJson());
  }

  Future<void> deleteSubscription(String id) async =>
      _delete(_copy(subscriptions: _snapshot.subscriptions.where((item) => item.id != id).toList()), FinanceCollection.subscriptions, id);

  Future<void> updateTransaction(FinanceTransaction transaction) async {
    final index = _snapshot.transactions.indexWhere((item) => item.id == transaction.id);
    if (index < 0) throw const FormatException('العملية غير موجودة');
    if (transaction.amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    final transactions = [..._snapshot.transactions]..[index] = transaction;
    await _upsert(_copy(transactions: transactions), FinanceCollection.transactions, transaction.id, transaction.toJson());
  }

  Future<void> deleteTransaction(String id) async => _delete(_copy(transactions: _snapshot.transactions.where((item) => item.id != id).toList()), FinanceCollection.transactions, id);
  Future<void> replaceSnapshot(FinanceSnapshot snapshot) async => _save(snapshot);

  FinanceSnapshot get _snapshot => state.valueOrNull ?? const FinanceSnapshot();
  FinanceSnapshot _copy({List<Account>? accounts, List<FinanceTransaction>? transactions, List<Bill>? bills, List<Subscription>? subscriptions, List<Budget>? budgets, List<Goal>? goals}) => FinanceSnapshot(accounts: accounts ?? _snapshot.accounts, transactions: transactions ?? _snapshot.transactions, categories: _snapshot.categories, bills: bills ?? _snapshot.bills, subscriptions: subscriptions ?? _snapshot.subscriptions, budgets: budgets ?? _snapshot.budgets, goals: goals ?? _snapshot.goals);
  /// كتابة مستند meta فقط (حسابات/تصنيفات/ميزانيات/أهداف).
  Future<void> _saveMeta(FinanceSnapshot snapshot) => _apply(snapshot, () => repository.saveMeta(snapshot));

  /// كتابة سجل واحد بلا لمس باقي السجلات.
  Future<void> _upsert(FinanceSnapshot snapshot, FinanceCollection collection, String id, Map<String, dynamic> data) =>
      _apply(snapshot, () => repository.upsertRecord(collection, id, data));

  Future<void> _delete(FinanceSnapshot snapshot, FinanceCollection collection, String id) =>
      _apply(snapshot, () => repository.deleteRecord(collection, id));

  Future<void> _apply(FinanceSnapshot snapshot, Future<void> Function() operation) async {
    final previous = state;
    try {
      await operation();
      state = AsyncData(snapshot);
    } catch (error, stack) {
      state = previous;
      Error.throwWithStackTrace(error, stack);
    }
  }

  /// كتابة اللقطة كاملة — **لاستعادة النسخة الاحتياطية فقط** (`replaceSnapshot`).
  /// للتحرير العادي استعمل `_saveMeta` أو `_upsert` أو `_delete`.
  Future<void> _save(FinanceSnapshot snapshot) async { final previous = state; state = const AsyncLoading(); try { await repository.save(snapshot); state = AsyncData(snapshot); } catch (error, stack) { state = previous; Error.throwWithStackTrace(error, stack); } }
  // كان `microsecondsSinceEpoch_تسلسل`، والتسلسل بيتصفّر مع كل تشغيل —
  // يعني معرّفات متكرّرة بين الجلسات. UUID v4 بيحلّها نهائياً.
  String _id() => newId();
}
