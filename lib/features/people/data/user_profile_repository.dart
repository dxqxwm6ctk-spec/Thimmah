import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({required this.uid, required this.displayName, required this.email, required this.createdAt, required this.updatedAt});
  final String uid;
  final String displayName;
  final String email;
  final DateTime createdAt;
  final DateTime updatedAt;
  Map<String, dynamic> toJson() => {'uid': uid, 'displayName': displayName, 'email': email, 'createdAt': Timestamp.fromDate(createdAt), 'updatedAt': Timestamp.fromDate(updatedAt)};
}

class FirebaseUserProfileRepository {
  FirebaseUserProfileRepository([FirebaseFirestore? firestore]) : firestore = firestore ?? FirebaseFirestore.instance;
  final FirebaseFirestore firestore;

  Future<void> upsert({required String uid, required String displayName, required String email, DateTime? createdAt}) async {
    final reference = firestore.collection('users').doc(uid);
    final existing = await reference.get();
    final now = DateTime.now();
    final previousCreatedAt = (existing.data()?['createdAt'] as Timestamp?)?.toDate();
    await reference.set(UserProfile(uid: uid, displayName: displayName, email: email, createdAt: previousCreatedAt ?? createdAt ?? now, updatedAt: now).toJson(), SetOptions(merge: true));
  }

  Future<void> ensure({required String uid, required String displayName, required String email}) async {
    final reference = firestore.collection('users').doc(uid);
    final existing = await reference.get();
    if (!existing.exists) {
      await upsert(uid: uid, displayName: displayName, email: email);
      return;
    }
    await reference.update({'updatedAt': Timestamp.now()});
  }
}