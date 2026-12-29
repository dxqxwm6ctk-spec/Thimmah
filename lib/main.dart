import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/ads/ad_config.dart';
import 'core/ads/ads_service.dart';
import 'core/auth/auth_controller.dart';
import 'core/security/app_lock_gate.dart';
import 'core/security/biometric_lock_service.dart';
import 'core/supabase/supabase_client.dart';
import 'core/settings/settings_controller.dart';
import 'core/notifications/reminder_service.dart';
import 'core/notifications/push_notification_service.dart';
import 'features/people/presentation/people_controller.dart';

Future<void> main() async {
  // خطأ غير ملتقَط برة أي try/catch (استثناء async هارب، خطأ بـisolate
  // تاني) بيوصل هون بدل ما يسقط التطبيق بصمت بلا أي أثر — هذا المستوى
  // الوحيد اللي فيه فرصة نسجّله بـCrashlytics قبل ما ينهار كل شي.
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // الهوية بتضل عند Firebase؛ Supabase للتخزين فقط.
    //
    // كل تهيئة هون بتفشل بهدوء بدل ما ترمي: انهيار عند الإقلاع بيعطي
    // المستخدم شاشة سوداء بلا تفسير، والتطبيق بيقدر يشتغل محلياً بالكامل
    // بلا أي خدمة سحابية.
    final firebaseEnabled = await _initializeFirebase();
    final supabaseEnabled = await initializeSupabase();

    if (firebaseEnabled) await _initializeCrashlytics();

    final preferences = await SharedPreferences.getInstance();
    final reminders = LocalReminderService();
    // لا ننتظر إعداد الإشعارات/الأذونات في بداية الإقلاع: هذا يمكن أن
    // يعلق التطبيق على Android/Android 13+ ويمنع splash من أن يكتمل
    // ويبدأ الواجهة فعلياً. نُهيّئ الخدمات في الخلفية ثم يواصل التطبيق
    // الرسم فوراً.
    unawaited(reminders.initialize());
    final pushNotifications = PushNotificationService(reminders);
    if (firebaseEnabled) {
      unawaited(pushNotifications.initialize());
    }

    runApp(
      ProviderScope(
        overrides: [
          firebaseEnabledProvider.overrideWith((ref) => firebaseEnabled),
          supabaseEnabledProvider.overrideWith((ref) => supabaseEnabled),
          sharedPreferencesProvider.overrideWithValue(preferences),
          reminderServiceProvider.overrideWithValue(reminders),
          pushNotificationServiceProvider.overrideWithValue(pushNotifications),
          biometricLockServiceProvider.overrideWithValue(LocalBiometricLockService()),
          if (AdConfig.enabled) adsServiceProvider.overrideWithValue(AdsService()),
        ],
        child: const ThimmahApp(),
      ),
    );
  }, (error, stack) => _reportError(error, stack, fatal: true));
}

Future<bool> _initializeFirebase() async {
  try {
    await Firebase.initializeApp();
    return true;
  } catch (error) {
    debugPrint('فشلت تهيئة Firebase: $error');
    return false;
  }
}

/// يوجّه أخطاء Flutter (بناء الواجهة) والأخطاء غير الملتقَطة برة أي
/// زون Dart (مثل Platform channels) لـCrashlytics، فوق `runZonedGuarded`
/// اللي بيمسك استثناءات async الهاربة. بلا هالتغطية الثلاثية، فئات
/// كاملة من الانهيارات بتضل بلا أي أثر بالإنتاج.
Future<void> _initializeCrashlytics() async {
  try {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(FirebaseCrashlytics.instance.recordError(error, stack, fatal: true));
      return true;
    };
  } catch (error) {
    // فشل تهيئة Crashlytics نفسه ما لازم يمنع التطبيق من الشغل —
    // غياب تقارير الأعطال أفضل بكثير من شاشة سوداء عند الإقلاع.
    debugPrint('فشلت تهيئة Crashlytics: $error');
  }
}

void _reportError(Object error, StackTrace stack, {required bool fatal}) {
  debugPrint('خطأ غير ملتقَط: $error\n$stack');
  try {
    unawaited(FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal));
  } catch (_) {
    // Crashlytics نفسه ما انهيّأ (مثلاً Firebase معطّل) — التسجيل
    // بـdebugPrint فوق كافٍ هون، ما منرمي فوق خطأ أصلاً غير ملتقَط.
  }
}
