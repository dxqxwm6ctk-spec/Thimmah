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
    // مستخدم جديد بيبلّش فاضي. الشاشات فيها حالة فاضية جاهزة
    // (emptyDebts / noPeopleFound) بتوجّهه يضيف أول شخص.
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((item) => Person.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    } catch (error, stackTrace) {
      // فشل التحليل **ما بيرجّع قائمة فاضية**.
      //
      // القائمة الفاضية بتبدو «ما في بيانات»، وأول تعديل بعدها
      // بيستدعي `savePeople` فبيكتب فوق النص الأصلي — يعني بيانات
      // المستخدم بتنمسح نهائياً بسبب عطل قراءة مؤقت. الرمي بيوقف
      // كل شي وبيخلّي الـcontroller يعرض خطأ، والنص المخزّن بيضل
      // مكانه لحد ما ننقذه.
      Error.throwWithStackTrace(
        const FormatException('تعذّر قراءة البيانات المحفوظة على هذا الجهاز'),
        stackTrace,
      );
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
}
