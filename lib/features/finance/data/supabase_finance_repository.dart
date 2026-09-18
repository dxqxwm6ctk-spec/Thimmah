import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_client.dart';
import '../../people/domain/people_repository.dart' show ConcurrentModificationConflict;
import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';

class SupabaseFinanceRepository implements FinanceRepository {
  SupabaseFinanceRepository(this.uid, {SupabaseClient? client})
    : _client = client ?? supabaseClient;
  final String uid;
  final SupabaseClient _client;

  @override
  Future<FinanceSnapshot> load() async {
    final tables = await Future.wait([
      _rows('accounts'),
      _rows('finance_categories'),
      _rows('finance_transactions'),
      _rows('bills'),
      _rows('subscriptions'),
      _rows('budgets'),
      _rows('goals'),
      _rows('templates'),
      _rows('recurring_transactions'),
    ]);
    return FinanceSnapshot(
      accounts: _map(tables[0], _accountJson, Account.fromJson),
      categories: _map(tables[1], _categoryJson, FinanceCategory.fromJson),
      transactions: _map(
        tables[2],
        _financeTransactionJson,
        FinanceTransaction.fromJson,
      ),
      bills: _map(tables[3], _billJson, Bill.fromJson),
      subscriptions: _map(tables[4], _subscriptionJson, Subscription.fromJson),
      budgets: _map(tables[5], _budgetJson, Budget.fromJson),
      goals: _map(tables[6], _goalJson, Goal.fromJson),
      templates: _map(tables[7], _templateJson, TransactionTemplate.fromJson),
      recurringTransactions: _map(tables[8], _recurringTransactionJson, RecurringTransaction.fromJson),
    );
  }

  Future<List<Map<String, dynamic>>> _rows(String table) async {
    final result = await _client
        .from(table)
        .select()
        .eq('user_id', uid)
        .order('created_at');
    return result.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  @override
  Future<void> saveMeta(FinanceSnapshot snapshot) async {
    await _upsertRows(
      'accounts',
      snapshot.accounts
          .map((item) => _accountPayload(item.toJson())..['id'] = item.id)
          .toList(),
    );
    await _upsertRows(
      'finance_categories',
      snapshot.categories
          .map((item) => _categoryPayload(item.toJson())..['id'] = item.id)
          .toList(),
    );
    await _upsertRows(
      'budgets',
      snapshot.budgets
          .map((item) => _budgetPayload(item.toJson())..['id'] = item.id)
          .toList(),
    );
    await _upsertRows(
      'goals',
      snapshot.goals
          .map((item) => _goalPayload(item.toJson())..['id'] = item.id)
          .toList(),
    );
    await _upsertRows(
      'templates',
      snapshot.templates
          .map((item) => _templatePayload(item.toJson())..['id'] = item.id)
          .toList(),
    );
    await _upsertRows(
      'recurring_transactions',
      snapshot.recurringTransactions
          .map((item) => _recurringTransactionPayload(item.toJson())..['id'] = item.id)
          .toList(),
    );
  }

  @override
  Future<void> upsertRecord(
    FinanceCollection collection,
    String id,
    Map<String, dynamic> data, {
    DateTime? expectedUpdatedAt,
  }) async {
    final payload = switch (collection) {
      FinanceCollection.transactions => _financeTransactionPayload(data),
      FinanceCollection.bills => _billPayload(data),
      FinanceCollection.subscriptions => _subscriptionPayload(data),
    };
    // نستعمل updatedAt اللي حسبه الـcontroller بدل ما نحسب وقتاً جديداً
    // هون، حتى تطابق الحالة المحلية المتفائلة القيمة المخزّنة فعلياً —
    // وإلا كل تعديل ثانٍ من نفس الجهاز بيتعارض كاذباً مع نفسه.
    payload
      ..['id'] = id
      ..['user_id'] = uid
      ..['updated_at'] = (data['updatedAt'] as String?) ?? DateTime.now().toUtc().toIso8601String();
    if (expectedUpdatedAt != null) {
      final updated = await _client
          .from(_table(collection))
          .update(payload)
          .eq('id', id)
          .eq('user_id', uid)
          .eq('updated_at', expectedUpdatedAt.toUtc().toIso8601String())
          .select('id');
      if (updated.isEmpty) {
        throw const ConcurrentModificationConflict('تم تعديل العملية من جهاز آخر');
      }
      return;
    }
    await _client.from(_table(collection)).upsert(payload, onConflict: 'id');
  }

  @override
  Future<void> deleteRecord(FinanceCollection collection, String id) async {
    await _client
        .from(_table(collection))
        .delete()
        .eq('id', id)
        .eq('user_id', uid);
  }

  @override
  Future<void> save(FinanceSnapshot snapshot) async {
    final mappings = <String, List<Map<String, dynamic>>>{
      'accounts': snapshot.accounts
          .map((item) => _accountPayload(item.toJson())..['id'] = item.id)
          .toList(),
      'finance_categories': snapshot.categories
          .map((item) => _categoryPayload(item.toJson())..['id'] = item.id)
          .toList(),
      'finance_transactions': snapshot.transactions
          .map(
            (item) =>
                _financeTransactionPayload(item.toJson())..['id'] = item.id,
          )
          .toList(),
      'bills': snapshot.bills
          .map((item) => _billPayload(item.toJson())..['id'] = item.id)
          .toList(),
      'subscriptions': snapshot.subscriptions
          .map((item) => _subscriptionPayload(item.toJson())..['id'] = item.id)
          .toList(),
      'budgets': snapshot.budgets
          .map((item) => _budgetPayload(item.toJson())..['id'] = item.id)
          .toList(),
      'goals': snapshot.goals
          .map((item) => _goalPayload(item.toJson())..['id'] = item.id)
          .toList(),
      'templates': snapshot.templates
          .map((item) => _templatePayload(item.toJson())..['id'] = item.id)
          .toList(),
      'recurring_transactions': snapshot.recurringTransactions
          .map((item) => _recurringTransactionPayload(item.toJson())..['id'] = item.id)
          .toList(),
    };
    for (final table in [
      'finance_transactions',
      'bills',
      'subscriptions',
      'budgets',
      'goals',
      'templates',
      'recurring_transactions',
      'finance_categories',
      'accounts',
    ]) {
      final existing = await _client
          .from(table)
          .select('id')
          .eq('user_id', uid);
      final incoming = mappings[table]!.map((row) => row['id']).toSet();
      for (final row in existing) {
        if (!incoming.contains(row['id'])) {
          await _client
              .from(table)
              .delete()
              .eq('id', row['id'])
              .eq('user_id', uid);
        }
      }
    }
    for (final entry in mappings.entries) {
      await _upsertRows(entry.key, entry.value);
    }
  }

  Future<void> _upsertRows(
    String table,
    List<Map<String, dynamic>> rows,
  ) async {
    if (rows.isEmpty) return;
    await _client
        .from(table)
        .upsert(
          rows.map((row) => {...row, 'user_id': uid}).toList(),
          onConflict: 'id',
        );
  }

  String _table(FinanceCollection collection) => switch (collection) {
    FinanceCollection.transactions => 'finance_transactions',
    FinanceCollection.bills => 'bills',
    FinanceCollection.subscriptions => 'subscriptions',
  };
}

List<T> _map<T>(
  List<Map<String, dynamic>> rows,
  Map<String, dynamic> Function(Map<String, dynamic>) convert,
  T Function(Map<String, dynamic>) parse,
) => rows.map((row) => parse(convert(row))).toList();
Map<String, dynamic> _accountJson(Map<String, dynamic> row) => {
  'id': row['id'],
  'name': row['name'],
  'type': row['type'],
  'currency': row['currency'],
  'openingBalance': row['opening_balance'],
  'active': row['active'],
};
Map<String, dynamic> _categoryJson(Map<String, dynamic> row) => {
  'id': row['id'],
  'name': row['name'],
  'iconCode': row['icon_code'],
  'type': row['type'],
  'parentId': row['parent_id'],
  'active': row['active'],
};
Map<String, dynamic> _financeTransactionJson(Map<String, dynamic> row) => {
  'id': row['id'],
  'amount': row['amount'],
  'type': row['type'],
  'categoryId': row['category_id'],
  'accountId': row['account_id'],
  'date': row['date'],
  'note': row['note'],
  'toAccountId': row['to_account_id'],
  'personId': row['person_id'],
  'createdAt': row['created_at'],
  'updatedAt': row['updated_at'],
};
Map<String, dynamic> _billJson(Map<String, dynamic> row) => {
  'id': row['id'],
  'name': row['name'],
  'amount': row['amount'],
  'dueDate': row['due_date'],
  'categoryId': row['category_id'],
  'accountId': row['account_id'],
  'recurrence': row['recurrence'],
  'paid': row['paid'],
  'reminderEnabled': row['reminder_enabled'],
  'reminderAt': row['reminder_at'],
  'note': row['note'],
  'updatedAt': row['updated_at'],
};
Map<String, dynamic> _subscriptionJson(Map<String, dynamic> row) => {
  'id': row['id'],
  'name': row['name'],
  'amount': row['amount'],
  'nextPayment': row['next_payment'],
  'categoryId': row['category_id'],
  'accountId': row['account_id'],
  'recurrence': row['recurrence'],
  'active': row['active'],
  'updatedAt': row['updated_at'],
};
Map<String, dynamic> _budgetJson(Map<String, dynamic> row) => {
  'id': row['id'],
  'categoryId': row['category_id'],
  'amount': row['amount'],
  'month': row['month'],
};
Map<String, dynamic> _goalJson(Map<String, dynamic> row) => {
  'id': row['id'],
  'name': row['name'],
  'targetAmount': row['target_amount'],
  'currentAmount': row['current_amount'],
  'deadline': row['deadline'],
  'description': row['description'],
};
Map<String, dynamic> _templateJson(Map<String, dynamic> row) => {
  'id': row['id'],
  'name': row['name'],
  'amount': row['amount'],
  'type': row['type'],
  'categoryId': row['category_id'],
  'accountId': row['account_id'],
  'note': row['note'],
};
Map<String, dynamic> _recurringTransactionJson(Map<String, dynamic> row) => {
  'id': row['id'],
  'name': row['name'],
  'amount': row['amount'],
  'type': row['type'],
  'categoryId': row['category_id'],
  'accountId': row['account_id'],
  'recurrence': row['recurrence'],
  'startDate': row['start_date'],
  'endDate': row['end_date'],
  'note': row['note'],
  'active': row['active'],
};
Map<String, dynamic> _accountPayload(Map<String, dynamic> data) => {
  'name': data['name'],
  'type': data['type'],
  'currency': data['currency'],
  'opening_balance': data['openingBalance'],
  'active': data['active'],
};
Map<String, dynamic> _categoryPayload(Map<String, dynamic> data) => {
  'name': data['name'],
  'icon_code': data['iconCode'],
  'type': data['type'],
  'parent_id': data['parentId'],
  'active': data['active'],
};
Map<String, dynamic> _financeTransactionPayload(Map<String, dynamic> data) => {
  'amount': data['amount'],
  'type': data['type'],
  'category_id': data['categoryId'],
  'account_id': data['accountId'],
  'date': data['date'],
  'note': data['note'],
  'to_account_id': data['toAccountId'],
  'person_id': data['personId'],
  'created_at': data['createdAt'],
};
Map<String, dynamic> _billPayload(Map<String, dynamic> data) => {
  'name': data['name'],
  'amount': data['amount'],
  'due_date': data['dueDate'],
  'category_id': data['categoryId'],
  'account_id': data['accountId'],
  'recurrence': data['recurrence'],
  'paid': data['paid'],
  'reminder_enabled': data['reminderEnabled'],
  'reminder_at': data['reminderAt'],
  'note': data['note'],
};
Map<String, dynamic> _subscriptionPayload(Map<String, dynamic> data) => {
  'name': data['name'],
  'amount': data['amount'],
  'next_payment': data['nextPayment'],
  'category_id': data['categoryId'],
  'account_id': data['accountId'],
  'recurrence': data['recurrence'],
  'active': data['active'],
};
Map<String, dynamic> _budgetPayload(Map<String, dynamic> data) => {
  'category_id': data['categoryId'],
  'amount': data['amount'],
  'month': data['month'],
};
Map<String, dynamic> _goalPayload(Map<String, dynamic> data) => {
  'name': data['name'],
  'target_amount': data['targetAmount'],
  'current_amount': data['currentAmount'],
  'deadline': data['deadline'],
  'description': data['description'],
};
Map<String, dynamic> _templatePayload(Map<String, dynamic> data) => {
  'name': data['name'],
  'amount': data['amount'],
  'type': data['type'],
  'category_id': data['categoryId'],
  'account_id': data['accountId'],
  'note': data['note'],
};
Map<String, dynamic> _recurringTransactionPayload(Map<String, dynamic> data) => {
  'name': data['name'],
  'amount': data['amount'],
  'type': data['type'],
  'category_id': data['categoryId'],
  'account_id': data['accountId'],
  'recurrence': data['recurrence'],
  'start_date': data['startDate'],
  'end_date': data['endDate'],
  'note': data['note'],
  'active': data['active'],
};
