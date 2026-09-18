import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_client.dart';
import '../domain/people_repository.dart';
import '../domain/person.dart';

class SupabasePeopleRepository implements PeopleRepository {
  SupabasePeopleRepository(this.uid, {SupabaseClient? client})
    : _client = client ?? supabaseClient;
  final String uid;
  final SupabaseClient _client;

  @override
  Future<List<Person>> loadPeople() async {
    final peopleRows = await _client
        .from('people')
        .select()
        .eq('user_id', uid)
        .order('created_at');
    final transactionRows = await _client
        .from('transactions')
        .select()
        .eq('user_id', uid)
        .order('date', ascending: false);
    final transactionsByPerson = <String, List<DebtTransaction>>{};
    for (final row in transactionRows) {
      final data = Map<String, dynamic>.from(row);
      transactionsByPerson
          .putIfAbsent(data['person_id'] as String, () => [])
          .add(DebtTransaction.fromJson(_transactionJson(data)));
    }
    return peopleRows.map((row) {
      final data = Map<String, dynamic>.from(row);
      return Person(
        id: data['id'] as String,
        name: data['name'] as String,
        initials: data['initials'] as String,
        colorValue: (data['color_value'] as num).toInt(),
        updatedAt: _date(data['updated_at']),
        transactions: transactionsByPerson[data['id'] as String] ?? const [],
      );
    }).toList();
  }

  @override
  Future<void> upsertPerson(Person person) async {
    await _client.from('people').upsert({
      'id': person.id,
      'user_id': uid,
      'name': person.name,
      'initials': person.initials,
      'color_value': person.colorValue,
      'updated_at': (person.updatedAt ?? DateTime.now())
          .toUtc()
          .toIso8601String(),
    }, onConflict: 'id');
  }

  @override
  Future<void> deletePerson(String personId) async {
    await _client.from('people').delete().eq('id', personId).eq('user_id', uid);
  }

  @override
  Future<void> upsertTransaction(
    String personId,
    DebtTransaction transaction, {
    DateTime? expectedUpdatedAt,
  }) async {
    final payload = {
      'id': transaction.id,
      'user_id': uid,
      'person_id': personId,
      'note': transaction.note,
      'amount': transaction.amount,
      'date': transaction.date.toUtc().toIso8601String(),
      'direction': transaction.direction.name,
      'kind': transaction.kind.name,
      'due_date': transaction.dueDate?.toUtc().toIso8601String(),
      'reminder_at': transaction.reminderAt?.toUtc().toIso8601String(),
      'reminder_enabled': transaction.reminderEnabled,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (expectedUpdatedAt != null) {
      final updated = await _client
          .from('transactions')
          .update(payload)
          .eq('id', transaction.id)
          .eq('user_id', uid)
          .eq('updated_at', expectedUpdatedAt.toUtc().toIso8601String())
          .select('id');
      if (updated.isEmpty) {
        throw const ConcurrentModificationConflict(
          'تم تعديل العملية من جهاز آخر',
        );
      }
      return;
    }
    await _client.from('transactions').upsert(payload, onConflict: 'id');
  }

  @override
  Future<void> deleteTransaction(String personId, String transactionId) async {
    await _client
        .from('transactions')
        .delete()
        .eq('id', transactionId)
        .eq('person_id', personId)
        .eq('user_id', uid);
  }

  @override
  Future<void> savePeople(List<Person> people) async {
    final existing = await _client
        .from('people')
        .select('id')
        .eq('user_id', uid);
    final incoming = people.map((person) => person.id).toSet();
    for (final row in existing) {
      final id = row['id'] as String;
      if (!incoming.contains(id)) await deletePerson(id);
    }
    for (final person in people) {
      await upsertPerson(person);
      for (final transaction in person.transactions) {
        await upsertTransaction(person.id, transaction);
      }
    }
  }
}

DateTime? _date(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());

Map<String, dynamic> _transactionJson(Map<String, dynamic> row) => {
  'id': row['id'],
  'note': row['note'],
  'amount': row['amount'],
  'date': row['date'],
  'direction': row['direction'],
  'kind': row['kind'],
  'dueDate': row['due_date'],
  'reminderAt': row['reminder_at'],
  'reminderEnabled': row['reminder_enabled'],
  'updatedAt': row['updated_at'],
};
