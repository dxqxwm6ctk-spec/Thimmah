import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';

/// تخزين البيانات المالية في Firestore.
///
/// البنية:
///   users/{uid}/finance/meta              الحسابات والتصنيفات والميزانيات والأهداف
///   users/{uid}/finance/records/transactions/{id}
///   users/{uid}/finance/records/bills/{id}
///   users/{uid}/finance/records/subscriptions/{id}
///
/// ليش انقسمت: كانت كلها بمستند واحد `users/{uid}/data/finance`. المعاملة
/// المالية ١٦٩ بايت، وسقف مستند Firestore ١ ميغابايت — يعني المستند كان
/// **بينكسر نهائياً عند ~٦٢٠٠ معاملة** وبيوقف الحفظ. وقبل ما ينكسر، كل
/// «قهوة بدينارين» كانت تعيد كتابة المستند كله (مئات الكيلوبايتات)
/// وتتحاسب كتابة كاملة.
///
/// المستند القديم **ما بينحذف**. بيضل موجوداً كشبكة أمان، والقراءة
/// بتعتمد عليه لو البنية الجديدة لسا فاضية.
class FirebaseFinanceRepository implements FinanceRepository {
  FirebaseFinanceRepository(this.uid, [FirebaseFirestore? firestore]) : _firestore = firestore ?? FirebaseFirestore.instance;
  final String uid;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> get _user => _firestore.collection('users').doc(uid);

  /// المستند القديم — يُقرأ ولا يُكتب، ولا يُحذف.
  DocumentReference<Map<String, dynamic>> get _legacyDocument => _user.collection('data').doc('finance');

  DocumentReference<Map<String, dynamic>> get _meta => _user.collection('finance').doc('meta');
  DocumentReference<Map<String, dynamic>> get _records => _user.collection('finance').doc('records');

  CollectionReference<Map<String, dynamic>> _collection(FinanceCollection collection) => _records.collection(collection.name);

  @override
  Future<FinanceSnapshot> load() async {
    final meta = await _meta.get();

    // ما في بنية جديدة بعد: منقرأ من المستند القديم. هيك المستخدم
    // الحالي ما بيفقد ولا سجل قبل ما تصير الترقية.
    if (!meta.exists) {
      final legacy = await _legacyDocument.get();
      return legacy.exists ? FinanceSnapshot.fromJson(legacy.data()!) : const FinanceSnapshot();
    }

    final data = meta.data() ?? const <String, dynamic>{};
    final results = await Future.wait([
      _collection(FinanceCollection.transactions).get(),
      _collection(FinanceCollection.bills).get(),
      _collection(FinanceCollection.subscriptions).get(),
    ]);

    List<Map<String, dynamic>> rows(QuerySnapshot<Map<String, dynamic>> snapshot) =>
        snapshot.docs.map((document) => {...document.data(), 'id': document.id}).toList();

    return FinanceSnapshot.fromJson({
      ...data,
      'transactions': rows(results[0]),
      'bills': rows(results[1]),
      'subscriptions': rows(results[2]),
    });
  }

  @override
  Future<void> saveMeta(FinanceSnapshot snapshot) async {
    // الحسابات والتصنيفات والميزانيات والأهداف: عددها محدود بطبيعته
    // وبتنقرأ كلها مع بعض، فمستند واحد صغير أرخص من مجموعة.
    await _meta.set({
      'accounts': snapshot.accounts.map((item) => item.toJson()).toList(),
      'categories': snapshot.categories.map((item) => item.toJson()).toList(),
      'budgets': snapshot.budgets.map((item) => item.toJson()).toList(),
      'goals': snapshot.goals.map((item) => item.toJson()).toList(),
      'schemaVersion': 2,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> upsertRecord(FinanceCollection collection, String id, Map<String, dynamic> data) async {
    await _collection(collection).doc(id).set(
      {...data, 'updatedAt': FieldValue.serverTimestamp()}..remove('id'),
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> deleteRecord(FinanceCollection collection, String id) async {
    await _collection(collection).doc(id).delete();
  }

  @override
  Future<void> save(FinanceSnapshot snapshot) async {
    // الكتابة الكاملة — للاستيراد والترحيل فقط.
    await saveMeta(snapshot);
    await _writeAll(FinanceCollection.transactions, {for (final item in snapshot.transactions) item.id: item.toJson()});
    await _writeAll(FinanceCollection.bills, {for (final item in snapshot.bills) item.id: item.toJson()});
    await _writeAll(FinanceCollection.subscriptions, {for (final item in snapshot.subscriptions) item.id: item.toJson()});
  }

  /// كتابة مجموعة كاملة مع حذف ما انشال فعلاً — بدفعات تحت سقف الـ٥٠٠.
  Future<void> _writeAll(FinanceCollection collection, Map<String, Map<String, dynamic>> items) async {
    final reference = _collection(collection);
    final existing = await reference.get();

    var batch = _firestore.batch();
    var operations = 0;
    Future<void> flush() async {
      if (operations == 0) return;
      await batch.commit();
      batch = _firestore.batch();
      operations = 0;
    }

    for (final document in existing.docs) {
      if (!items.containsKey(document.id)) {
        batch.delete(document.reference);
        if (++operations >= 400) await flush();
      }
    }
    for (final entry in items.entries) {
      batch.set(reference.doc(entry.key), {...entry.value, 'updatedAt': FieldValue.serverTimestamp()}..remove('id'), SetOptions(merge: true));
      if (++operations >= 400) await flush();
    }
    await flush();
  }
}
