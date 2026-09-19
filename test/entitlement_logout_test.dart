import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/entitlement/entitlement_controller.dart';
import 'package:thimmah/core/entitlement/revenuecat_service.dart';

/// نسخة وهمية من RevenueCatService — بتسجّل كل استدعاء بلا لمس SDK
/// حقيقي (Purchases الساكن ما بيشتغل بالاختبار بلا منصّة حقيقية).
class FakeRevenueCatService implements RevenueCatService {
  bool _configured = true;
  final List<String> calls = [];
  String? loggedInUid;

  @override
  bool get isConfigured => _configured;

  @override
  Future<void> configure({String? appUserId}) async {
    calls.add('configure:$appUserId');
  }

  @override
  Future<CustomerInfo?> logIn(String uid) async {
    calls.add('logIn:$uid');
    loggedInUid = uid;
    return null;
  }

  @override
  Future<void> logOut() async {
    calls.add('logOut');
    loggedInUid = null;
  }

  @override
  Future<CustomerInfo?> getCustomerInfo() async {
    calls.add('getCustomerInfo');
    return null;
  }

  @override
  Future<Offering?> getCurrentOffering() async => null;

  @override
  Future<CustomerInfo> purchase(Package package) => throw UnimplementedError();

  @override
  Future<CustomerInfo> restore() => throw UnimplementedError();

  @override
  void addListener(void Function(CustomerInfo) listener) {}

  @override
  void removeListener(void Function(CustomerInfo) listener) {}
}

void main() {
  group('EntitlementController — RevenueCat logIn/logOut wiring on auth transitions', () {
    test('signed out (or guest): calls logOut, never logIn', () async {
      final service = FakeRevenueCatService();
      const auth = AuthState(status: AuthStatus.unauthenticated);
      final controller = EntitlementController(service, auth);

      // `_initialise()` بينطلق من الكونستركتر بشكل async — منستنى دورة
      // event loop حتى يخلص.
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(service.calls, contains('logOut'));
      expect(service.calls.any((c) => c.startsWith('logIn:')), isFalse,
          reason: 'ما لازم نربط RevenueCat بأي uid وما في مستخدم مسجّل دخوله');

      controller.dispose();
    });

    test('disabled auth (Supabase/Firebase off entirely): still calls logOut, not logIn', () async {
      final service = FakeRevenueCatService();
      const auth = AuthState(status: AuthStatus.disabled);
      final controller = EntitlementController(service, auth);

      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(service.calls, contains('logOut'));
      expect(service.calls.any((c) => c.startsWith('logIn:')), isFalse);

      controller.dispose();
    });

    test('when the RevenueCat SDK never configured (no API key), neither logIn nor logOut is attempted', () async {
      final service = FakeRevenueCatService().._configured = false;
      const auth = AuthState(status: AuthStatus.unauthenticated);
      final controller = EntitlementController(service, auth);

      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      // بيوقف عند `!_service.isConfigured` قبل ما يوصل لمنطق logIn/logOut.
      expect(service.calls, isNot(contains('logOut')));
      expect(service.calls.any((c) => c.startsWith('logIn:')), isFalse);

      controller.dispose();
    });
  });
}
