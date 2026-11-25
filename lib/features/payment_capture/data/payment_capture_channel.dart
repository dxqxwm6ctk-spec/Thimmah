import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// رسالة خام وصلت من الطرف الأصلي قبل التحليل.
class RawPaymentMessage {
  const RawPaymentMessage({required this.text, required this.receivedAt, this.sender});
  final String text;
  final DateTime receivedAt;
  final String? sender;
}

enum CaptureAccess {
  /// Android: إذن قراءة الإشعارات مفعّل.
  granted,

  /// Android: الإذن غير مفعّل بعد.
  notGranted,

  /// iPhone: ما في إذن نقدر نفحصه — الالتقاط عبر أتمتة الاختصارات.
  shortcuts,

  /// منصة ما بتدعم الميزة (ويب/سطح مكتب/iOS أقدم من 16).
  unsupported,
}

/// جسر للطرف الأصلي:
/// - Android: `PaymentNotificationListener` (NotificationListenerService)
///   بيلتقط إشعارات تطبيقات الرسائل اللي شكلها عملية بنكية، وبيخزّنها.
/// - iOS: App Intent «سجّل رسالة دفع» بتشغّله أتمتة الاختصارات عند وصول
///   رسالة، وبيخزّن نصها.
/// بالحالتين Dart بيسحب الرسائل المخزّنة (`drain`) عند فتح التطبيق.
class PaymentCaptureChannel {
  static const _channel = MethodChannel('thimmah/payment_capture');

  bool get _isMobile => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<CaptureAccess> access() async {
    if (!_isMobile) return CaptureAccess.unsupported;
    try {
      final value = await _channel.invokeMethod<String>('access');
      return CaptureAccess.values.asNameMap()[value] ?? CaptureAccess.unsupported;
    } on MissingPluginException {
      return CaptureAccess.unsupported;
    } on PlatformException {
      return CaptureAccess.unsupported;
    }
  }

  /// Android فقط: يفتح شاشة النظام «الوصول إلى الإشعارات».
  Future<void> openAccessSettings() async {
    if (!_isMobile) return;
    try {
      await _channel.invokeMethod<void>('openAccessSettings');
    } on MissingPluginException {
      // ignore
    }
  }

  /// يرجّع الرسائل المخزّنة ويمسحها من التخزين الأصلي.
  Future<List<RawPaymentMessage>> drain() async {
    if (!_isMobile) return const [];
    try {
      final items = await _channel.invokeListMethod<Object?>('drain') ?? const [];
      return [
        for (final item in items)
          if (item is Map && item['text'] is String)
            RawPaymentMessage(
              text: item['text'] as String,
              sender: item['sender'] as String?,
              receivedAt: item['receivedAt'] is num ? DateTime.fromMillisecondsSinceEpoch((item['receivedAt'] as num).toInt()) : DateTime.now(),
            ),
      ];
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }
}
