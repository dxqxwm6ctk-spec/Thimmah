import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/auth/auth_controller.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/settings/settings_controller.dart';
import 'core/notifications/reminder_service.dart';
import 'core/notifications/push_notification_service.dart';
import 'features/people/presentation/people_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseEnabled = await FirebaseBootstrap.initialize();
  final preferences = await SharedPreferences.getInstance();
  final reminders = LocalReminderService();
  await reminders.initialize();
  if (firebaseEnabled) await PushNotificationService(reminders).initialize();
  runApp(ProviderScope(overrides: [firebaseEnabledProvider.overrideWith((ref) => firebaseEnabled), sharedPreferencesProvider.overrideWithValue(preferences), reminderServiceProvider.overrideWithValue(reminders)], child: const ThimmahApp()));
}