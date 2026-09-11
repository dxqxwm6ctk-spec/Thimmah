import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';

class FirebaseFinanceRepository implements FinanceRepository {
  FirebaseFinanceRepository(this.uid, [FirebaseFirestore? firestore]) : _firestore = firestore ?? FirebaseFirestore.instance;
  final String uid;
  final FirebaseFirestore _firestore;
  DocumentReference<Map<String, dynamic>> get _document => _firestore.collection('users').doc(uid).collection('data').doc('finance');

  @override
  Future<FinanceSnapshot> load() async {
    final snapshot = await _document.get();
    return snapshot.exists ? FinanceSnapshot.fromJson(snapshot.data()!) : const FinanceSnapshot();
  }

  @override
  Future<void> save(FinanceSnapshot snapshot) => _document.set({...snapshot.toJson(), 'updatedAt': FieldValue.serverTimestamp()});
}