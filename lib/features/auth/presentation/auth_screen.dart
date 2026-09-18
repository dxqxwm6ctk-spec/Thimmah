import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/theme/app_theme.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.register = false});
  final bool register;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  late bool _register;
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    _register = widget.register;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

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
                    _register
                        ? 'أنشئ حسابك لحفظ بياناتك'
                        : 'سجّل دخولك لحفظ بياناتك',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  if (_register) ...[
                    TextField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'الاسم الأول',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    onSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      labelText: 'كلمة المرور',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!_register) ...[
                    FilledButton.icon(
                      onPressed: busy ? null : _googleLogin,
                      icon: const Icon(Icons.account_circle_outlined),
                      label: const Text('المتابعة باستخدام Google'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (showApple)
                      OutlinedButton.icon(
                        onPressed: busy ? null : _appleLogin,
                        icon: const Icon(Icons.apple),
                        label: const Text('المتابعة باستخدام Apple'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                    if (showApple) const SizedBox(height: 12),
                  ],
                  FilledButton(
                    onPressed: busy ? null : _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: AppTheme.navy,
                    ),
                    child: Text(_register ? 'إنشاء الحساب' : 'تسجيل الدخول'),
                  ),
                  if (!_register)
                    TextButton(
                      onPressed: busy ? null : _resetPassword,
                      child: const Text('نسيت كلمة المرور؟'),
                    ),
                  if (state.error != null) ...[
                    const SizedBox(height: 8),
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
                    onPressed: busy
                        ? null
                        : () => setState(() => _register = !_register),
                    child: Text(
                      _register ? 'لدي حساب بالفعل' : 'إنشاء حساب جديد',
                    ),
                  ),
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

  Future<void> _submit() async {
    try {
      final controller = ref.read(authControllerProvider.notifier);
      if (_register) {
        await controller.register(_email.text, _password.text, _name.text);
      } else {
        await controller.login(_email.text, _password.text);
      }
      if (mounted) context.go('/home');
    } on FormatException catch (error) {
      _show(error.message);
    }
  }

  Future<void> _googleLogin() async {
    try {
      await ref.read(authControllerProvider.notifier).loginWithGoogle();
      if (mounted) context.go('/home');
    } on FormatException catch (error) {
      _show(error.message);
    }
  }

  Future<void> _appleLogin() async {
    try {
      await ref.read(authControllerProvider.notifier).loginWithApple();
      if (mounted) context.go('/home');
    } on FormatException catch (error) {
      _show(error.message);
    }
  }

  Future<void> _resetPassword() async {
    try {
      await ref
          .read(authControllerProvider.notifier)
          .resetPassword(_email.text);
      _show('تم إرسال رابط إعادة ضبط كلمة المرور');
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
