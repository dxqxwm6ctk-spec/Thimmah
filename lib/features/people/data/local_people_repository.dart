import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/people_repository.dart';
import '../domain/person.dart';

class LocalPeopleRepository implements PeopleRepository {
  LocalPeopleRepository(this.preferences);

  static const _storageKey = 'thimmah.people.v1';
  final SharedPreferences preferences;

  @override
  Future<List<Person>> loadPeople() async {
    final raw = preferences.getString(_storageKey);
    if (raw == null) return _samplePeople();
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((item) => Person.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    } catch (_) {
      return _samplePeople();
    }
  }

  @override
  Future<void> savePeople(List<Person> people) async {
    await preferences.setString(_storageKey, jsonEncode(people.map((person) => person.toJson()).toList()));
  }

  List<Person> _samplePeople() => [
        Person(id: '1', name: 'حسين قديم', initials: 'ح', colorValue: 0xFFE3ECFF, transactions: [
          DebtTransaction(id: 't1', note: 'دين جديد', amount: 150, date: DateTime(2026, 9, 9), direction: DebtDirection.owedToMe),
        ]),
        Person(id: '2', name: 'Dr. Hussein Farag', initials: 'H', colorValue: 0xFFE4F5EF, transactions: [
          DebtTransaction(id: 't2', note: 'فاتورة مطعم', amount: 190, date: DateTime(2026, 9, 9), direction: DebtDirection.owedToMe),
        ]),
        Person(id: '3', name: 'أمي ❤️', initials: 'أ', colorValue: 0xFFFFE8E8, transactions: [
          DebtTransaction(id: 't3', note: 'مشتريات البيت', amount: 174, date: DateTime(2026, 9, 9), direction: DebtDirection.owedByMe),
        ]),
      ];
}
