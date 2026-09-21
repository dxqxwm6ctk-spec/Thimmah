import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import 'push_notification_service.dart';

/// يسجّل/يلغي توكن FCM تبع هالجهاز مع كل تغيّر بحالة تسجيل الدخول —
/// المستهلك الوحيد لـ`PushNotificationService.registerTokenFor`/
/// `unregisterCurrentToken`.
///
/// **نفس بنية [LocalDataMigrationGate] عمداً** (widget يراقب
/// `authControllerProvider` ويتصرّف عند تغيّر الـuid) — `AuthController`
/// نفسه ما بيوصله `Ref` (بيتبنى بـ`bool` واحد بس)، فتسجيل التوكن ما
/// بيقدر يصير من جوا `auth_controller.dart` نفسها بلا إعادة هيكلة
/// أوسع لبنائه بالكامل. مراقبة الحالة من برّا أبسط وأقل خطورة.
class PushNotificationTokenGate extends ConsumerStatefulWidget {
  const PushNotificationTokenGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PushNotificationTokenGate> createState() => _PushNotificationTokenGateState();
}

class _PushNotificationTokenGateState extends ConsumerState<PushNotificationTokenGate> {
  String? _registeredForUid;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final service = ref.watch(pushNotificationServiceProvider);

    final action = nextTokenAction(
      isAuthenticated: auth.status == AuthStatus.authenticated,
      uid: auth.status == AuthStatus.authenticated ? auth.user?.uid : null,
      previouslyRegisteredForUid: _registeredForUid,
    );
    switch (action) {
      case TokenAction.register:
        final uid = auth.user!.uid;
        _registeredForUid = uid;
        service.registerTokenFor(uid);
      case TokenAction.unregister:
        _registeredForUid = null;
        service.unregisterCurrentToken();
      case TokenAction.none:
        break;
    }

    return widget.child;
  }
}

/// راجع [nextTokenAction].
enum TokenAction { register, unregister, none }

/// القرار الصافي وراء [PushNotificationTokenGate] — مفصول عن الودجت
/// نفسها حتى نقدر نختبره مباشرة (سلوك متى نسجّل/نلغي التوكن) بلا حاجة
/// لبناء `User` حقيقي من Firebase أو تركيب widget tree كامل.
@visibleForTesting
TokenAction nextTokenAction({
  required bool isAuthenticated,
  required String? uid,
  required String? previouslyRegisteredForUid,
}) {
  if (isAuthenticated && uid != null) {
    return uid != previouslyRegisteredForUid ? TokenAction.register : TokenAction.none;
  }
  return previouslyRegisteredForUid != null ? TokenAction.unregister : TokenAction.none;
}
