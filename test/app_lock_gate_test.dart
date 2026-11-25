import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/core/security/app_lock_gate.dart';
import 'package:thimmah/core/security/biometric_lock_service.dart';
import 'package:thimmah/core/settings/settings_controller.dart';

class _FakeBiometricLockService implements BiometricLockService {
  _FakeBiometricLockService({this.available = true, this.authenticateResult = true});
  bool available;
  bool authenticateResult;
  int authenticateCalls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate({required String reason}) async {
    authenticateCalls++;
    return authenticateResult;
  }
}

void main() {
  group('AppLockGate', () {
    testWidgets('does not show a lock screen when biometric lock is disabled', (tester) async {
      SharedPreferences.setMockInitialValues({'thimmah.biometricLock': false});
      final preferences = await SharedPreferences.getInstance();
      final fakeService = _FakeBiometricLockService();

      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          biometricLockServiceProvider.overrideWithValue(fakeService),
        ],
        child: const MaterialApp(home: AppLockGate(child: Text('المحتوى'))),
      ));
      await tester.pumpAndSettle();

      expect(find.text('المحتوى'), findsOneWidget);
      expect(find.text('استخدم بصمتك لفتح ذمّة'), findsNothing);
      expect(fakeService.authenticateCalls, 0,
          reason: 'ما لازم نطلب مصادقة أصلاً لو القفل مطفّى');
    });

    testWidgets('shows the lock screen then unlocks after successful authentication', (tester) async {
      SharedPreferences.setMockInitialValues({'thimmah.biometricLock': true});
      final preferences = await SharedPreferences.getInstance();
      final fakeService = _FakeBiometricLockService(available: true, authenticateResult: true);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          biometricLockServiceProvider.overrideWithValue(fakeService),
        ],
        child: const MaterialApp(home: AppLockGate(child: Text('المحتوى'))),
      ));

      // المصادقة التلقائية بتنطلق بعد أول فريم عبر postFrameCallback
      // وتكتمل خلال pumpAndSettle — القفل يظهر وينفتح بلا تدخّل يدوي.
      await tester.pumpAndSettle();
      expect(find.text('المحتوى'), findsOneWidget);
      expect(find.text('استخدم بصمتك لفتح ذمّة'), findsNothing);
      expect(fakeService.authenticateCalls, 1);
    });

    testWidgets('stays locked and lets the user retry after a failed authentication', (tester) async {
      SharedPreferences.setMockInitialValues({'thimmah.biometricLock': true});
      final preferences = await SharedPreferences.getInstance();
      final fakeService = _FakeBiometricLockService(available: true, authenticateResult: false);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          biometricLockServiceProvider.overrideWithValue(fakeService),
        ],
        child: const MaterialApp(home: AppLockGate(child: Text('المحتوى'))),
      ));
      await tester.pumpAndSettle();

      expect(find.text('استخدم بصمتك لفتح ذمّة'), findsOneWidget);
      expect(find.text('المحتوى'), findsNothing);
      expect(fakeService.authenticateCalls, 1);

      // المستخدم يعيد المحاولة، هذه المرة بنجاح.
      fakeService.authenticateResult = true;
      await tester.tap(find.text('فتح'));
      await tester.pumpAndSettle();

      expect(find.text('المحتوى'), findsOneWidget);
      expect(fakeService.authenticateCalls, 2);
    });

    testWidgets('unlocks automatically when the platform reports no biometrics enrolled', (tester) async {
      // القرار المتعمّد: لو المستخدم فعّل القفل لكن ما سجّل بصمة على
      // الجهاز، ما نحبسه بره — نفتح بدل ما نمنعه عن بياناته بلا مخرج.
      SharedPreferences.setMockInitialValues({'thimmah.biometricLock': true});
      final preferences = await SharedPreferences.getInstance();
      final fakeService = _FakeBiometricLockService(available: false);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          biometricLockServiceProvider.overrideWithValue(fakeService),
        ],
        child: const MaterialApp(home: AppLockGate(child: Text('المحتوى'))),
      ));
      await tester.pumpAndSettle();

      expect(find.text('المحتوى'), findsOneWidget);
      expect(fakeService.authenticateCalls, 0,
          reason: 'ما لازم نطلب مصادقة أصلاً لو الجهاز ما فيه قياس حيوي متاح');
    });

    testWidgets('re-locks when the app is backgrounded and unlocked state resets', (tester) async {
      SharedPreferences.setMockInitialValues({'thimmah.biometricLock': true});
      final preferences = await SharedPreferences.getInstance();
      final fakeService = _FakeBiometricLockService(available: true, authenticateResult: true);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          biometricLockServiceProvider.overrideWithValue(fakeService),
        ],
        child: const MaterialApp(home: AppLockGate(child: Text('المحتوى'))),
      ));
      await tester.pumpAndSettle();
      expect(find.text('المحتوى'), findsOneWidget);

      // التطبيق يروح للخلفية — `_unlocked` بيرجع `false` فوراً (setState
      // متزامن)، لكن الفريمات نفسها معطّلة وقت الإيقاف (سلوك حقيقي مطابق
      // لنظام التشغيل)، فما في فريم جديد يترسم لحد ما يرجع التطبيق.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();

      // ويرجع — لازم يطلب مصادقة من جديد بدل ما يضل مفتوحاً، وشاشة
      // القفل تظهر خلال إعادة المصادقة بدل المحتوى المالي مباشرة.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('المحتوى'), findsOneWidget);
      expect(fakeService.authenticateCalls, 2, reason: 'مرة عند أول فتح، ومرة عند الرجوع من الخلفية');
    });
  });

  group('AppLockGate with autoLockDelay', () {
    testWidgets('does not re-lock on resume within the grace period', (tester) async {
      SharedPreferences.setMockInitialValues({'thimmah.biometricLock': true, 'thimmah.autoLockDelay': 'fiveMinutes'});
      final preferences = await SharedPreferences.getInstance();
      final fakeService = _FakeBiometricLockService(available: true, authenticateResult: true);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          biometricLockServiceProvider.overrideWithValue(fakeService),
        ],
        child: const MaterialApp(home: AppLockGate(child: Text('المحتوى'))),
      ));
      await tester.pumpAndSettle();
      expect(find.text('المحتوى'), findsOneWidget);
      expect(fakeService.authenticateCalls, 1, reason: 'مصادقة أول فتح');

      // يروح للخلفية ويرجع فوراً (أقل من 5 دقائق) — ما لازم يُطلب قفل
      // جديد، والمحتوى يضل ظاهراً بلا شاشة قفل تتوسّط.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('المحتوى'), findsOneWidget);
      expect(fakeService.authenticateCalls, 1, reason: 'ما لازم مصادقة إضافية داخل مدة السماح');
    });

    testWidgets('re-locks on resume after the grace period has elapsed', (tester) async {
      SharedPreferences.setMockInitialValues({'thimmah.biometricLock': true, 'thimmah.autoLockDelay': 'oneMinute'});
      final preferences = await SharedPreferences.getInstance();
      final fakeService = _FakeBiometricLockService(available: true, authenticateResult: true);
      // ساعة مزيَّفة تتقدّم يدوياً — بديل عن انتظار حقيقي أو
      // `tester.binding.delayed` (اللي ما بيقدّم `DateTime.now()` الفعلي).
      var now = DateTime(2026, 1, 1, 12, 0);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          biometricLockServiceProvider.overrideWithValue(fakeService),
        ],
        child: MaterialApp(home: AppLockGate(now: () => now, child: const Text('المحتوى'))),
      ));
      await tester.pumpAndSettle();
      expect(fakeService.authenticateCalls, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      // مدة أطول من مدة السماح (دقيقة) قبل الرجوع.
      now = now.add(const Duration(minutes: 2));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      // المصادقة تنجح فوراً هنا (نفس الخدمة المزيَّفة)، فشاشة القفل
      // تظهر وتنفتح خلال نفس `pumpAndSettle` — العدد هو الدليل الحقيقي
      // إنه طُلبت مصادقة جديدة، لا مجرّد استمرار الجلسة المفتوحة.
      expect(find.text('المحتوى'), findsOneWidget);
      expect(fakeService.authenticateCalls, 2, reason: 'مدة الغياب تجاوزت مدة السماح، فلازم قفل جديد');
    });
  });

  group('NoopBiometricLockService', () {
    test('is unavailable and always authenticates (safe default before override)', () async {
      final service = NoopBiometricLockService();
      expect(await service.isAvailable(), isFalse);
      expect(await service.authenticate(reason: 'test'), isTrue);
    });
  });
}
