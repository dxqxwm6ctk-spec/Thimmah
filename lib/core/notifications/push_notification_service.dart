import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fcm_token_repository.dart';
import 'reminder_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Notification payloads are displayed by the operating system in background.
}

/// **لازم يُستبدل بـ`main.dart`** بنفس النسخة اللي استُدعي عليها
/// `initialize()` — نفس نمط `reminderServiceProvider` بالضبط
/// (`Provider<ReminderService>` بـ`people_controller.dart`). القيمة
/// الافتراضية هون كائن غير مهيّأ (`initialize()` ما انستدعت)، صالح
/// بس كحارس وقت التطوير/الاختبار لو نسي حدا الاستبدال.
final pushNotificationServiceProvider = Provider<PushNotificationService>(
  (ref) => PushNotificationService(LocalReminderService()),
);

class PushNotificationService {
  PushNotificationService(this.reminders, [FcmTokenRepository? tokens]) : _tokens = tokens ?? FcmTokenRepository();

  final LocalReminderService reminders;
  final FcmTokenRepository _tokens;

  /// كسول عمداً — `FirebaseMessaging.instance` يرمي لو Firebase ما
  /// انهيّأ بعد (نفس عطل واجهناه مرتين هالجلسة: `SharedDebtCanceller`،
  /// `SupabaseEntitlementSource`). القراءة بالكونستركتر مباشرة كانت
  /// تكسر أي اختبار يبني [PushNotificationService] بلا Firebase حقيقي.
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedAppSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<String>? _localTapSubscription;
  String? _lastKnownUid;

  /// مسار تنقّل واحد موحَّد لكل طرق وصول إشعار FCM — بغض النظر هل
  /// وصل والتطبيق بالمقدّمة (إشعار محلي عرضناه إحنا وضُغط عليه)، أو
  /// بالخلفية (`onMessageOpenedApp`)، أو التطبيق كان مغلقاً تماماً
  /// (`getInitialMessage`). كل حدث `RemoteMessage` بمسار (`data['route']`)
  /// يوصل هون، والمستهلك الوحيد (`PushNotificationNavigationGate`)
  /// يترجمه لتنقّل فعلي — الخدمة نفسها ما تعرف عن `GoRouter` إطلاقاً،
  /// نفس فصل المسؤوليات المتّبع بـ`PushNotificationTokenGate`.
  final _routeController = StreamController<String>.broadcast();
  Stream<String> get onNotificationRoute => _routeController.stream;

  /// حمولة `data` لكل إشعار يصل والتطبيق بالمقدّمة — للميزات اللي بدها
  /// تحدّث بياناتها فوراً بلا انتظار نقرة (مثلاً العقد المشترك يعيد
  /// التحميل لما الطرف الآخر يُبلغ بدفعة وهالمستخدم فاتح الشاشة).
  final _foregroundDataController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onForegroundData => _foregroundDataController.stream;

  Future<void> initialize() async {
    if (kIsWeb) return;
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await _messaging.requestPermission(alert: true, badge: true, sound: true, provisional: false);
    await _messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
    // الإشعار وصل والتطبيق بالمقدّمة — ما بيظهره النظام تلقائياً
    // (foreground)، لازم نعرضه إحنا بأنفسنا عبر flutter_local_notifications،
    // ونمرّر مسار التنقّل كـpayload حتى نقدر نفتحه لو ضُغط عليه.
    _foregroundSubscription = FirebaseMessaging.onMessage.listen((message) async {
      if (message.data.isNotEmpty) _foregroundDataController.add(message.data);
      final notification = message.notification;
      if (notification == null) return;
      await reminders.showRemoteNotification(
        id: message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
        title: notification.title ?? 'ذمّتي',
        body: notification.body ?? '',
        route: message.data['route'] as String?,
      );
    });
    // الإشعار محلي (foreground) وضُغط عليه — flutter_local_notifications
    // بترجّع الـpayload، منحوّله لنفس مجرى المسارات الموحَّد.
    _localTapSubscription = reminders.onNotificationTapped.listen(_routeController.add);
    // الإشعار وصل والتطبيق بالخلفية (لا مغلق تماماً) وضُغط عليه —
    // النظام هو اللي عرضه (لا نحن)، فـfirebase_messaging وحدها بتعرف
    // بالنقرة.
    _openedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final route = message.data['route'] as String?;
      if (route != null) _routeController.add(route);
    });
    // التطبيق كان مغلقاً تماماً وفتحه المستخدم بالنقر على الإشعار —
    // firebase_messaging ما بترجّعه عبر أي مستمع تلقائياً، لازم
    // نسألها صراحة مرة وحدة عند الإقلاع (نفس نمط
    // getLaunchPayload بالإشعارات المحلية).
    final initialMessage = await _messaging.getInitialMessage();
    final initialRoute = initialMessage?.data['route'] as String?;
    if (initialRoute != null) _routeController.add(initialRoute);
    final localLaunchPayload = await reminders.getLaunchPayload();
    if (localLaunchPayload != null && localLaunchPayload.isNotEmpty) {
      _routeController.add(localLaunchPayload);
    }
    // التوكن ممكن يتجدّد لوحده بأي وقت (إعادة تثبيت، تنظيف تخزين
    // النظام...) — بلا هالمستمع كان التسجيل بالقاعدة يضل يحمل توكناً
    // قديماً باطلاً، وأي push بعده يفشل يوصل بصمت.
    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen((token) {
      final uid = _lastKnownUid;
      if (uid != null) _tokens.register(uid: uid, token: token);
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

  /// يسجّل توكن هالجهاز بحساب [uid] — يُستدعى بعد كل تسجيل دخول
  /// ناجح. يحتفظ بالـuid محلياً حتى يقدر `onTokenRefresh` يعيد
  /// التسجيل تلقائياً لو تجدّد التوكن بعدها بلا تسجيل دخول جديد.
  Future<void> registerTokenFor(String uid) async {
    _lastKnownUid = uid;
    final token = await getToken();
    if (token != null) await _tokens.register(uid: uid, token: token);
  }

  /// يحذف توكن هالجهاز من القاعدة — يُستدعى عند تسجيل الخروج.
  Future<void> unregisterCurrentToken() async {
    _lastKnownUid = null;
    final token = await getToken();
    if (token != null) await _tokens.unregister(token);
  }

  Future<void> dispose() async {
    await _foregroundSubscription?.cancel();
    await _openedAppSubscription?.cancel();
    await _tokenRefreshSubscription?.cancel();
    await _localTapSubscription?.cancel();
    await _routeController.close();
    await _foregroundDataController.close();
  }
}