import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// حذف الحساب نهائياً مع كل بياناته.
///
/// آبل بتشترط هالخاصية لأي تطبيق بيسمح بإنشاء حساب (App Store Review
/// Guideline 5.1.1(v))، ومكانها لازم يكون داخل التطبيق لا برابط خارجي.
///
/// الترتيب هون مقصود: بنحذف بيانات Firestore **قبل** حساب المصادقة.
/// لأن قواعد الأمان (firestore.rules) بتشترط `signedIn(userId)`، فلو
/// حذفنا الحساب أول بتضيع الصلاحية وبتضل البيانات يتيمة بالسيرفر
/// بلا طريقة نوصلها.
class AccountDeletionService {
  AccountDeletionService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw const FormatException('ما في حساب مسجّل دخول');

    await _deleteUserData(user.uid);

    try {
      await user.delete();
    } on FirebaseAuthException catch (error) {
      // Firebase بيرفض حذف الحساب لو آخر تسجيل دخول صار من زمان،
      // حماية من إنه حدا يمسك جهاز مفتوح ويحذف الحساب. الحل إعادة
      // مصادقة بنفس طريقة الدخول الأصلية وبعدين إعادة المحاولة.
      if (error.code == 'requires-recent-login') {
        await _reauthenticate(user);
        await _auth.currentUser?.delete();
        return;
      }
      rethrow;
    }
  }

  /// حذف شجرة `users/{uid}` كاملة.
  ///
  /// Firestore ما بيحذف المجموعات الفرعية مع المستند الأب — لازم
  /// نمشي عليها وحدة وحدة، وإلا بتضل `people` و`transactions` موجودة
  /// بالسيرفر بعد ما يختفي المستند الأب.
  Future<void> _deleteUserData(String uid) async {
    final userDocument = _firestore.collection('users').doc(uid);

    final people = await userDocument.collection('people').get();
    for (final person in people.docs) {
      final transactions = await person.reference.collection('transactions').get();
      // نكتب على دفعات: Firestore بيحدّ الدفعة الواحدة بـ500 عملية.
      var batch = _firestore.batch();
      var operations = 0;
      for (final transaction in transactions.docs) {
        batch.delete(transaction.reference);
        if (++operations == 450) {
          await batch.commit();
          batch = _firestore.batch();
          operations = 0;
        }
      }
      batch.delete(person.reference);
      await batch.commit();
    }

    // البنية المالية: meta ومجموعات السجلات تحت finance/records.
    // Firestore ما بيحذف المجموعات الفرعية مع المستند الأب، فلازم نمشي
    // عليها وحدة وحدة وإلا بتضل بيانات المستخدم المالية بالسيرفر بعد
    // ما يحذف حسابه.
    final records = userDocument.collection('finance').doc('records');
    for (final name in const ['transactions', 'bills', 'subscriptions']) {
      while (true) {
        final page = await records.collection(name).limit(400).get();
        if (page.docs.isEmpty) break;
        final batch = _firestore.batch();
        for (final document in page.docs) {
          batch.delete(document.reference);
        }
        await batch.commit();
        if (page.docs.length < 400) break;
      }
    }
    await records.delete();
    await userDocument.collection('finance').doc('meta').delete();

    await userDocument.delete();
  }

  /// إعادة المصادقة بنفس المزوّد اللي سجّل فيه المستخدم أصلاً.
  Future<void> _reauthenticate(User user) async {
    final providers = user.providerData.map((info) => info.providerId).toList();

    if (providers.contains('google.com')) {
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const FormatException('تعذر التحقق من حساب Google');
      }
      await user.reauthenticateWithCredential(GoogleAuthProvider.credential(idToken: idToken));
      return;
    }

    if (providers.contains('apple.com')) {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email],
      );
      final idToken = credential.identityToken;
      if (idToken == null || idToken.isEmpty) {
        throw const FormatException('تعذر التحقق من حساب Apple');
      }
      await user.reauthenticateWithCredential(
        OAuthProvider('apple.com').credential(idToken: idToken),
      );
      return;
    }

    // حساب بريد وكلمة مرور: ما بنقدر نعيد المصادقة بلا ما يكتب كلمته،
    // فبنطلب منه يخرج ويدخل من جديد بدل ما نطلب كلمة المرور هون.
    throw const FormatException('لأمان حسابك، سجّل خروج ثم دخول من جديد وأعد المحاولة');
  }
}

final accountDeletionServiceProvider =
    Provider<AccountDeletionService>((ref) => AccountDeletionService());
