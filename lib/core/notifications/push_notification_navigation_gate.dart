import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../router/app_router.dart';
import 'push_notification_service.dart';

/// يفتح المسار المناسب فور ما المستخدم يضغط أي إشعار push — بغض
/// النظر هل التطبيق كان بالمقدّمة، بالخلفية، أو مغلقاً تماماً (الحالات
/// الثلاث موحَّدة أصلاً بمجرى واحد بـ`PushNotificationService.onNotificationRoute`،
/// راجعه للتفصيل).
///
/// **نفس بنية [PushNotificationTokenGate] عمداً** — widget مستقل
/// يستمع لمجرى الخدمة ويتصرّف، لا منطق تنقّل جوا الخدمة نفسها (اللي
/// ما تعرف عن `GoRouter` إطلاقاً بتصميمها).
class PushNotificationNavigationGate extends ConsumerStatefulWidget {
  const PushNotificationNavigationGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PushNotificationNavigationGate> createState() => _PushNotificationNavigationGateState();
}

class _PushNotificationNavigationGateState extends ConsumerState<PushNotificationNavigationGate> {
  StreamSubscription<String>? _subscription;

  @override
  void initState() {
    super.initState();
    // بعد أول فريم — الراوتر (`appRouterProvider`) لازم يكون جاهزاً
    // بالكامل قبل أي `push`، وربط الاستماع بمنتصف `build` خطر (ممكن
    // ينضم أكتر من مرة مع كل إعادة بناء بلا تنظيف صحيح).
    WidgetsBinding.instance.addPostFrameCallback((_) => _subscribe());
  }

  void _subscribe() {
    if (!mounted) return;
    final service = ref.read(pushNotificationServiceProvider);
    _subscription = service.onNotificationRoute.listen((route) {
      if (!mounted) return;
      ref.read(appRouterProvider).push(route);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
