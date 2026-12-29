import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../entitlement/entitlement_controller.dart';
import '../entitlement/entitlement_state.dart';
import 'ad_config.dart';

/// `null` = بلا إعلانات (الاختبارات والمنصّات غير المدعومة). `main` بيركّب
/// الخدمة الحقيقية.
final adsServiceProvider = Provider<AdsService?>((ref) => null);

/// هل نعرض إعلانات لهالمستخدم؟
///
/// بس للمجاني **الأكيد**. طول ما الحالة لسا بتنقرأ ما بنعرض شي — مشترك
/// دافع ما لازم يشوف إعلان ولو لثانية عند التشغيل.
final showAdsProvider = Provider<bool>((ref) =>
    ref.watch(adsServiceProvider) != null &&
    ref.watch(entitlementProvider.select((state) => state.status)) == EntitlementStatus.free);

/// موافقة الخصوصية (UMP) وتهيئة الـSDK.
///
/// ما بيشتغل شي منها عند الإقلاع: أول بانر بينطلب هو اللي بيبدأها، فما
/// بتأخّر التشغيل وما بتطلع نافذة موافقة فوق شاشة البداية.
class AdsService {
  Future<bool>? _ready;

  /// بيصير `true` لما القانون بمنطقة المستخدم بيفرض زر لتغيير الموافقة.
  final privacyOptionsRequired = ValueNotifier<bool>(false);

  /// بيرجّع `true` لو مسموح نطلب إعلانات. ما بيرمي أبداً.
  Future<bool> ensureReady() => _ready ??= _prepare().then((ready) {
    // فشل (بلا شبكة مثلاً): منخلّي المحاولة الجاية تعيد من الأول.
    if (!ready) _ready = null;
    return ready;
  });

  Future<bool> _prepare() async {
    try {
      await _gatherConsent();
      await _refreshPrivacyOptions();
      if (!await ConsentInformation.instance.canRequestAds()) return false;
      await MobileAds.instance.initialize();
      return true;
    } catch (error) {
      debugPrint('تعذّر تجهيز الإعلانات: $error');
      return false;
    }
  }

  Future<void> _gatherConsent() {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => finish()).catchError((_) => finish()),
      // فشل التحديث: `canRequestAds` بيرجع لقرار الجلسة السابقة.
      (_) => finish(),
    );
    return done.future;
  }

  Future<void> _refreshPrivacyOptions() async {
    privacyOptionsRequired.value =
        await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;
  }

  Future<void> showPrivacyOptions() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((_) {});
      await _refreshPrivacyOptions();
    } catch (error) {
      debugPrint('تعذّر فتح خيارات الخصوصية: $error');
    }
  }

  /// إعلانات غير مخصّصة بس، وبلا أي كلمات مفتاحية أو بيانات من التطبيق:
  /// ولا رقم ولا اسم من دفتر المستخدم بيوصل لجوجل. وما منطلب إذن التتبّع
  /// (ATT) لأننا ما منستعمل معرّف الإعلانات.
  static const request = AdRequest(nonPersonalizedAds: true);

  String get bannerUnitId => AdConfig.bannerUnitId!;
}
