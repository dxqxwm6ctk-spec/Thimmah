import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'reminder_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Notification payloads are displayed by the operating system in background.
}

class PushNotificationService {
  PushNotificationService(this.reminders);

  final LocalReminderService reminders;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;

  Future<void> initialize() async {
    if (kIsWeb) return;
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await _messaging.requestPermission(alert: true, badge: true, sound: true, provisional: false);
    await _messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
    _foregroundSubscription = FirebaseMessaging.onMessage.listen((message) async {
      final notification = message.notification;
      if (notification == null) return;
      await reminders.showRemoteNotification(
        id: message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
        title: notification.title ?? 'ذمّتي',
        body: notification.body ?? '',
      );
    });
  }

  Future<String?> getToken() async {
    if (kIsWeb) return null;
    try {
      return await _messaging.getToken();
    } on FirebaseException {
      return null;
    }
  }

  Future<void> dispose() async => _foregroundSubscription?.cancel();
}