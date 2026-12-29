import 'package:flutter/foundation.dart';

/// معرّفات AdMob — مش أسرار، بتنشحن جوّا التطبيق أصلاً.
///
/// معرّف **التطبيق** (`ca-app-pub-…~…`) مكانه بالملفات الأصلية:
/// `ios/Runner/Info.plist` و`android/app/src/main/AndroidManifest.xml`.
/// لازم يتبدّل مع معرّف الوحدة هون سوا — `test/ad_config_test.dart` بيمسك
/// أي نص تبديل.
class AdConfig {
  const AdConfig._();

  /// وحدات البانر الحقيقية من حساب AdMob. فاضي = لسا ما انحطّت، وعندها
  /// نسخة الإصدار ما بتعرض إعلانات أبداً (بدل ما تعرض إعلانات تجريبية).
  static const iosBannerUnitId = 'ca-app-pub-9079254087718125/8428573058';
  static const androidBannerUnitId = '';

  /// وحدات جوجل التجريبية الرسمية. الضغط على إعلان حقيقي أثناء التطوير
  /// بيعرّض حساب AdMob للإيقاف، فالتطوير دايماً على هدول.
  static const _iosTestBanner = 'ca-app-pub-3940256099942544/2435281174';
  static const _androidTestBanner = 'ca-app-pub-3940256099942544/9214589741';

  /// نسخة فحص على TestFlight: إعلانات جوجل التجريبية جوّا بناء إصدار، مع
  /// سبب الفشل مكتوب على الشاشة. بتنشغّل بس من خيار `test_ads` بالـworkflow —
  /// **ممنوع تنرفع للنشر**.
  static const testAds = bool.fromEnvironment('ADS_TEST');

  /// وحدة البانر لهالمنصّة، أو `null` لو ما في إعلانات عليها.
  static String? get bannerUnitId {
    if (kIsWeb) return null;
    final (real, test) = switch (defaultTargetPlatform) {
      TargetPlatform.iOS => (iosBannerUnitId, _iosTestBanner),
      TargetPlatform.android => (androidBannerUnitId, _androidTestBanner),
      _ => ('', ''),
    };
    final id = kReleaseMode && !testAds ? real : test;
    return id.isEmpty ? null : id;
  }

  static bool get enabled => bannerUnitId != null;
}
