import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/core/ads/ad_config.dart';
import 'package:thimmah/core/ads/ads_service.dart';
import 'package:thimmah/core/entitlement/entitlement_controller.dart';
import 'package:thimmah/core/entitlement/entitlement_state.dart';

const _googleTestPublisher = 'ca-app-pub-3940256099942544';

class _FixedEntitlement extends StateNotifier<EntitlementState> implements EntitlementController {
  _FixedEntitlement(super.state);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

bool _showsAds(EntitlementState state, {bool withService = true}) {
  final container = ProviderContainer(overrides: [
    entitlementProvider.overrideWith((ref) => _FixedEntitlement(state)),
    if (withService) adsServiceProvider.overrideWithValue(AdsService()),
  ]);
  addTearDown(container.dispose);
  return container.read(showAdsProvider);
}

void main() {
  test('الإعلانات للمجاني الأكيد بس', () {
    expect(_showsAds(const EntitlementState.free()), isTrue);
    expect(_showsAds(const EntitlementState(status: EntitlementStatus.pro)), isFalse);
    // لسا عم نقرأ: ممكن يكون مشترك دافع.
    expect(_showsAds(const EntitlementState.unknown()), isFalse);
    expect(_showsAds(const EntitlementState.free(), withService: false), isFalse);
  });

  test('الطلب غير مخصّص وبلا أي بيانات من التطبيق', () {
    expect(AdsService.request.nonPersonalizedAds, isTrue);
    expect(AdsService.request.keywords, isNull);
    expect(AdsService.request.contentUrl, isNull);
    expect(AdsService.request.extras, isNull);
  });

  test('وضع الفحص مطفي إلا لو انطلب بالبناء', () => expect(AdConfig.testAds, isFalse));

  // التطبيق بينهار عند التشغيل بلا معرّف تطبيق صالح، ووحدة حقيقية تحت
  // معرّف تجريبي (أو العكس) ما بتعرض شي وبلا أي خطأ واضح.
  for (final (name, path, pattern, unitId) in [
    ('iOS', 'ios/Runner/Info.plist', RegExp(r'GADApplicationIdentifier</key>\s*<string>([^<]+)<'), AdConfig.iosBannerUnitId),
    ('Android', 'android/app/src/main/AndroidManifest.xml', RegExp(r'gms\.ads\.APPLICATION_ID"\s*android:value="([^"]+)"'), AdConfig.androidBannerUnitId),
  ]) {
    test('معرّفات $name متطابقة', () {
      final appId = pattern.firstMatch(File(path).readAsStringSync())?.group(1);
      expect(appId, matches(RegExp(r'^ca-app-pub-\d{16}~\d{10}$')));
      final publisher = appId!.split('~').first;
      if (unitId.isEmpty) {
        expect(publisher, _googleTestPublisher);
      } else {
        expect(unitId, matches(RegExp(r'^ca-app-pub-\d{16}/\d{10}$')));
        expect(unitId.split('/').first, publisher);
        expect(publisher, isNot(_googleTestPublisher));
      }
    });
  }
}
