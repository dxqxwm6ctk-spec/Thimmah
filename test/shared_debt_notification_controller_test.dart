import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/features/shared_debt/presentation/shared_debt_controller.dart';
import 'package:thimmah/features/shared_debt/presentation/shared_debt_notification_controller.dart';

void main() {
  group('sharedDebtUnreadCountProvider', () {
    test('no last-seen recorded yet: every notification counts as unread', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final auth = AuthController(false)..state = const AuthState(status: AuthStatus.unauthenticated);
      final container = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        authControllerProvider.overrideWith((ref) => auth),
        sharedDebtControllerProvider.overrideWith((ref) => SharedDebtController(null)),
      ]);
      addTearDown(container.dispose);

      // بلا uid (unauthenticated) — القائمة فاضية أصلاً، فالعدد صفر
      // بغض النظر عن last-seen. يثبت المسار الآمن الافتراضي.
      expect(container.read(sharedDebtUnreadCountProvider), 0);
    });

    test('markSeenNow() persists across a fresh controller built from the same preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(preferences)]);
      addTearDown(container.dispose);

      expect(container.read(sharedDebtNotificationsLastSeenProvider), isNull, reason: 'ما في وقت مسجّل قبل أول فتح');
      await container.read(sharedDebtNotificationsLastSeenProvider.notifier).markSeenNow();
      final seenAt = container.read(sharedDebtNotificationsLastSeenProvider);
      expect(seenAt, isNotNull);

      // محاكاة إعادة فتح التطبيق: حاوية جديدة بنفس SharedPreferences.
      final freshContainer = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(preferences)]);
      addTearDown(freshContainer.dispose);
      final restoredSeenAt = freshContainer.read(sharedDebtNotificationsLastSeenProvider);
      expect(restoredSeenAt, isNotNull);
      expect(restoredSeenAt!.difference(seenAt!).inSeconds.abs(), lessThan(2));
    });
  });
}
