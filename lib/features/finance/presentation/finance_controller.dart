import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/auth_controller.dart';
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
  int _idSequence = 0;
  Future<void> load() async { try { state = AsyncData(await repository.load()); } catch (error, stack) { state = AsyncError(error, stack); } }

  Future<void> addAccount({required String name, required AccountType type, double openingBalance = 0}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم الحساب مطلوب');
    await _save(_copy(accounts: [..._snapshot.accounts, Account(id: _id(), name: name.trim(), type: type, currency: 'JOD', openingBalance: openingBalance)]));
  }
  Future<void> addTransaction({required double amount, required FinanceTransactionType type, required String categoryId, required String accountId, DateTime? date, String note = '', String? toAccountId}) async {
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    if (!_snapshot.accounts.any((item) => item.id == accountId)) throw const FormatException('الحساب غير موجود');
    if (type == FinanceTransactionType.transfer && (toAccountId == null || toAccountId == accountId)) throw const FormatException('اختر حساباً مختلفاً للتحويل');
    if (type == FinanceTransactionType.transfer && !_snapshot.accounts.any((item) => item.id == toAccountId)) throw const FormatException('الحساب المحول إليه غير موجود');
    final transaction = FinanceTransaction(id: _id(), amount: amount, type: type, categoryId: categoryId, accountId: accountId, date: date ?? DateTime.now(), note: note.trim(), toAccountId: toAccountId, createdAt: DateTime.now());
    await _save(_copy(transactions: [transaction, ..._snapshot.transactions]));
  }
  Future<void> addBill({required String name, required double amount, required DateTime dueDate, required String accountId, String categoryId = 'bills'}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم الفاتورة مطلوب');
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    await _save(_copy(bills: [..._snapshot.bills, Bill(id: _id(), name: name.trim(), amount: amount, dueDate: dueDate, categoryId: categoryId, accountId: accountId)]));
  }
  Future<void> addSubscription({required String name, required double amount, required DateTime nextPayment, required String accountId, Recurrence recurrence = Recurrence.monthly}) async {
    if (name.trim().isEmpty) throw const FormatException('اسم الاشتراك مطلوب');
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    await _save(_copy(subscriptions: [..._snapshot.subscriptions, Subscription(id: _id(), name: name.trim(), amount: amount, nextPayment: nextPayment, categoryId: 'subscriptions', accountId: accountId, recurrence: recurrence)]));
  }
  Future<void> addBudget({required String categoryId, required double amount, DateTime? month}) async { if (amount <= 0) throw const FormatException('أدخل ميزانية أكبر من صفر'); await _save(_copy(budgets: [..._snapshot.budgets, Budget(id: _id(), categoryId: categoryId, amount: amount, month: month ?? DateTime.now())])); }
  Future<void> addGoal({required String name, required double target, required DateTime deadline}) async { if (name.trim().isEmpty || target <= 0) throw const FormatException('أدخل اسم الهدف والمبلغ'); await _save(_copy(goals: [..._snapshot.goals, Goal(id: _id(), name: name.trim(), targetAmount: target, currentAmount: 0, deadline: deadline)])); }
  Future<void> deleteTransaction(String id) async => _save(_copy(transactions: _snapshot.transactions.where((item) => item.id != id).toList()));
  Future<void> replaceSnapshot(FinanceSnapshot snapshot) async => _save(snapshot);

  FinanceSnapshot get _snapshot => state.valueOrNull ?? const FinanceSnapshot();
  FinanceSnapshot _copy({List<Account>? accounts, List<FinanceTransaction>? transactions, List<Bill>? bills, List<Subscription>? subscriptions, List<Budget>? budgets, List<Goal>? goals}) => FinanceSnapshot(accounts: accounts ?? _snapshot.accounts, transactions: transactions ?? _snapshot.transactions, categories: _snapshot.categories, bills: bills ?? _snapshot.bills, subscriptions: subscriptions ?? _snapshot.subscriptions, budgets: budgets ?? _snapshot.budgets, goals: goals ?? _snapshot.goals);
  Future<void> _save(FinanceSnapshot snapshot) async { final previous = state; state = const AsyncLoading(); try { await repository.save(snapshot); state = AsyncData(snapshot); } catch (error, stack) { state = previous; Error.throwWithStackTrace(error, stack); } }
  String _id() => '${DateTime.now().microsecondsSinceEpoch}_${_idSequence++}';
}
