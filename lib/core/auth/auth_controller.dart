import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../features/people/data/user_profile_repository.dart';

enum AuthStatus { disabled, loading, unauthenticated, authenticated }

class AuthState {
  const AuthState({required this.status, this.user, this.error});
  const AuthState.disabled() : this(status: AuthStatus.disabled);
  const AuthState.loading() : this(status: AuthStatus.loading);
  final AuthStatus status;
  final User? user;
  final String? error;
}

final firebaseEnabledProvider = StateProvider<bool>((ref) => false);

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final enabled = ref.watch(firebaseEnabledProvider);
  return AuthController(enabled);
});

class AuthController extends StateNotifier<AuthState> {
  AuthController(this.enabled) : super(enabled ? const AuthState.loading() : const AuthState.disabled()) {
    if (enabled) _listen();
  }

  final bool enabled;
  late final StreamSubscription<User?> _subscription;
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static final Future<void> _googleInitialization = _initializeGoogleSignIn();

  static Future<void> _initializeGoogleSignIn() {
    const webClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
    return _googleSignIn.initialize(serverClientId: webClientId.isEmpty ? null : webClientId);
  }

  void _listen() {
    _subscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      state = user == null ? const AuthState(status: AuthStatus.unauthenticated) : AuthState(status: AuthStatus.authenticated, user: user);
      if (user != null) FirebaseUserProfileRepository().ensure(uid: user.uid, displayName: user.displayName ?? '', email: user.email ?? '').ignore();
    });
  }

  Future<void> login(String email, String password) async => _run(() => FirebaseAuth.instance.signInWithEmailAndPassword(email: email.trim(), password: password));

  Future<void> register(String email, String password, String displayName) async {
    await _run(() async {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email.trim(), password: password);
      await credential.user?.updateDisplayName(displayName.trim());
      if (credential.user != null) await FirebaseUserProfileRepository().upsert(uid: credential.user!.uid, displayName: displayName.trim(), email: email.trim());
    });
  }

  Future<void> resetPassword(String email) async => _run(() => FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim()));

  Future<void> loginWithGoogle() async {
    await _run(() async {
      await _googleInitialization;
      final account = await _googleSignIn.authenticate();
      final authentication = account.authentication;
      final idToken = authentication.idToken;
      if (idToken == null || idToken.isEmpty) throw const FormatException('تعذر التحقق من حساب Google');
      await FirebaseAuth.instance.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
    });
  }

  Future<void> loginWithApple() async {
    await _run(() async {
      final rawNonce = _randomNonce();
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: _sha256Nonce(rawNonce),
      );
      final idToken = credential.identityToken;
      if (idToken == null || idToken.isEmpty) throw const FormatException('تعذر التحقق من حساب Apple');
      final oauthCredential = OAuthProvider('apple.com').credential(idToken: idToken, rawNonce: rawNonce);
      await FirebaseAuth.instance.signInWithCredential(oauthCredential);
    });
  }

  Future<void> logout() => FirebaseAuth.instance.signOut();

  Future<void> _run(Future<void> Function() action) async {
    state = AuthState(status: AuthStatus.loading, user: state.user);
    try {
      await action();
      if (FirebaseAuth.instance.currentUser == null) state = const AuthState(status: AuthStatus.unauthenticated);
    } on FirebaseAuthException catch (error, stackTrace) {
      state = AuthState(status: AuthStatus.unauthenticated, error: authErrorMessage(error.code));
      Error.throwWithStackTrace(FormatException(authErrorMessage(error.code)), stackTrace);
    } on FormatException {
      rethrow;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }
      state = const AuthState(status: AuthStatus.unauthenticated, error: 'تعذر تسجيل الدخول عبر Google');
      throw const FormatException('تعذر تسجيل الدخول عبر Google');
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }
      state = const AuthState(status: AuthStatus.unauthenticated, error: 'تعذر تسجيل الدخول عبر Apple');
      throw const FormatException('تعذر تسجيل الدخول عبر Apple');
    }
  }

  @override
  void dispose() {
    if (enabled) _subscription.cancel();
    super.dispose();
  }
}

String _randomNonce([int length = 32]) {
  const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
  final random = Random.secure();
  return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
}

String _sha256Nonce(String input) => sha256.convert(utf8.encode(input)).toString();

String authErrorMessage(String code) => switch (code) {
      'invalid-email' => 'البريد الإلكتروني غير صالح',
      'user-not-found' || 'wrong-password' || 'invalid-credential' => 'البريد الإلكتروني أو كلمة المرور غير صحيحة',
      'email-already-in-use' => 'هذا البريد مستخدم مسبقاً',
      'weak-password' => 'كلمة المرور ضعيفة، استخدم 6 أحرف على الأقل',
      'too-many-requests' => 'محاولات كثيرة، حاول لاحقاً',
      'network-request-failed' => 'تعذر الاتصال بالإنترنت',
      'account-exists-with-different-credential' => 'يوجد حساب مرتبط بهذا البريد بطريقة تسجيل دخول أخرى',
      'operation-not-allowed' => 'طريقة تسجيل الدخول هذه غير مفعلة حالياً',
      _ => 'تعذر إتمام العملية، حاول مرة أخرى',
    };