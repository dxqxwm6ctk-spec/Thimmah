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

  // التخزين المحلي نص JSON واحد، فالتعديل الدقيق بيصير قراءة-تعديل-كتابة
  // للنص كله. هذا آمن هون لأن التطبيق عملية وحدة ما في تزامن بين أجهزة،
  // بخلاف Firestore. الفايدة إن الـcontroller بيتعامل مع نفس الواجهة
  // بالضبط سواء كان محلي أو سحابي.

  @override
  Future<void> upsertPerson(Person person) async {
    final people = await loadPeople();
    final index = people.indexWhere((item) => item.id == person.id);
    if (index < 0) {
      people.add(person);
    } else {
      // منحافظ على معاملات النسخة المخزّنة: تعديل بيانات الشخص ما لازم
      // يمسح معاملاته لو المستدعي بعت كائناً بلا معاملات.
      final existing = people[index];
      existing.name = person.name;
      existing.initials = person.initials;
      existing.colorValue = person.colorValue;
      existing.updatedAt = person.updatedAt;
      if (person.transactions.isNotEmpty) {
        existing.transactions
          ..clear()
          ..addAll(person.transactions);
      }
    }
    await savePeople(people);
  }

  @override
  Future<void> deletePerson(String personId) async {
    final people = await loadPeople();
    people.removeWhere((item) => item.id == personId);
    await savePeople(people);
  }

  @override
  Future<void> upsertTransaction(String personId, DebtTransaction transaction, {DateTime? expectedUpdatedAt}) async {
    final people = await loadPeople();
    final person = people.firstWhere(
      (item) => item.id == personId,
      orElse: () => throw const FormatException('الشخص غير موجود'),
    );
    final index = person.transactions.indexWhere((item) => item.id == transaction.id);
    if (index < 0) {
      person.transactions.insert(0, transaction);
    } else {
      person.transactions[index] = transaction;
    }
    await savePeople(people);
  }

  @override
  Future<void> deleteTransaction(String personId, String transactionId) async {
    final people = await loadPeople();
    final person = people.firstWhere(
      (item) => item.id == personId,
      orElse: () => throw const FormatException('الشخص غير موجود'),
    );
    person.transactions.removeWhere((item) => item.id == transactionId);
    await savePeople(people);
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
