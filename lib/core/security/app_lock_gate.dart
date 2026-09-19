import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/settings_controller.dart';
import '../theme/app_theme.dart';
import 'biometric_lock_service.dart';

final biometricLockServiceProvider = Provider<BiometricLockService>((ref) => NoopBiometricLockService());

/// يغلّف واجهة التطبيق كلها ويحجبها خلف شاشة قفل لو المستخدم فعّل
/// القفل البيومتري. بيعيد القفل تلقائياً لما التطبيق يرجع من الخلفية
/// (lifecycle resume) — تفعيل القفل مرة وحدة بالإعدادات ما يكفي لو
/// ظل مفتوحاً بعد كل رجوع للتطبيق.
///
/// **مو بديل عن الحماية الحقيقية**: هذا قفل شاشة محلي بحت، بلا علاقة
/// بمصادقة Firebase ولا بجلسة Supabase. لو فشل أو مش متاح، التطبيق
/// بيضل شغّالاً عادي — القفل اختياري وراحة، مش شرط دخول.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  bool _unlocked = false;
  bool _authenticating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(settingsControllerProvider).biometricLockEnabled) _authenticate();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      // نقفل فوراً عند الخروج للخلفية — ما ننتظر لحد الرجوع، حتى لقطة
      // شاشة (App Switcher) ما تعرض محتوى مالي قبل ما يعيد المستخدم فتحه.
      if (_locked && _unlocked) setState(() => _unlocked = false);
    } else if (state == AppLifecycleState.resumed) {
      if (_locked && !_unlocked && !_authenticating) _authenticate();
    }
  }

  bool get _locked => ref.watch(settingsControllerProvider).biometricLockEnabled;

  @override
  Widget build(BuildContext context) {
    if (!_locked || _unlocked) return widget.child;
    return _LockScreen(authenticating: _authenticating, onUnlock: _authenticate);
  }

  Future<void> _authenticate() async {
    if (_authenticating) return;
    setState(() => _authenticating = true);
    final service = ref.read(biometricLockServiceProvider);
    final available = await service.isAvailable();
    if (!available) {
      // ما في بصمة/وجه مسجَّل على الجهاز رغم تفعيل الخيار — نفتح بدل
      // ما نقفل المستخدم عن بياناته بلا وسيلة فتح إطلاقاً.
      if (mounted) setState(() { _unlocked = true; _authenticating = false; });
      return;
    }
    final success = await service.authenticate(reason: 'افتح ذمّتي ببصمتك أو وجهك');
    if (!mounted) return;
    setState(() { _unlocked = success; _authenticating = false; });
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.authenticating, required this.onUnlock});
  final bool authenticating;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Material(
      color: AppTheme.navy,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.lock_outline_rounded, size: 72, color: Colors.white),
              const SizedBox(height: 20),
              const Text('ذمّتي مقفولة', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('افتحها ببصمتك أو وجهك', style: TextStyle(color: Color(0xFFBFC9ED))),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: authenticating ? null : onUnlock,
                icon: authenticating ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.navy)) : const Icon(Icons.fingerprint_rounded),
                label: Text(authenticating ? 'جارٍ التحقق...' : 'فتح القفل'),
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.navy, minimumSize: const Size(200, 48)),
              ),
            ]),
          ),
        ),
      ),
    ),
  );
}
