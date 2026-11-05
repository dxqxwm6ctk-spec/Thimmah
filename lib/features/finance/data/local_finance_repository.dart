import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';

class LocalFinanceRepository implements FinanceRepository {
  LocalFinanceRepository(this.preferences);
  static const key = 'thimmah.finance.v1';
  final SharedPreferences preferences;
  @override
  Future<FinanceSnapshot> load() async {
    final raw = preferences.getString(key);
    if (raw == null) return const FinanceSnapshot();
    try { return FinanceSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>); } catch (_) { return const FinanceSnapshot(); }
  }
  @override
  Future<void> save(FinanceSnapshot snapshot) async => preferences.setString(key, jsonEncode(snapshot.toJson()));

  // محلياً كل شي نص JSON واحد، فالعمليات الدقيقة بتنعكس على نفس النص.
  // الفايدة إن الـcontroller بيستعمل نفس الواجهة محلياً وسحابياً، والفرق
  // الحقيقي بيبان مع Supabase حيث كل سجل صف مستقل.

  @override
  Future<void> saveMeta(FinanceSnapshot snapshot) async => save(snapshot);

  @override
  Future<void> upsertRecord(FinanceCollection collection, String id, Map<String, dynamic> data, {DateTime? expectedUpdatedAt}) async {
    // لا تعارض ممكن محلياً — جهاز واحد فقط. الحقل موجود بالعقد حتى
    // يبقى نفسه محلياً وسحابياً؛ التحقق الفعلي بـSupabaseFinanceRepository فقط.
    final current = await load();
    await save(_replace(current, collection, id, data));
  }

  @override
  Future<void> deleteRecord(FinanceCollection collection, String id) async {
    final current = await load();
    await save(_replace(current, collection, id, null));
  }

  FinanceSnapshot _replace(FinanceSnapshot snapshot, FinanceCollection collection, String id, Map<String, dynamic>? data) {
    switch (collection) {
      case FinanceCollection.transactions:
        final items = snapshot.transactions.where((item) => item.id != id).toList();
        if (data != null) items.insert(0, FinanceTransaction.fromJson(data));
        return FinanceSnapshot(accounts: snapshot.accounts, transactions: items, categories: snapshot.categories, bills: snapshot.bills, subscriptions: snapshot.subscriptions, budgets: snapshot.budgets, goals: snapshot.goals, templates: snapshot.templates, recurringTransactions: snapshot.recurringTransactions);
      case FinanceCollection.bills:
        final items = snapshot.bills.where((item) => item.id != id).toList();
        if (data != null) items.add(Bill.fromJson(data));
        return FinanceSnapshot(accounts: snapshot.accounts, transactions: snapshot.transactions, categories: snapshot.categories, bills: items, subscriptions: snapshot.subscriptions, budgets: snapshot.budgets, goals: snapshot.goals, templates: snapshot.templates, recurringTransactions: snapshot.recurringTransactions);
      case FinanceCollection.subscriptions:
        final items = snapshot.subscriptions.where((item) => item.id != id).toList();
        if (data != null) items.add(Subscription.fromJson(data));
        return FinanceSnapshot(accounts: snapshot.accounts, transactions: snapshot.transactions, categories: snapshot.categories, bills: snapshot.bills, subscriptions: items, budgets: snapshot.budgets, goals: snapshot.goals, templates: snapshot.templates, recurringTransactions: snapshot.recurringTransactions);
    }
  }
}
