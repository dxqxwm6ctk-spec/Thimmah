import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../features/people/data/user_profile_repository.dart';
import '../settings/settings_controller.dart';

enum AuthStatus { disabled, loading, unauthenticated, authenticated }

/// وضع الضيف — المستخدم اختار «الدخول بدون حساب». بيتحفظ محلياً حتى
/// ما يسأله كل مرة يفتح التطبيق. الراوتر بيتعامل معاه متل `disabled`:
/// بيسمح بالتنقّل لـ`/home` بلا مصادقة.
const _guestModeKey = 'guest_mode';

final guestModeProvider = StateProvider<bool>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  try {
    return preferences.getBool(_guestModeKey) ?? false;
  } catch (_) {
    return false;
  }
});

class AuthState {
  const AuthState({required this.status, this.user, this.error});
  const AuthState.disabled() : this(status: AuthStatus.disabled);
  const AuthState.loading() : this(status: AuthStatus.loading);
  final AuthStatus status;
  final User? user;
  final String? error;
}

/// هل انهيّأ Firebase؟ بينحدد بـ`main` وقت الإقلاع.
///
/// المصادقة بتضل عند Firebase حتى بعد نقل التخزين لـSupabase.
final firebaseEnabledProvider = StateProvider<bool>((ref) => false);

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.watch(firebaseEnabledProvider)),
);

class AuthController extends StateNotifier<AuthState> {
  AuthController([bool enabled = true])
    : super(enabled ? const AuthState.loading() : const AuthState.disabled()) {
    if (enabled) {
      _listen();
    }
  }

  late final StreamSubscription<User?> _subscription;
  bool _listening = false;
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static final Future<void> _googleInitialization = _initializeGoogleSignIn();

  /// `serverClientId` مطلوب لدخول جوجل على أندرويد (Credential Manager
  /// بحتاجه يرجع `idToken`). بلاه، بعد اختيار الحساب الـFuture بيعلق
  /// بصمت وما بيرجع أبداً.
  ///
  /// القيمة الافتراضية هي Web Client ID من `google-services.json`
  /// (`client_type: 3`) — مو سرّية، عادي تكون بالكود. `--dart-define`
  /// بيتجاوزها لو ممرَّر (مثلاً ببيئة CI مختلفة).
  static Future<void> _initializeGoogleSignIn() {
    const envClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
    const fallbackClientId =
        '587406050957-gtcsvhth74906dg0t82s4rikrisnek5j.apps.googleusercontent.com';
    const clientId = envClientId == '' ? fallbackClientId : envClientId;
    return _googleSignIn.initialize(
      serverClientId: clientId,
    );
  }

  void _listen() {
    try {
      _subscription = FirebaseAuth.instance.authStateChanges().listen((user) {
        state = user == null
            ? const AuthState(status: AuthStatus.unauthenticated)
            : AuthState(status: AuthStatus.authenticated, user: user);
        // سجل مرافق بـSupabase. `ignore()` مقصودة: المستخدم دخل فعلاً
        // عند Firebase، وفشل كتابة سجل مرافق ما بيستاهل نمنعه.
        if (user != null) {
          SupabaseUserProfileRepository()
              .ensure(
                uid: user.uid,
                displayName: user.displayName ?? '',
                email: user.email ?? '',
              )
              .ignore();
        }
      });
      _listening = true;
    } on FirebaseException {
      state = const AuthState.disabled();
    }
  }

  Future<void> loginWithGoogle() async {
    await _run(() async {
      await _googleInitialization;
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const FormatException('تعذر التحقق من حساب Google');
      }
      await FirebaseAuth.instance.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
    });
  }

  Future<void> loginWithApple() async {
    await _run(() async {
      final rawNonce = _randomNonce();
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: _sha256Nonce(rawNonce),
      );
      final idToken = credential.identityToken;
      if (idToken == null || idToken.isEmpty) {
        throw const FormatException('تعذر التحقق من حساب Apple');
      }
      await FirebaseAuth.instance.signInWithCredential(
        OAuthProvider(
          'apple.com',
        ).credential(idToken: idToken, rawNonce: rawNonce),
      );
    });
  }

  Future<void> logout() => FirebaseAuth.instance.signOut();

  /// تحديث اسم العرض من شاشة الملف الشخصي.
  ///
  /// بيحدّث Firebase (مصدر الحقيقة لباقي التطبيق — `user.displayName`
  /// المستعمل بالأفاتار وغيره) ثم يعكسها بسجل Supabase المرافق حتى
  /// ما يضلّوا غير متزامنين. رقم الهاتف وصورة الحساب مش عند Firebase
  /// (Google/Apple ما بترجّعهم بشكل قابل للتحديث)، فبيضلّوا بمستودع
  /// Supabase فقط — شوف [SupabaseUserProfileRepository.updateDetails].
  Future<void> updateProfile({required String displayName, required String phone}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await user.updateDisplayName(displayName);
    await user.reload();
    final refreshed = FirebaseAuth.instance.currentUser;
    await SupabaseUserProfileRepository().updateDetails(
      uid: user.uid,
      displayName: displayName,
      phone: phone,
    );
    state = AuthState(status: AuthStatus.authenticated, user: refreshed ?? user);
  }

  Future<void> _run(Future<void> Function() action) async {
    state = AuthState(status: AuthStatus.loading, user: state.user);
    try {
      await action();
      final user = FirebaseAuth.instance.currentUser;
      state = user == null
          ? const AuthState(status: AuthStatus.unauthenticated)
          : AuthState(status: AuthStatus.authenticated, user: user);
    } on FirebaseAuthException catch (error, stackTrace) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: authErrorMessage(error.code),
      );
      Error.throwWithStackTrace(
        FormatException(authErrorMessage(error.code)),
        stackTrace,
      );
    } on FormatException {
      rethrow;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }
      throw const FormatException('تعذر تسجيل الدخول عبر Google');
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }
      throw const FormatException('تعذر تسجيل الدخول عبر Apple');
    }
  }

  @override
  void dispose() {
    if (_listening) {
      _subscription.cancel();
    }
    super.dispose();
  }
}

String _randomNonce([int length = 32]) {
  const charset =
      '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
  final random = Random.secure();
  return List.generate(
    length,
    (_) => charset[random.nextInt(charset.length)],
  ).join();
}

String _sha256Nonce(String input) =>
    sha256.convert(utf8.encode(input)).toString();

/// رسائل أخطاء Firebase Auth — محصورة بأكواد ممكن توصل فعلياً من
/// Google/Apple Sign-In (بلا بريد إلكتروني/كلمة مرور بالتطبيق).
String authErrorMessage(String code) => switch (code) {
  'account-exists-with-different-credential' =>
    'هذا الحساب مرتبط بطريقة دخول تانية على نفس البريد الإلكتروني',
  'user-disabled' => 'هذا الحساب معطّل',
  'too-many-requests' => 'محاولات كثيرة، حاول لاحقاً',
  'network-request-failed' => 'تعذر الاتصال بالإنترنت',
  'operation-not-allowed' => 'طريقة تسجيل الدخول هذه غير مفعلة حالياً',
  _ => 'تعذر إتمام العملية، حاول مرة أخرى',
};
