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

  @override
  Future<void> savePeople(List<Person> people) async {
    final existing = await _people.get();
    final batch = _firestore.batch();
    for (final document in existing.docs) {
      final transactions = await document.reference.collection('transactions').get();
      for (final transaction in transactions.docs) {
        batch.delete(transaction.reference);
      }
      batch.delete(document.reference);
    }
    for (final person in people) {
      final reference = _people.doc(person.id);
      batch.set(reference, {'name': person.name, 'initials': person.initials, 'colorValue': person.colorValue, 'updatedAt': FieldValue.serverTimestamp()});
      for (final transaction in person.transactions) {
        batch.set(reference.collection('transactions').doc(transaction.id), transaction.toJson());
      }
    }
    await batch.commit();
  }
}