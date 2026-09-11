import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.register = false});
  final bool register;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final busy = state.status == AuthStatus.loading;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('ذمّتي', textAlign: TextAlign.center, style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(widget.register ? 'إنشاء حساب جديد' : 'تسجيل الدخول', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 32),
              if (widget.register) ...[
                TextField(controller: name, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'الاسم')),
                const SizedBox(height: 14),
              ],
              TextField(controller: email, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')),
              const SizedBox(height: 14),
              TextField(controller: password, obscureText: true, onSubmitted: (_) => _submit(), decoration: const InputDecoration(labelText: 'كلمة المرور')),
              if (state.error != null) ...[const SizedBox(height: 14), Text(state.error!, textAlign: TextAlign.center, style: TextStyle(color: Colors.red))],
              const SizedBox(height: 24),
              FilledButton(onPressed: busy ? null : _submit, child: Text(widget.register ? 'إنشاء حساب' : 'تسجيل الدخول')),
              if (!widget.register) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(onPressed: busy ? null : _googleLogin, icon: const Icon(Icons.account_circle_outlined), label: const Text('المتابعة باستخدام Google')),
                if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(onPressed: busy ? null : _appleLogin, icon: const Icon(Icons.apple), label: const Text('المتابعة باستخدام Apple')),
                ],
              ],
              if (!widget.register) TextButton(onPressed: busy ? null : _resetPassword, child: const Text('نسيت كلمة المرور؟')),
              TextButton(onPressed: busy ? null : () => context.go(widget.register ? '/auth' : '/register'), child: Text(widget.register ? 'لديك حساب؟ تسجيل الدخول' : 'إنشاء حساب جديد')),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (email.text.trim().isEmpty || password.text.isEmpty || (widget.register && name.text.trim().isEmpty)) {
      _show('أكمل البيانات المطلوبة');
      return;
    }
    try {
      final controller = ref.read(authControllerProvider.notifier);
      if (widget.register) {
        await controller.register(email.text, password.text, name.text);
      } else {
        await controller.login(email.text, password.text);
      }
    } on FormatException catch (error) {
      _show(error.message);
    }
  }

  Future<void> _resetPassword() async {
    if (email.text.trim().isEmpty) {
      _show('اكتب بريدك الإلكتروني أولاً');
      return;
    }
    try {
      await ref.read(authControllerProvider.notifier).resetPassword(email.text);
      _show('تم إرسال رابط إعادة تعيين كلمة المرور');
    } on FormatException catch (error) {
      _show(error.message);
    }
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

  void _show(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }
}