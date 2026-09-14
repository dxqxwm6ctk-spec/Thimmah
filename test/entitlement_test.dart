import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/core/entitlement/entitlement_state.dart';
import 'package:thimmah/core/entitlement/revenuecat_service.dart';

void main() {
  group('الافتراض الآمن', () {
    test('null customerInfo = مجاني لا Pro', () {
      expect(entitlementFromCustomerInfo(null).isPro, isFalse);
      expect(entitlementFromCustomerInfo(null).status, EntitlementStatus.free);
    });

    test('الحالة الابتدائية unknown مش Pro', () {
      const state = EntitlementState.unknown();
      expect(state.isPro, isFalse);
      expect(state.isLoading, isTrue);
    });

    test('وجود خطأ ما بيعطي Pro', () {
      const state = EntitlementState(status: EntitlementStatus.free, error: 'شبكة');
      expect(state.isPro, isFalse);
    });
  });

  group('حالات الاشتراك', () {
    test('مدى الحياة: Pro بلا تاريخ انتهاء', () {
      const state = EntitlementState(status: EntitlementStatus.pro, productId: 'lifetime');
      expect(state.isPro, isTrue);
      expect(state.isLifetime, isTrue);
      expect(state.daysRemaining, isNull);
      expect(state.isCancelledButActive, isFalse);
    });

    test('شهري متجدد', () {
      final state = EntitlementState(
        status: EntitlementStatus.pro, productId: 'monthly',
        expiresAt: DateTime.now().add(const Duration(days: 20)), willRenew: true);
      expect(state.isPro, isTrue);
      expect(state.isLifetime, isFalse);
      expect(state.daysRemaining, greaterThan(18));
      expect(state.isCancelledButActive, isFalse);
    });

    test('ملغى لكن فعّال: Pro مع تنبيه', () {
      final state = EntitlementState(
        status: EntitlementStatus.pro, productId: 'yearly',
        expiresAt: DateTime.now().add(const Duration(days: 5)), willRenew: false);
      expect(state.isPro, isTrue, reason: 'لسا فعّال لنهاية المدة');
      expect(state.isCancelledButActive, isTrue);
    });

    test('sandbox متميّز عن الشراء الحقيقي', () {
      const state = EntitlementState(status: EntitlementStatus.pro, isSandbox: true);
      expect(state.isSandbox, isTrue);
    });
  });

  group('معرّفات', () {
    test('معرّف الاستحقاق يطابق لوحة RevenueCat', () {
      // القيمة من لوحة RevenueCat ← Entitlements ← Identifier.
      // لو ما طابقت، `entitlements.active[...]` بترجع null وكل شراء
      // ناجح بيضل «مجاني» بلا أي رسالة خطأ.
      expect(thimmahEntitlementId, 'thimmah_pro');
    });

    test('مش معرّف منتج ولا offering', () {
      // حماية من الخلط الشائع: معرّفات المنتجات إلها شكل ثاني
      // (`thimmah_monthly_pro`)، وحطّها هون بيكسر الاستحقاق بصمت.
      expect(thimmahEntitlementId, isNot(contains('monthly')));
      expect(thimmahEntitlementId, isNot(contains('annual')));
    });
  });

  group('copyWith', () {
    test('يحافظ على الحقول غير الممسوسة', () {
      final base = EntitlementState(
        status: EntitlementStatus.pro, productId: 'monthly',
        expiresAt: DateTime(2027), willRenew: true);
      final updated = base.copyWith(willRenew: false);
      expect(updated.productId, 'monthly');
      expect(updated.expiresAt, DateTime(2027));
      expect(updated.willRenew, isFalse);
    });

    test('clearExpiry يحوّلها لمدى الحياة', () {
      final base = EntitlementState(
        status: EntitlementStatus.pro, expiresAt: DateTime(2027));
      expect(base.copyWith(clearExpiry: true).isLifetime, isTrue);
    });
  });

  group('تمييز الإلغاء عن الفشل', () {
    test('الإلغاء معلّم ليتجاهله الواجهة', () {
      const failure = PurchaseFailure('أُلغيت', cancelled: true);
      expect(failure.cancelled, isTrue);
    });

    test('الفشل الحقيقي غير معلّم', () {
      const failure = PurchaseFailure('تعذّر الاتصال');
      expect(failure.cancelled, isFalse);
    });
  });
}
