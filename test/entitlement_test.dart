import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/core/entitlement/entitlement_state.dart';
import 'package:thimmah/core/entitlement/store_service.dart';

void main() {
  group('الافتراض الآمن', () {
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

  group('App Store مباشرة', () {
    final later = DateTime(2027, 6).millisecondsSinceEpoch;

    test('بلا معاملات أو منتج غريب = مجاني', () {
      expect(appleEntitlementFrom(const []).isPro, isFalse);
      expect(appleEntitlementFrom([(productId: 'something_else', expiresAtMillis: later, json: null)]).isPro, isFalse);
    });

    test('السنوي بيفتح Pro بتاريخه، وبلا ادّعاء إنه ملغي', () {
      final state = appleEntitlementFrom([(productId: appleYearlyProductId, expiresAtMillis: later, json: '{"environment":"Sandbox"}')]);
      expect(state.isPro, isTrue);
      expect(state.expiresAt, DateTime(2027, 6));
      expect(state.isSandbox, isTrue);
      expect(state.isCancelledButActive, isFalse);
    });

    test('Google بلا تاريخ انتهاء ما بينحسب مدى الحياة', () {
      const state = EntitlementState(status: EntitlementStatus.pro, productId: googleProductId, willRenew: true);
      expect(state.isLifetime, isFalse);
    });

    test('مدة التجربة من Google', () {
      expect(isoPeriodInDays('P1W'), 7);
      expect(isoPeriodInDays('P7D'), 7);
      expect(isoPeriodInDays('P1M'), 30);
      expect(isoPeriodInDays('x'), isNull);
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
    test('الإلغاء بس هو اللي بلا رسالة', () {
      expect(const PurchaseFailure(PurchaseFailureKind.cancelled).cancelled, isTrue);
      expect(const PurchaseFailure(PurchaseFailureKind.failed).cancelled, isFalse);
    });
  });
}
