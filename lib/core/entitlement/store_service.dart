import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'entitlement_state.dart';
import 'pro_plans.dart';

/// معرّفات الاشتراك بـApp Store Connect — منتج لكل خطة، بنفس المجموعة.
const appleYearlyProductId = 'thimmah_annual_pro';
const appleMonthlyProductId = 'thimmah_monthly_pro';

/// Google Play: منتج واحد بخطتين أساسيتين `monthly` و`yearly`.
const googleProductId = 'thimmah_pro';
const googleYearlyPlanId = 'yearly';
const googleMonthlyPlanId = 'monthly';

enum PurchaseFailureKind { cancelled, pending, unavailable, failed }

class PurchaseFailure implements Exception {
  const PurchaseFailure(this.kind);
  final PurchaseFailureKind kind;

  /// المستخدم أغلق نافذة الشراء — مش خطأ، وما بنعرضله رسالة.
  bool get cancelled => kind == PurchaseFailureKind.cancelled;

  @override
  String toString() => 'PurchaseFailure(${kind.name})';
}

/// المتجر مباشرة: StoreKit 2 على iOS وPlay Billing على Android، بلا وسيط
/// ولا مفاتيح ولا خادم.
///
/// مصدر الحقيقة هو المتجر نفسه بكل قراءة — ما منخزّن «مشترك» محلياً، فما
/// في قيمة تنعدّل يدوياً، والإلغاء والاسترداد بينعكسوا لحالهم. StoreKit 2
/// بيتحقق من توقيع آبل على الجهاز قبل ما يرجّع المعاملة.
class StoreService {
  final _changes = StreamController<void>.broadcast();
  bool _started = false;
  Completer<void>? _purchase;

  /// dart:io مقصود: `defaultTargetPlatform` بيرجع android بالاختبارات.
  bool get isSupported => !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  /// تجديد، انتهاء، موافقة ولي الأمر، شراء من جهاز ثاني، أو رجوع للتطبيق.
  Stream<void> get changes => _changes.stream;

  Future<void> start() async {
    if (_started || !isSupported) return;
    _started = true;
    InAppPurchase.instance.purchaseStream.listen(_onPurchases, onError: (Object error) => debugPrint('Store stream: $error'));
    AppLifecycleListener(onResume: () => _changes.add(null));
    if (Platform.isIOS) await _finishUnfinished();
  }

  /// معاملة ما انتهت (التطبيق انسكّر وقت الدفع) بتمنع أي شراء جديد لنفس
  /// المنتج — منخلّصها عند التشغيل. الاستحقاق نفسه ما بيتأثر.
  Future<void> _finishUnfinished() async {
    try {
      for (final transaction in await SK2Transaction.unfinishedTransactions()) {
        await SK2Transaction.finish(int.parse(transaction.id));
      }
    } catch (error) {
      debugPrint('StoreKit unfinished: $error');
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          await _complete(purchase);
          _settle();
        case PurchaseStatus.pending:
          _settle(PurchaseFailureKind.pending);
        case PurchaseStatus.canceled:
          _settle(PurchaseFailureKind.cancelled);
        case PurchaseStatus.error:
          debugPrint('Store purchase: ${purchase.error}');
          _settle(PurchaseFailureKind.failed);
      }
    }
    _changes.add(null);
  }

  Future<void> _complete(PurchaseDetails purchase) async {
    if (!purchase.pendingCompletePurchase) return;
    try {
      // Google بيرجّع المصاري بعد 3 أيام لو ما انأكّد الشراء.
      await InAppPurchase.instance.completePurchase(purchase);
    } catch (error) {
      debugPrint('Store complete: $error');
    }
  }

  void _settle([PurchaseFailureKind? failure]) {
    final purchase = _purchase;
    if (purchase == null || purchase.isCompleted) return;
    failure == null ? purchase.complete() : purchase.completeError(PurchaseFailure(failure));
  }

  /// الاستحقاق الحالي من المتجر، أو `null` لو **تعذّرت القراءة** — غير عن
  /// «مجاني»، حتى ما نقفل على مشترك دافع بسبب خطأ عابر.
  Future<EntitlementState?> entitlement() async {
    if (!isSupported) return const EntitlementState.free();
    try {
      return Platform.isIOS ? await _appleEntitlement() : await _googleEntitlement();
    } catch (error) {
      debugPrint('Store entitlement: $error');
      return null;
    }
  }

  Future<EntitlementState> _appleEntitlement() async {
    // currentEntitlements بتستثني المنتهي والمسترَد، وبتشمل فترة السماح.
    final transactions = await SK2Transaction.currentEntitlements();
    return appleEntitlementFrom([
      for (final item in transactions) (productId: item.productId, expiresAtMillis: int.tryParse(item.expirationDate ?? ''), json: item.jsonRepresentation),
    ]);
  }

  Future<EntitlementState?> _googleEntitlement() async {
    final addition = InAppPurchase.instance.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final response = await addition.queryPastPurchases();
    if (response.error != null) return null;
    for (final purchase in response.pastPurchases) {
      if (purchase.productID != googleProductId || purchase.billingClientPurchase.purchaseState != PurchaseStateWrapper.purchased) continue;
      await _complete(purchase);
      // Play ما بيعطي الجهاز تاريخ الانتهاء ولا اسم الخطة — ما منخمّنهم.
      return EntitlementState(status: EntitlementStatus.pro, productId: purchase.productID, willRenew: purchase.billingClientPurchase.isAutoRenewing);
    }
    return const EntitlementState.free();
  }

  /// الخطط بأسعار المتجر، السنوية أولاً. فاضية = المتجر مش جاهز.
  Future<List<ProPlan>> plans() async {
    if (!isSupported) return const [];
    try {
      final store = InAppPurchase.instance;
      if (!await store.isAvailable()) return const [];
      final ids = Platform.isIOS ? const {appleYearlyProductId, appleMonthlyProductId} : const {googleProductId};
      final response = await store.queryProductDetails(ids);
      if (response.error != null || response.notFoundIDs.isNotEmpty) debugPrint('Store products: ${response.error} missing=${response.notFoundIDs}');
      final plans = Platform.isIOS ? await _applePlans(response.productDetails) : _googlePlans(response.productDetails);
      return plans..sort((a, b) => (a.isYearly ? 0 : 1).compareTo(b.isYearly ? 0 : 1));
    } catch (error) {
      debugPrint('Store plans: $error');
      return const [];
    }
  }

  Future<List<ProPlan>> _applePlans(List<ProductDetails> products) async {
    final plans = <ProPlan>[];
    for (final product in products.whereType<AppStoreProduct2Details>()) {
      final isYearly = product.id == appleYearlyProductId;
      final intro = product.sk2Product.subscription?.promotionalOffers
          .where((offer) => offer.type == SK2SubscriptionOfferType.introductory && offer.paymentMode == SK2SubscriptionOfferPaymentMode.freeTrial)
          .firstOrNull;
      plans.add(ProPlan(
        id: product.id,
        isYearly: isYearly,
        price: product.rawPrice,
        priceString: product.price,
        currencyCode: product.currencyCode,
        pricePerMonthString: isYearly ? _perMonth(product.rawPrice, product.currencySymbol) : null,
        trialDays: intro != null && await _trialEligible(product.id) ? _appleDays(intro.period) * intro.periodCount : null,
        product: product,
      ));
    }
    return plans;
  }

  Future<bool> _trialEligible(String productId) async {
    try {
      return await SK2Product.isIntroductoryOfferEligible(productId);
    } catch (_) {
      return false; // ما منعد بتجربة مجانية وإحنا مش متأكدين.
    }
  }

  List<ProPlan> _googlePlans(List<ProductDetails> products) {
    final plans = <String, ProPlan>{};
    for (final product in products.whereType<GooglePlayProductDetails>()) {
      final index = product.subscriptionIndex;
      if (index == null) continue;
      final offer = product.productDetails.subscriptionOfferDetails![index];
      if (offer.basePlanId != googleYearlyPlanId && offer.basePlanId != googleMonthlyPlanId) continue;
      // كل عرض بيرجع كعنصر مستقل، وPlay بيرجّع العروض المستحقة بس:
      // منفضّل العرض اللي فيه تجربة على الخطة الأساسية.
      final free = offer.pricingPhases.where((phase) => phase.priceAmountMicros == 0).firstOrNull;
      if (free == null && plans[offer.basePlanId] != null) continue;
      final recurring = offer.pricingPhases.last;
      final isYearly = offer.basePlanId == googleYearlyPlanId;
      final price = recurring.priceAmountMicros / 1000000;
      plans[offer.basePlanId] = ProPlan(
        id: offer.basePlanId,
        isYearly: isYearly,
        price: price,
        priceString: recurring.formattedPrice,
        currencyCode: recurring.priceCurrencyCode,
        pricePerMonthString: isYearly ? _perMonth(price, NumberFormat.simpleCurrency(locale: 'en', name: recurring.priceCurrencyCode).currencySymbol) : null,
        trialDays: free == null ? null : isoPeriodInDays(free.billingPeriod),
        product: product,
      );
    }
    return plans.values.toList();
  }

  /// بيبدأ الشراء وبيستنى نتيجته. بيرمي [PurchaseFailure] لو ما تمّ.
  Future<void> purchase(ProPlan plan) async {
    final product = plan.product;
    if (product == null || !isSupported) throw const PurchaseFailure(PurchaseFailureKind.unavailable);
    final waiting = _purchase = Completer<void>();
    // النتيجة ممكن توصل قبل ما نستناها — بلا هالسطر بتنحسب خطأ غير ممسوك.
    waiting.future.ignore();
    try {
      final param = product is GooglePlayProductDetails ? GooglePlayPurchaseParam(productDetails: product, offerToken: product.offerToken) : PurchaseParam(productDetails: product);
      final launched = await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      if (!launched) throw const PurchaseFailure(PurchaseFailureKind.failed);
      await waiting.future;
    } on PlatformException catch (error) {
      debugPrint('Store buy: ${error.code} ${error.message}');
      if (Platform.isIOS) await _finishUnfinished();
      throw const PurchaseFailure(PurchaseFailureKind.failed);
    } finally {
      _purchase = null;
    }
  }

  /// آبل بتشترط زر الاستعادة. `sync` بتطلب من المستخدم حسابه بالمتجر.
  Future<void> restore() async {
    if (!isSupported) return;
    try {
      if (Platform.isIOS) {
        await InAppPurchase.instance.getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>().sync();
      }
    } catch (error) {
      // إلغاء تسجيل الدخول بالمتجر — منكمّل بقراءة الموجود على الجهاز.
      debugPrint('Store restore: $error');
    }
  }

  /// شاشة إدارة الاشتراك تبع المتجر (إلغاء، تغيير الخطة).
  Future<void> manage() async {
    if (!isSupported) return;
    if (Platform.isIOS) {
      try {
        await InAppPurchase.instance.getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>().showManageSubscriptions();
        return;
      } catch (error) {
        debugPrint('Store manage: $error');
      }
    }
    await launchUrl(
      Uri.parse(Platform.isIOS ? 'https://apps.apple.com/account/subscriptions' : 'https://play.google.com/store/account/subscriptions?sku=$googleProductId&package=com.alhasan.thimmah'),
      mode: LaunchMode.externalApplication,
    );
  }
}

String _perMonth(double yearly, String symbol) => NumberFormat.currency(locale: 'en', symbol: symbol, decimalDigits: 2).format(yearly / 12);

int _appleDays(SK2SubscriptionPeriod period) =>
    period.value *
    switch (period.unit) {
      SK2SubscriptionPeriodUnit.day => 1,
      SK2SubscriptionPeriodUnit.week => 7,
      SK2SubscriptionPeriodUnit.month => 30,
      SK2SubscriptionPeriodUnit.year => 365,
    };

/// `P1W` أو `P7D` أو `P1M` → أيام.
int? isoPeriodInDays(String period) {
  final match = RegExp(r'^P(?:(\d+)Y)?(?:(\d+)M)?(?:(\d+)W)?(?:(\d+)D)?$').firstMatch(period);
  if (match == null) return null;
  int part(int group) => int.parse(match.group(group) ?? '0');
  final days = part(1) * 365 + part(2) * 30 + part(3) * 7 + part(4);
  return days == 0 ? null : days;
}

typedef AppleTransaction = ({String productId, int? expiresAtMillis, String? json});

/// أي شك = مجاني: منتج مش من خططنا ما بيفتح Pro.
EntitlementState appleEntitlementFrom(List<AppleTransaction> transactions) {
  final ours = transactions.where((item) => item.productId == appleYearlyProductId || item.productId == appleMonthlyProductId).toList()
    ..sort((a, b) => (b.expiresAtMillis ?? 0).compareTo(a.expiresAtMillis ?? 0));
  if (ours.isEmpty) return const EntitlementState.free();
  final current = ours.first;
  return EntitlementState(
    status: EntitlementStatus.pro,
    productId: current.productId,
    expiresAt: current.expiresAtMillis == null ? null : DateTime.fromMillisecondsSinceEpoch(current.expiresAtMillis!),
    isSandbox: _environment(current.json) == 'Sandbox',
  );
}

String? _environment(String? json) {
  try {
    return json == null ? null : (jsonDecode(json) as Map<String, dynamic>)['environment'] as String?;
  } catch (_) {
    return null;
  }
}
