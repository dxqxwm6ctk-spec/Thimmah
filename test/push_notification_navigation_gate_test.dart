import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:thimmah/core/notifications/push_notification_navigation_gate.dart';
import 'package:thimmah/core/notifications/push_notification_service.dart';
import 'package:thimmah/core/notifications/reminder_service.dart';
import 'package:thimmah/core/router/app_router.dart';

/// نسخة وهمية — بتعرّض مجرى `onNotificationRoute` نتحكّم فيه يدوياً
/// بالاختبار (نحاكي وصول حدث إشعار بلا أي اتصال Firebase حقيقي).
class FakePushNotificationService implements PushNotificationService {
  final _controller = StreamController<String>.broadcast();

  @override
  Stream<String> get onNotificationRoute => _controller.stream;

  @override

  Stream<Map<String, dynamic>> get onForegroundData => const Stream.empty();

  void emitRoute(String route) => _controller.add(route);

  @override
  LocalReminderService get reminders => throw UnimplementedError();
  @override
  Future<void> initialize() => throw UnimplementedError();
  @override
  Future<String?> getToken() => throw UnimplementedError();
  @override
  Future<void> registerTokenFor(String uid) => throw UnimplementedError();
  @override
  Future<void> unregisterCurrentToken() => throw UnimplementedError();
  @override
  Future<void> dispose() async => _controller.close();
}

void main() {
  testWidgets('navigates to the route emitted by the notification service', (tester) async {
    final service = FakePushNotificationService();
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (context, state) => const Scaffold(body: Text('home'))),
      GoRoute(path: '/shared-debts/:id', builder: (context, state) => Scaffold(body: Text('debt ${state.pathParameters['id']}'))),
    ]);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        pushNotificationServiceProvider.overrideWithValue(service),
        appRouterProvider.overrideWithValue(router),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        builder: (context, child) => PushNotificationNavigationGate(child: child ?? const SizedBox.shrink()),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);

    service.emitRoute('/shared-debts/d1');
    await tester.pumpAndSettle();

    expect(find.text('debt d1'), findsOneWidget, reason: 'ضغطة الإشعار لازم تفتح تفاصيل الدَّين المحدَّد بالضبط');
  });

  testWidgets('multiple emitted routes navigate in order (no dropped taps)', (tester) async {
    final service = FakePushNotificationService();
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (context, state) => const Scaffold(body: Text('home'))),
      GoRoute(path: '/shared-debts/:id', builder: (context, state) => Scaffold(body: Text('debt ${state.pathParameters['id']}'))),
    ]);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        pushNotificationServiceProvider.overrideWithValue(service),
        appRouterProvider.overrideWithValue(router),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        builder: (context, child) => PushNotificationNavigationGate(child: child ?? const SizedBox.shrink()),
      ),
    ));
    await tester.pumpAndSettle();

    service.emitRoute('/shared-debts/d1');
    await tester.pumpAndSettle();
    expect(find.text('debt d1'), findsOneWidget);

    service.emitRoute('/shared-debts/d2');
    await tester.pumpAndSettle();
    expect(find.text('debt d2'), findsOneWidget);
  });
}
