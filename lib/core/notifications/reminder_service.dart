import 'dart:async';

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

  /// بيصدر مسار التنقّل (`route`) كل مرة يضغط المستخدم إشعاراً محلياً
  /// عُرض والتطبيق شغّال بالمقدّمة (`showRemoteNotification` أدناه) —
  /// `flutter_local_notifications` بترجّع الـ`payload` اللي مررناه
  /// وقت العرض عبر `onDidReceiveNotificationResponse`، لا أكتر.
  ///
  /// **ليش هون لا بـ`PushNotificationService` مباشرة**: النقر على
  /// إشعار محلي معروض فعلاً (لا إشعار FCM نظامي خام) هو حدث
  /// `flutter_local_notifications` حصراً — الحزمتان منفصلتان تماماً،
  /// فما في طريقة `firebase_messaging` تعرف بنقرة صارت على إشعار
  /// عرضناه إحنا بأنفسنا بحزمة ثانية.
  final _tapController = StreamController<String>.broadcast();
  Stream<String> get onNotificationTapped => _tapController.stream;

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
    const windows = WindowsInitializationSettings(
      appName: 'Thimmah',
      appUserModelId: 'Thimmah.Thimmah',
      guid: 'D2B4E2B0-9E7A-4F56-A252-9DD7D7DDB5A2',
    );
    await _plugin.initialize(
      const InitializationSettings(
        android: android,
        iOS: darwin,
        macOS: darwin,
        windows: windows,
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) _tapController.add(payload);
      },
    );
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
    await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, badge: true, sound: true);
    _initialized = true;
  }

  /// الإشعار اللي كان فاتحاً التطبيق أصلاً (المستخدم نقر عليه والتطبيق
  /// كان مغلقاً تماماً) — `flutter_local_notifications` ما بترجّعه عبر
  /// `onDidReceiveNotificationResponse` تلقائياً بهالحالة، لازم نسألها
  /// صراحة مرة وحدة عند الإقلاع.
  Future<String?> getLaunchPayload() async {
    if (kIsWeb) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    return details?.notificationResponse?.payload;
  }

  @override
  Future<void> schedule({required String id, required String title, required String body, required DateTime at}) async {
    if (kIsWeb || at.isBefore(DateTime.now())) return;
    await initialize();
    await cancel(id);
    await _plugin.zonedSchedule(id.hashCode, title, body, tz.TZDateTime.from(at, tz.local), const NotificationDetails(android: AndroidNotificationDetails('thimmah_reminders', 'Thimmah reminders', channelDescription: 'Debt reminders', importance: Importance.high, priority: Priority.high), iOS: DarwinNotificationDetails()), androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);
  }

  /// [route] اختياري — مسار `go_router` يُفتح لو ضغط المستخدم على
  /// هالإشعار **والتطبيق كان بالمقدّمة وقتها**. الحالات التانية
  /// (بالخلفية، مغلق تماماً) بيمسكها `firebase_messaging` مباشرة
  /// (`onMessageOpenedApp`/`getInitialMessage`)، لأنه إشعار FCM نظامي
  /// حقيقي بهالحالات، لا إشعار محلي عرضناه إحنا.
  Future<void> showRemoteNotification({required int id, required String title, required String body, String? route}) async {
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
      payload: route,
    );
  }

  @override
  Future<void> cancel(String id) async {
    if (kIsWeb) return;
    await _plugin.cancel(id.hashCode);
  }

  Future<void> dispose() async => _tapController.close();
}

class NoopReminderService implements ReminderService {
  @override
  Future<void> initialize() async {}
  @override
  Future<void> schedule({required String id, required String title, required String body, required DateTime at}) async {}
  @override
  Future<void> cancel(String id) async {}
}