import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/entitlement/entitlement_controller.dart';
import 'package:thimmah/core/entitlement/sync_policy.dart';
import 'package:thimmah/core/settings/settings_controller.dart';

/// يبني حاوية Riverpod مع `AuthController` قابل للتحكّم يدوياً — نفس
/// نمط `auth_navigation_test.dart`. `isProProvider` مثبّت `false` لأن
/// هالملف يفحص **اختيار المستودع** فقط، لا شروط المزامنة اللحظية.
ProviderContainer _containerFor(AuthController auth, SharedPreferences preferences) {
  return ProviderContainer(overrides: [
    authControllerProvider.overrideWith((ref) => auth),
    sharedPreferencesProvider.overrideWithValue(preferences),
    isProProvider.overrideWithValue(false),
  ]);
}

void main() {
  group('syncPolicyProvider', () {
    test('unauthenticated user is always local, regardless of localStorageOnly', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final auth = AuthController(false)..state = const AuthState(status: AuthStatus.unauthenticated);
      final container = _containerFor(auth, preferences);
      addTearDown(container.dispose);

      expect(container.read(syncPolicyProvider).mode, StorageMode.local);
    });

    test('authenticated user with the default setting stays cloud — existing behavior unchanged', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final auth = AuthController(false)..state = const AuthState(status: AuthStatus.authenticated);
      final container = _containerFor(auth, preferences);
      addTearDown(container.dispose);

      expect(container.read(syncPolicyProvider).mode, StorageMode.cloud);
    });

    test('authenticated user who explicitly enabled localStorageOnly gets local mode — the new override', () async {
      SharedPreferences.setMockInitialValues({'thimmah.localStorageOnly': true});
      final preferences = await SharedPreferences.getInstance();
      final auth = AuthController(false)..state = const AuthState(status: AuthStatus.authenticated);
      final container = _containerFor(auth, preferences);
      addTearDown(container.dispose);

      expect(container.read(syncPolicyProvider).mode, StorageMode.local);
    });

    test('toggling localStorageOnly at runtime flips the policy reactively', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final auth = AuthController(false)..state = const AuthState(status: AuthStatus.authenticated);
      final container = _containerFor(auth, preferences);
      addTearDown(container.dispose);

      expect(container.read(syncPolicyProvider).mode, StorageMode.cloud);

      await container.read(settingsControllerProvider.notifier).setLocalStorageOnly(true);
      expect(container.read(syncPolicyProvider).mode, StorageMode.local);

      await container.read(settingsControllerProvider.notifier).setLocalStorageOnly(false);
      expect(container.read(syncPolicyProvider).mode, StorageMode.cloud);
    });

    test('realtime sync is disabled when localStorageOnly is on, even for a Pro signed-in user', () async {
      SharedPreferences.setMockInitialValues({'thimmah.localStorageOnly': true});
      final preferences = await SharedPreferences.getInstance();
      final auth = AuthController(false)..state = const AuthState(status: AuthStatus.authenticated);
      final container = ProviderContainer(overrides: [
        authControllerProvider.overrideWith((ref) => auth),
        sharedPreferencesProvider.overrideWithValue(preferences),
        isProProvider.overrideWithValue(true),
      ]);
      addTearDown(container.dispose);

      expect(container.read(syncPolicyProvider).realtimeSyncEnabled, isFalse);
    });
  });
}
