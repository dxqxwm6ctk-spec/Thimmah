import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/theme/app_theme.dart';

/// شاشة تسجيل الدخول — Google وApple حصراً، بلا بريد إلكتروني/كلمة مرور.
///
/// **قرار مقصود**: التطبيق ما بيحتاج نظام حسابات خاص فيه — الهوية
/// بالكامل عند مزوّدين خارجيين موثوقين (Google/Apple)، فأبسط وأأمن
/// من إدارة كلمات مرور. Apple يظهر بس على iOS (شرط آبل نفسها لأي
/// تطبيق فيه Google Sign-In).
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'ذمّتي',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'سجّل دخولك لحفظ بياناتك',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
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
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                  ],
                  if (state.error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      state.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.coral),
                    ),
                  ],
                  if (busy) ...[
                    const SizedBox(height: 18),
                    const Center(child: CircularProgressIndicator()),
                  ],
                  const SizedBox(height: 18),
                  TextButton(
                    onPressed: busy ? null : () => context.go('/home'),
                    child: const Text('المتابعة بدون حساب'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ما منستدعي context.go('/home') هون يدوياً بعد النجاح — الراوتر
  // (app_router.dart) عنده redirect بيراقب authControllerProvider
  // ويرجّع null طول ما الحالة loading، وينقل لـ/home تلقائياً بس
  // توصل لـauthenticated فعلياً. نداء يدوي هون كان بيتسابق مع هالـredirect
  // (خصوصاً بتسجيل Google/Apple اللي authStateChanges بتنطلق فيه فوراً)
  // وممكن يدخل المستخدم عالتطبيق قبل ما تخلص إعادة بناء شجرة المزوّدات
  // بشكل كامل — نفس عطل "بيدخل دغري قبل ما تكمل العملية".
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
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
