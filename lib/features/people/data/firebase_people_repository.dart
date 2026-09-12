import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/people_repository.dart';
import '../domain/person.dart';

class FirebasePeopleRepository implements PeopleRepository {
  FirebasePeopleRepository(this.uid, [FirebaseFirestore? firestore]) : _firestore = firestore ?? FirebaseFirestore.instance;
  final String uid;
  final FirebaseFirestore _firestore;
  CollectionReference<Map<String, dynamic>> get _people => _firestore.collection('users').doc(uid).collection('people');

  @override
  Future<List<Person>> loadPeople() async {
    final snapshot = await _people.get();
    final result = <Person>[];
    for (final document in snapshot.docs) {
      final transactions = await document.reference.collection('transactions').get();
      result.add(Person.fromJson({...document.data(), 'id': document.id, 'transactions': transactions.docs.map((item) => {...item.data(), 'id': item.id}).toList()}));
    }
    return result;
  }

  // ═══════════════════════════════════════════════════════════════════
  // العمليات الدقيقة — كل وحدة بتكتب مستنداً واحداً.
  //
  // قبل هالتغيير كانت `savePeople` تحذف كل الأشخاص والمعاملات وتعيد
  // كتابتهم عند أي تعديل. النتيجتان:
  //   ١. كلفة: إضافة دفعة واحدة عند مستخدم فيه ٥٠ شخصاً و١٠٠٠ معاملة
  //      = ٥١ قراءة + ١٠٥٠ حذف + ١٠٥٠ كتابة. والأسوأ إن حد الدفعة
  //      ٥٠٠ عملية، فهذا المستخدم كان **ما يقدر يحفظ إطلاقاً**.
  //   ٢. فقدان بيانات: القراءة كانت برّا الدفعة الذرّية، فجهازان
  //      يعدّلان شخصين **مختلفين** ينتج عنهما ضياع أحد التعديلين بصمت.
  // ═══════════════════════════════════════════════════════════════════

  @override
  Future<void> upsertPerson(Person person) async {
    // `merge: true` مقصودة: بيانات الشخص بتتحدّث بلا ما تمسح أي حقل
    // تاني موجود بالمستند (مثل عدّادات بتنضاف مستقبلاً).
    await _people.doc(person.id).set({
      'name': person.name,
      'initials': person.initials,
      'colorValue': person.colorValue,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> deletePerson(String personId) async {
    final reference = _people.doc(personId);
    // المعاملات مجموعة فرعية، وFirestore ما بيحذفها مع المستند الأب —
    // لازم نمشي عليها. منحذف على دفعات لأن حد الدفعة ٥٠٠ عملية، فحذف
    // شخص فيه آلاف المعاملات ما بيفشل.
    while (true) {
      final page = await reference.collection('transactions').limit(400).get();
      if (page.docs.isEmpty) break;
      final batch = _firestore.batch();
      for (final document in page.docs) {
        batch.delete(document.reference);
      }
      await batch.commit();
      if (page.docs.length < 400) break;
    }
    await reference.delete();
  }

  @override
  Future<void> upsertTransaction(String personId, DebtTransaction transaction, {DateTime? expectedUpdatedAt}) async {
    final reference = _people.doc(personId).collection('transactions').doc(transaction.id);
    final payload = {...transaction.toJson(), 'updatedAt': FieldValue.serverTimestamp()}..remove('id');

    if (expectedUpdatedAt == null) {
      // إنشاء، أو تعديل سجل قديم بلا طابع زمني: ما في شرط نتحقق منه.
      await reference.set(payload, SetOptions(merge: true));
      return;
    }

    // التزامن التفاؤلي: نقرأ ونكتب داخل معاملة Firestore، فلو تغيّر
    // المستند بين القراءة والكتابة بتفشل المعاملة وتنعاد تلقائياً،
    // وبتتحقق الشرط من جديد. هيك ما بنكتب فوق تعديل جهاز آخر بصمت.
    await _firestore.runTransaction((firestoreTransaction) async {
      final snapshot = await firestoreTransaction.get(reference);
      if (!snapshot.exists) {
        throw const ConcurrentModificationConflict('هذه العملية محذوفة من جهاز آخر');
      }
      final storedRaw = snapshot.data()?['updatedAt'];
      final stored = storedRaw is Timestamp ? storedRaw.toDate() : (storedRaw is DateTime ? storedRaw : null);
      // مقارنة تامة بلا أي هامش تسامح.
      // كان في هامش ميلي ثانية، وهذا خطأ: كتابتان بنفس الميلي ثانية
      // بتعدّيان الشرط وبتكتب وحدة فوق التانية بصمت — وهذا بالضبط
      // العطل اللي هالشرط موجود ليمنعه. بالبيانات المالية المقارنة
      // إما مطابقة تماماً أو تعارض.
      if (stored != null && stored != expectedUpdatedAt) {
        throw const ConcurrentModificationConflict('تعدّلت هذه العملية من جهاز آخر، حدّث الصفحة وحاول مرة ثانية');
      }
      firestoreTransaction.set(reference, payload, SetOptions(merge: true));
    });
  }

  @override
  Future<void> deleteTransaction(String personId, String transactionId) async {
    await _people.doc(personId).collection('transactions').doc(transactionId).delete();
  }

  // ═══════════════════════════════════════════════════════════════════
  // الكتابة الكاملة — للاستيراد والترحيل فقط.
  // ═══════════════════════════════════════════════════════════════════

  @override
  Future<void> savePeople(List<Person> people) async {
    // ما منحذف كل شي ونعيد الكتابة زي قبل: منكتب الموجود، ومنحذف
    // اللي انشال فعلاً بس. وبدفعات محدودة حتى ما نضرب سقف الـ٥٠٠.
    final existing = await _people.get();
    final incomingIds = people.map((person) => person.id).toSet();

    for (final document in existing.docs) {
      if (!incomingIds.contains(document.id)) {
        await deletePerson(document.id);
      }
    }

    for (final person in people) {
      await upsertPerson(person);
      final reference = _people.doc(person.id).collection('transactions');
      final storedTransactions = await reference.get();
      final keepIds = person.transactions.map((item) => item.id).toSet();

      var batch = _firestore.batch();
      var operations = 0;
      Future<void> flush() async {
        if (operations == 0) return;
        await batch.commit();
        batch = _firestore.batch();
        operations = 0;
      }

      for (final document in storedTransactions.docs) {
        if (!keepIds.contains(document.id)) {
          batch.delete(document.reference);
          if (++operations >= 400) await flush();
        }
      }
      for (final transaction in person.transactions) {
        batch.set(reference.doc(transaction.id), {...transaction.toJson(), 'updatedAt': FieldValue.serverTimestamp()}..remove('id'), SetOptions(merge: true));
        if (++operations >= 400) await flush();
      }
      await flush();
    }
  }
}
