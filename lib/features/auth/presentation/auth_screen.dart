import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/theme/app_theme.dart';

/// شاشة تسجيل الدخول.
///
/// المزوّدان المفعّلان بمشروع Firebase هما **جوجل وآبل فقط**؛ تسجيل
/// الدخول بالبريد وكلمة المرور مطفي عمداً. لهيك ما في حقول بريد ولا
/// «نسيت كلمة المرور» هون — لو انعرضت كانت رح تفشل عند المستخدم بخطأ
/// `OPERATION_NOT_ALLOWED` بلا ما يفهم السبب.
///
/// دوال البريد لسا موجودة بـAuthController لأنها ما بتضرّ، وبتشتغل فوراً
/// لو انفعّل المزوّد لاحقاً من الكونسول.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.register = false});

  /// متروك للتوافق مع المسار `/register` بالراوتر — الشاشة وحدة بالحالتين
  /// لأن الدخول بجوجل أو آبل بينشئ الحساب لحاله أول مرة.
  final bool register;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final busy = state.status == AuthStatus.loading;
    final showApple = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Text('ذمّتي',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text('سجّل دخولك لحفظ بياناتك على حسابك',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey)),
                const SizedBox(height: 40),

                FilledButton.icon(
                  onPressed: busy ? null : _googleLogin,
                  icon: const Icon(Icons.account_circle_outlined),
                  label: const Text('المتابعة باستخدام Google'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: AppTheme.navy,
                  ),
                ),

                if (showApple) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: busy ? null : _appleLogin,
                    icon: const Icon(Icons.apple),
                    label: const Text('المتابعة باستخدام Apple'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  ),
                ],

                if (state.error != null) ...[
                  const SizedBox(height: 18),
                  Text(state.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.coral)),
                ],

                if (busy) ...[
                  const SizedBox(height: 24),
                  const Center(child: CircularProgressIndicator()),
                ],

                const SizedBox(height: 28),
                // المتابعة بلا حساب: التطبيق بيشتغل محلياً بالكامل، فما
                // منجبر المستخدم يسجّل دخول عشان يستعمله.
                TextButton(
                  onPressed: busy ? null : () => context.go('/home'),
                  child: const Text('المتابعة بدون حساب'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _googleLogin() async {
    try {
      await ref.read(authControllerProvider.notifier).loginWithGoogle();
    } on FormatException catch (error) {
      _show(error.message);
    }
  }

  Future<void> _appleLogin() async {
    try {
      await ref.read(authControllerProvider.notifier).loginWithApple();
    } on FormatException catch (error) {
      _show(error.message);
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
