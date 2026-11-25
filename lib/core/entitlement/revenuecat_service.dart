import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:purchases_flutter/purchases_flutter.dart';

import 'entitlement_state.dart';

/// مفاتيح RevenueCat العامة (public SDK keys).
///
/// هدول مصمَّمون ليتشحنوا جوا التطبيق — مش أسرار. المفتاح السرّي
/// (secret key) بيضل على الخادم فقط وما بينحط هون أبداً.
///
/// بتنمرّر وقت البناء لتسهيل تبديلها بلا تعديل كود:
///   flutter build --dart-define=REVENUECAT_IOS_KEY=appl_xxx
class RevenueCatKeys {
  static const ios = String.fromEnvironment('REVENUECAT_IOS_KEY',
    defaultValue: '');
  static const android = String.fromEnvironment('REVENUECAT_ANDROID_KEY',
    defaultValue: '');

  static String get current =>
      defaultTargetPlatform == TargetPlatform.iOS ? ios : android;
}

// ملاحظة: ما في قائمة معرّفات منتجات بالكود — وهذا مقصود.
//
// الباقات والأسعار بتيجي كلها من الـOffering الحالي بلوحة RevenueCat.
// أي قائمة ثابتة هون بتتعتّق أول ما تتغيّر المنتجات، وبتعطي فحوصات
// كاذبة (صار فيه منتجات Test Store ومنتجات App Store بنفس الاستحقاق).

/// خطأ مفهوم للمستخدم مع تمييز الإلغاء عن الفشل الحقيقي.
class PurchaseFailure implements Exception {
  const PurchaseFailure(this.message, {this.cancelled = false});
  final String message;

  /// المستخدم أغلق نافذة الشراء — مش خطأ، وما بنعرضله رسالة حمراء.
  final bool cancelled;

  @override
  String toString() => message;
}

/// غلاف RevenueCat.
///
/// مسؤوليته: التهيئة، قراءة العروض، الشراء، الاستعادة، ومزامنة هوية
/// المستخدم. لا يقرر بنفسه من هو Pro — بيرجّع الحالة والطبقة الأعلى
/// بتقرر (شوف entitlement_controller.dart).
class RevenueCatService {
  bool _configured = false;
  bool _warnedMissingKey = false;
  bool get isConfigured => _configured;

  /// تهيئة الـSDK مرة واحدة.
  ///
  /// [appUserId] هو معرّف مستخدم Supabase حتى يوصل الـwebhook حامل
  /// نفس المعرّف ويكتب الاستحقاق بالمسار الصح. لو المستخدم ضيف
  /// بنمرّر null وRevenueCat بيولّد معرّفاً مجهولاً، وبنربطه لاحقاً
  /// بـ[logIn] لما يسجّل دخول.
  Future<void> configure({String? appUserId}) async {
    if (_configured) return;
    if (RevenueCatKeys.current.isEmpty) {
      // configure بتنعاد مع كل تغيّر بحالة الدخول — منكتب التنبيه مرة وحدة.
      if (!_warnedMissingKey) debugPrint('RevenueCat is disabled: no platform API key was provided.');
      _warnedMissingKey = true;
      return;
    }
    try {
      if (kDebugMode) {
        await Purchases.setLogLevel(LogLevel.debug);
      }
      final configuration = PurchasesConfiguration(RevenueCatKeys.current)
        ..appUserID = appUserId;
      await Purchases.configure(configuration);
      _configured = true;
    } on PlatformException catch (error) {
      // فشل التهيئة ما بيوقف التطبيق: بيضل يشتغل مجاناً بالكامل.
      debugPrint('RevenueCat configure failed: ${error.message}');
    }
  }

  /// ربط مشتريات RevenueCat بحساب Supabase.
  Future<CustomerInfo?> logIn(String uid) async {
    if (!_configured) return null;
    try {
      final result = await Purchases.logIn(uid);
      return result.customerInfo;
    } on PlatformException catch (error) {
      debugPrint('RevenueCat logIn failed: ${error.message}');
      return null;
    }
  }

  /// فكّ الربط عند تسجيل الخروج — حتى ما يرث المستخدم التالي اشتراك السابق.
  Future<void> logOut() async {
    if (!_configured) return;
    try {
      await Purchases.logOut();
    } on PlatformException catch (error) {
      // الـSDK بيرمي لو المستخدم مجهول أصلاً — مش خطأ يهمنا.
      debugPrint('RevenueCat logOut: ${error.message}');
    }
  }

  Future<CustomerInfo?> getCustomerInfo() async {
    if (!_configured) return null;
    try {
      return await Purchases.getCustomerInfo();
    } on PlatformException catch (error) {
      debugPrint('RevenueCat getCustomerInfo failed: ${error.message}');
      return null;
    }
  }

  /// العرض الحالي (current offering) بمنتجاته.
  Future<Offering?> getCurrentOffering() async {
    if (!_configured) return null;
    try {
      final offerings = await Purchases.getOfferings();
      return offerings.current;
    } on PlatformException catch (error) {
      debugPrint('RevenueCat getOfferings failed: ${error.message}');
      return null;
    }
  }

  /// شراء باقة.
  ///
  /// بيميّز إلغاء المستخدم عن الفشل الحقيقي: الإلغاء تصرّف عادي
  /// وما بيستاهل رسالة خطأ.
  Future<CustomerInfo> purchase(Package package) async {
    try {
      // الواجهة الحديثة بـv10: `purchase(PurchaseParams)`.
      // `purchasePackage` صارت deprecated.
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return result.customerInfo;
    } on PlatformException catch (error) {
      final code = PurchasesErrorHelper.getErrorCode(error);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        throw const PurchaseFailure('أُلغيت عملية الشراء', cancelled: true);
      }
      throw PurchaseFailure(_messageFor(code));
    }
  }

  /// استعادة المشتريات — آبل بتشترط وجود هالخيار بالواجهة.
  Future<CustomerInfo> restore() async {
    try {
      return await Purchases.restorePurchases();
    } on PlatformException catch (error) {
      final code = PurchasesErrorHelper.getErrorCode(error);
      throw PurchaseFailure(_messageFor(code));
    }
  }

  /// الاستماع لتغيّر حالة المشتري (تجديد، انتهاء، شراء من جهاز آخر).
  void addListener(void Function(CustomerInfo) listener) {
    if (!_configured) return;
    Purchases.addCustomerInfoUpdateListener(listener);
  }

  void removeListener(void Function(CustomerInfo) listener) {
    if (!_configured) return;
    Purchases.removeCustomerInfoUpdateListener(listener);
  }

  String _messageFor(PurchasesErrorCode code) => switch (code) {
        PurchasesErrorCode.purchaseNotAllowedError =>
          'الشراء غير مسموح على هذا الجهاز. راجع إعدادات القيود.',
        PurchasesErrorCode.purchaseInvalidError =>
          'تعذّر إتمام الشراء. تأكد من طريقة الدفع في حسابك.',
        PurchasesErrorCode.productNotAvailableForPurchaseError =>
          'هذا الاشتراك غير متاح حالياً، حاول لاحقاً.',
        PurchasesErrorCode.networkError =>
          'تعذّر الاتصال بالإنترنت. تأكد من الشبكة وحاول مرة ثانية.',
        PurchasesErrorCode.receiptAlreadyInUseError =>
          'هذا الاشتراك مرتبط بحساب آخر. سجّل دخولك بذاك الحساب.',
        PurchasesErrorCode.paymentPendingError =>
          'الدفعة قيد المعالجة. رح يتفعّل اشتراكك تلقائياً عند اكتمالها.',
        PurchasesErrorCode.storeProblemError =>
          'في مشكلة مؤقتة بمتجر التطبيقات، حاول بعد شوي.',
        _ => 'تعذّر إتمام العملية، حاول مرة أخرى.',
      };
}

/// تحويل `CustomerInfo` لحالة استحقاق.
///
/// **الافتراض الآمن**: أي غياب أو شك = مجاني.
EntitlementState entitlementFromCustomerInfo(CustomerInfo? info) {
  if (info == null) return const EntitlementState.free();

  final entitlement = info.entitlements.active[thimmahEntitlementId];
  if (entitlement == null) return const EntitlementState.free();

  DateTime? expires;
  if (entitlement.expirationDate != null) {
    expires = DateTime.tryParse(entitlement.expirationDate!);
  }

  return EntitlementState(
    status: EntitlementStatus.pro,
    productId: entitlement.productIdentifier,
    expiresAt: expires, // null = مدى الحياة
    willRenew: entitlement.willRenew,
    isSandbox: entitlement.isSandbox,
  );
}
