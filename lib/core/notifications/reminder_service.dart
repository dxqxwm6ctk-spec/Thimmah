import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

abstract interface class ReminderService {
  Future<void> initialize();
  Future<void> schedule({required String id, required String title, required String body, required DateTime at});
  Future<void> cancel(String id);
}

class LocalReminderService implements ReminderService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (kIsWeb || _initialized) return;
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      defaultPresentAlert: true,
      defaultPresentBadge: true,
      defaultPresentSound: true,
    );
    await _plugin.initialize(const InitializationSettings(android: android, iOS: darwin, macOS: darwin));
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
    await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, badge: true, sound: true);
    _initialized = true;
  }

  @override
  Future<void> schedule({required String id, required String title, required String body, required DateTime at}) async {
    if (kIsWeb || at.isBefore(DateTime.now())) return;
    await initialize();
    await cancel(id);
    await _plugin.zonedSchedule(id.hashCode, title, body, tz.TZDateTime.from(at, tz.local), const NotificationDetails(android: AndroidNotificationDetails('thimmah_reminders', 'Thimmah reminders', channelDescription: 'Debt reminders', importance: Importance.high, priority: Priority.high), iOS: DarwinNotificationDetails()), androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);
  }

  Future<void> showRemoteNotification({required int id, required String title, required String body}) async {
    if (kIsWeb) return;
    await initialize();
    await _plugin.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails('thimmah_remote', 'Thimmah notifications', channelDescription: 'External Thimmah notifications', importance: Importance.high, priority: Priority.high),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  @override
  Future<void> cancel(String id) async {
    if (kIsWeb) return;
    await _plugin.cancel(id.hashCode);
  }
}

class NoopReminderService implements ReminderService {
  @override
  Future<void> initialize() async {}
  @override
  Future<void> schedule({required String id, required String title, required String body, required DateTime at}) async {}
  @override
  Future<void> cancel(String id) async {}
}