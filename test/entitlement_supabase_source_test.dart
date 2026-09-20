import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/entitlement/entitlement_controller.dart';
import 'package:thimmah/core/entitlement/entitlement_state.dart';
import 'package:thimmah/core/entitlement/revenuecat_service.dart';
import 'package:thimmah/core/entitlement/supabase_entitlement_source.dart';

/// نفس الخدمة الوهمية المستعملة بـentitlement_logout_test.dart —
/// بتسجّل كل استدعاء بلا لمس SDK حقيقي.
class FakeRevenueCatService implements RevenueCatService {
  FakeRevenueCatService({bool configured = true}) : _configured = configured;
  final bool _configured;
  final List<String> calls = [];
  CustomerInfo? infoToReturn;

  @override
  bool get isConfigured => _configured;

  @override
  Future<void> configure({String? appUserId}) async => calls.add('configure:$appUserId');

  @override
  Future<CustomerInfo?> logIn(String uid) async {
    calls.add('logIn:$uid');
    return infoToReturn;
  }

  @override
  Future<void> logOut() async => calls.add('logOut');

  @override
  Future<CustomerInfo?> getCustomerInfo() async {
    calls.add('getCustomerInfo');
    return infoToReturn;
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

/// مصدر Supabase وهمي — يرجّع حالة ثابتة بلا أي اتصال شبكة، حتى نقدر
/// نختبر متى بالضبط `EntitlementController` يعتمد عليه.
class FakeEntitlementSource implements EntitlementSource {
  FakeEntitlementSource(this.result);
  final EntitlementState? result;
  int readCount = 0;
  String? lastUid;

  @override
  Future<EntitlementState?> read(String uid) async {
    readCount++;
    lastUid = uid;
    return result;
  }
}

void main() {
  // ملاحظة على نطاق التغطية: `AuthState.user` نوعه `firebase_auth.User`
  // الحقيقي، وما في طريقة سهلة نبنيه وهمياً بلا مكتبة تقليد (نفس القيد
  // الموجود أصلاً بـentitlement_logout_test.dart — كل اختباراتها تغطّي
  // unauthenticated/disabled فقط، لا authenticated). فالاختبارات هون
  // تغطي مسار "بلا uid" (ضيف/غير مسجّل) بدقة، ومسار "uid حقيقي" اتحقّق
  // منه يدوياً حياً على قاعدة الإنتاج الفعلية (راجع سجل commit هذا الملف).
  group('EntitlementController — Supabase entitlements as a secondary source', () {
    test('no uid (guest/unauthenticated): Supabase source is never consulted', () async {
      final service = FakeRevenueCatService(configured: false);
      final supabaseSource = FakeEntitlementSource(const EntitlementState(status: EntitlementStatus.pro));
      const auth = AuthState(status: AuthStatus.unauthenticated);

      final controller = EntitlementController(service, auth, supabaseSource);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(supabaseSource.readCount, 0, reason: 'ما في uid — ما في معنى لقراءة استحقاق لمستخدم غير موجود');
      expect(controller.state.isPro, isFalse);
      controller.dispose();
    });

    test('RevenueCat not configured at all, no uid: state resolves to free, not stuck loading', () async {
      final service = FakeRevenueCatService(configured: false);
      final supabaseSource = FakeEntitlementSource(null);
      const auth = AuthState(status: AuthStatus.unauthenticated);

      final controller = EntitlementController(service, auth, supabaseSource);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(controller.state.status, EntitlementStatus.free);
      expect(controller.state.isLoading, isFalse);
      controller.dispose();
    });

    test('Supabase source returning null (no manual grant) does not override a free RevenueCat state', () async {
      final service = FakeRevenueCatService()..infoToReturn = null;
      final supabaseSource = FakeEntitlementSource(null);
      const auth = AuthState(status: AuthStatus.unauthenticated);

      final controller = EntitlementController(service, auth, supabaseSource);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(controller.state.isPro, isFalse);
      controller.dispose();
    });

    test('a disabled Supabase source (default, unconfigured client) never throws and resolves free', () async {
      // بلا تمرير مصدر وهمي — يستعمل SupabaseEntitlementSource() الحقيقي
      // بشكل افتراضي، اللي لازم يبقى آمناً حتى بلا أي تهيئة Supabase.
      final service = FakeRevenueCatService(configured: false);
      const auth = AuthState(status: AuthStatus.unauthenticated);

      final controller = EntitlementController(service, auth);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(controller.state.status, EntitlementStatus.free);
      controller.dispose();
    });
  });

  group('SupabaseEntitlementSource', () {
    test('constructing it does not touch Supabase.instance (lazy — safe before initialization)', () {
      // بلا تهيئة Supabase بهالاختبار إطلاقاً — لو الإنشاء بلمس
      // Supabase.instance بالكونستركتر، هذا كان يرمي فوراً.
      expect(() => SupabaseEntitlementSource(), returnsNormally);
    });

    test('read() returns null when Supabase is not ready, without throwing', () async {
      final source = SupabaseEntitlementSource();
      final result = await source.read('any-uid');
      expect(result, isNull);
    });
  });
}
