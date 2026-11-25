import 'package:material_ui/material_ui.dart';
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
  const AppLockGate({super.key, required this.child, DateTime Function()? now}) : _now = now ?? DateTime.now;
  final Widget child;

  /// مصدر الوقت الحالي — قابل للتبديل بالاختبارات فقط (محاكاة مرور
  /// الوقت بلا انتظار حقيقي). الاستعمال الفعلي دايماً `DateTime.now`.
  final DateTime Function() _now;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  bool _unlocked = false;
  bool _authenticating = false;

  /// وقت الخروج للخلفية — يُستعمل لحساب مدة الغياب عند الرجوع، حتى
  /// نقارنها بمدة السماح المختارة (`autoLockDelay`) بدل القفل الفوري
  /// دائماً.
  DateTime? _pausedAt;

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
      if (!_locked) return;
      _pausedAt ??= widget._now();
      // "فوراً" فقط: نقفل الشاشة هون قبل عرض App Switcher، بدل الانتظار
      // لحد الرجوع. أي مدة سماح أطول تبقى الشاشة مفتوحة بالخلفية —
      // مقايضة مقصودة (المستخدم اختار مدة أطول من الفوري بنفسه).
      if (_unlocked && _autoLockDelay == AutoLockDelay.immediate) setState(() => _unlocked = false);
    } else if (state == AppLifecycleState.resumed) {
      final pausedAt = _pausedAt;
      _pausedAt = null;
      if (!_locked || !_unlocked) {
        if (_locked && !_unlocked && !_authenticating) _authenticate();
        return;
      }
      if (pausedAt == null) return;
      final awayFor = widget._now().difference(pausedAt);
      if (awayFor >= _autoLockDelay.duration && !_authenticating) {
        setState(() => _unlocked = false);
        _authenticate();
      }
    }
  }

  bool get _locked => ref.watch(settingsControllerProvider).biometricLockEnabled;
  AutoLockDelay get _autoLockDelay => ref.watch(settingsControllerProvider).autoLockDelay;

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

/// شاشة القفل — طبق الأصل من تصميم D5: شاشة ورقية هادئة بلا أي بطاقات
/// أو حواف، أيقونة بصمة بحلقة رفيعة (لا تعبئة كاملة)، ورابط نصي (لا زر)
/// لطريقة فتح بديلة.
class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.authenticating, required this.onUnlock});
  final bool authenticating;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Material(
      color: AppTheme.paper,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('ذمّة', style: AppTheme.titleStyle.copyWith(fontSize: 34, color: AppTheme.inkText)),
              const SizedBox(height: 40),
              Container(
                width: 96, height: 96,
                decoration: BoxDecoration(color: AppTheme.whiteSurface, shape: BoxShape.circle, border: Border.all(color: AppTheme.borderDefault)),
                child: const Icon(Icons.fingerprint_rounded, size: 44, color: AppTheme.inkText, weight: 300),
              ),
              const SizedBox(height: 24),
              Text('استخدم بصمتك لفتح ذمّة', textAlign: TextAlign.center, style: AppTheme.bodyStyle.copyWith(fontSize: 16, color: AppTheme.textSecondary, height: 1.7)),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: authenticating ? null : onUnlock,
                icon: authenticating ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.whiteSurface)) : const Icon(Icons.fingerprint_rounded),
                label: Text(authenticating ? 'جارٍ التحقق...' : 'فتح'),
                style: FilledButton.styleFrom(backgroundColor: AppTheme.ink, foregroundColor: AppTheme.whiteSurface, minimumSize: const Size(200, 54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusButton))),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: authenticating ? null : onUnlock,
                child: Text('استخدام رمز الجهاز', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.brassLink, decoration: TextDecoration.underline, decorationColor: AppTheme.proBorder)),
              ),
            ]),
          ),
        ),
      ),
    ),
  );
}
