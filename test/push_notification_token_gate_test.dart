import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/notifications/push_notification_service.dart';
import 'package:thimmah/core/notifications/push_notification_token_gate.dart';
import 'package:thimmah/core/notifications/reminder_service.dart';

/// نسخة وهمية — بتسجّل كل نداء register/unregister بلا لمس Firebase
/// Messaging حقيقي.
class RecordingPushNotificationService implements PushNotificationService {
  final List<String> registeredUids = [];
  int unregisterCallCount = 0;

  @override
  Future<void> registerTokenFor(String uid) async => registeredUids.add(uid);

  @override
  Future<void> unregisterCurrentToken() async => unregisterCallCount++;

  @override
  LocalReminderService get reminders => throw UnimplementedError();
  @override
  Stream<String> get onNotificationRoute => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get onForegroundData => const Stream.empty();
  @override
  Future<void> initialize() => throw UnimplementedError();
  @override
  Future<String?> getToken() => throw UnimplementedError();
  @override
  Future<void> dispose() => throw UnimplementedError();
}

void main() {
  // القرار الصافي (نسجّل/نلغي/لا شي) مفصول لدالة `nextTokenAction`
  // مستقلة عن الودجت تحديداً حتى نقدر نغطّي كل حالاته بدقة بلا
  // الحاجة لبناء `User` حقيقي من Firebase (`AuthState.user` نوعه
  // الحقيقي، وما في طريقة سهلة نبنيه وهمياً بلا مكتبة تقليد — نفس
  // القيد الموثّق بملفات اختبار entitlement الأخرى بهالمشروع).
  group('nextTokenAction', () {
    test('authenticated with a new uid: register', () {
      expect(
        nextTokenAction(isAuthenticated: true, uid: 'u1', previouslyRegisteredForUid: null),
        TokenAction.register,
      );
    });

    test('authenticated with the same uid already registered: no action (idempotent)', () {
      expect(
        nextTokenAction(isAuthenticated: true, uid: 'u1', previouslyRegisteredForUid: 'u1'),
        TokenAction.none,
      );
    });

    test('authenticated with a different uid than previously registered: register again (account switch)', () {
      expect(
        nextTokenAction(isAuthenticated: true, uid: 'u2', previouslyRegisteredForUid: 'u1'),
        TokenAction.register,
      );
    });

    test('not authenticated, nothing was ever registered: no action', () {
      expect(
        nextTokenAction(isAuthenticated: false, uid: null, previouslyRegisteredForUid: null),
        TokenAction.none,
      );
    });

    test('not authenticated after a prior registration (sign-out): unregister', () {
      expect(
        nextTokenAction(isAuthenticated: false, uid: null, previouslyRegisteredForUid: 'u1'),
        TokenAction.unregister,
      );
    });

    test('authenticated flag true but uid somehow null (defensive): treated as not registered, no crash', () {
      expect(
        nextTokenAction(isAuthenticated: true, uid: null, previouslyRegisteredForUid: null),
        TokenAction.none,
      );
    });
  });

  testWidgets('unauthenticated from the start never calls register on the widget', (tester) async {
    final auth = AuthController(false)..state = const AuthState(status: AuthStatus.unauthenticated);
    final service = RecordingPushNotificationService();

    await tester.pumpWidget(ProviderScope(
      overrides: [
        authControllerProvider.overrideWith((ref) => auth),
        pushNotificationServiceProvider.overrideWithValue(service),
      ],
      child: const MaterialApp(home: PushNotificationTokenGate(child: SizedBox.shrink())),
    ));
    await tester.pump();

    expect(service.registeredUids, isEmpty);
    expect(service.unregisterCallCount, 0);
  });
}
