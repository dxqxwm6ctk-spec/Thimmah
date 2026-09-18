import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/auth/auth_controller.dart';
import 'core/supabase/supabase_client.dart';
import 'core/settings/settings_controller.dart';
import 'core/notifications/reminder_service.dart';
import 'core/notifications/push_notification_service.dart';
import 'features/people/presentation/people_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // الهوية بتضل عند Firebase؛ Supabase للتخزين فقط.
  //
  // كل تهيئة هون بتفشل بهدوء بدل ما ترمي: انهيار عند الإقلاع بيعطي
  // المستخدم شاشة سوداء بلا تفسير، والتطبيق بيقدر يشتغل محلياً بالكامل
  // بلا أي خدمة سحابية.
  final firebaseEnabled = await _initializeFirebase();
  final supabaseEnabled = await initializeSupabase();

  final preferences = await SharedPreferences.getInstance();
  final reminders = LocalReminderService();
  await reminders.initialize();
  if (firebaseEnabled) await PushNotificationService(reminders).initialize();

  runApp(
    ProviderScope(
      overrides: [
        firebaseEnabledProvider.overrideWith((ref) => firebaseEnabled),
        supabaseEnabledProvider.overrideWith((ref) => supabaseEnabled),
        sharedPreferencesProvider.overrideWithValue(preferences),
        reminderServiceProvider.overrideWithValue(reminders),
      ],
      child: const ThimmahApp(),
    ),
  );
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
