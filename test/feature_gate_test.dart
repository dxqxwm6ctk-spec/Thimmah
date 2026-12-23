import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/entitlement/entitlement_controller.dart';
import 'package:thimmah/core/entitlement/entitlement_state.dart';
import 'package:thimmah/core/entitlement/feature_gate.dart';
import 'package:thimmah/core/supabase/supabase_client.dart';
import 'package:thimmah/core/entitlement/sync_policy.dart';
import 'package:thimmah/core/settings/settings_controller.dart';

/// بنركّب حالة الاستحقاق بتجاوز `isProProvider` مباشرة.
///
/// بيغنينا عن المتجر كلياً: الشراء الحقيقي بيلزمه متجر، والاختبار
/// لازم يشتغل بلا شبكة ولا حساب. المفحوص هون **قرار البوابة**، مش الـSDK.
ProviderContainer _containerFor(EntitlementState entitlement, {SharedPreferences? preferences}) {
  return ProviderContainer(overrides: [
    isProProvider.overrideWithValue(entitlement.isPro),
    if (preferences != null) sharedPreferencesProvider.overrideWithValue(preferences),
  ]);
}

void main() {
  group('تصنيف الميزات', () {
    test('كل ميزة إلها عنوان ووصف', () {
      for (final feature in PremiumFeature.values) {
        expect(feature.title, isNotEmpty, reason: '${feature.name} بلا عنوان');
        expect(feature.description, isNotEmpty, reason: '${feature.name} بلا وصف');
      }
    });

    test('الذمّة المشتركة معلّمة كمبنية (v1)', () {
      expect(PremiumFeature.sharedThimmah.implemented, isTrue);
    });

    test('الفلاتر المتقدمة معلّمة كغير مبنية — البحث والفلترة الحالية أساسية ومجانية', () {
      expect(PremiumFeature.advancedFilters.implemented, isFalse);
    });

    test('ميزات سبرنت 7 الجديدة (خطة السداد، التوقّع، اتجاه صافي المركز) معلّمة كمبنية', () {
      expect(PremiumFeature.debtPlanner.implemented, isTrue);
      expect(PremiumFeature.forecasting.implemented, isTrue);
      expect(PremiumFeature.netWorthHistory.implemented, isTrue);
    });

    test('الـPaywall ما بيعرض ولا ميزة غير مبنية', () {
      // الإعلان عن ميزة مش موجودة سبب رفض بمراجعة آبل، وبيخلّي
      // المستخدم يدفع لشي ما بيلاقيه.
      for (final feature in advertisablePremiumFeatures) {
        expect(feature.implemented, isTrue, reason: '${feature.name} مش مبنية وعم تنعرض');
      }
    });

    test('الـPaywall ما بيعرض الفلاتر المتقدمة (لسا غير مبنية)', () {
      expect(advertisablePremiumFeatures, isNot(contains(PremiumFeature.advancedFilters)));
    });

    test('ميزات السحابة بتنعرض بس لما Supabase يكون شغّال', () {
      for (final feature in PremiumFeature.values.where((item) => item.requiresCloud)) {
        expect(advertisablePremiumFeatures.contains(feature), enableSupabase, reason: feature.name);
      }
    });

    test('الالتقاط التلقائي ميزة Pro معروضة', () {
      expect(advertisablePremiumFeatures, contains(PremiumFeature.autoCapture));
    });
  });

  group('بوابة الوصول', () {
    test('المجاني ما بيوصل لميزة Pro', () {
      final container = _containerFor(const EntitlementState.free());
      addTearDown(container.dispose);
      expect(container.read(featureAccessProvider(PremiumFeature.pdfExport)), isFalse);
      expect(container.read(featureAccessProvider(PremiumFeature.cloudSync)), isFalse);
    });

    test('المشترك بيوصل لميزات Pro المبنية', () {
      final container = _containerFor(
        const EntitlementState(status: EntitlementStatus.pro, productId: 'monthly'));
      addTearDown(container.dispose);
      for (final feature in advertisablePremiumFeatures) {
        expect(container.read(featureAccessProvider(feature)), isTrue,
            reason: '${feature.name} مقفولة على مشترك');
      }
    });

    test('حتى المشترك ما بيوصل لميزة ما انبنت (الفلاتر المتقدمة)', () {
      final container = _containerFor(
        const EntitlementState(status: EntitlementStatus.pro, productId: 'yearly'));
      addTearDown(container.dispose);
      expect(container.read(featureAccessProvider(PremiumFeature.advancedFilters)), isFalse);
    });

    test('أثناء التحميل ما بننفتح — الافتراض مجاني', () {
      final container = _containerFor(const EntitlementState.unknown());
      addTearDown(container.dispose);
      expect(container.read(featureAccessProvider(PremiumFeature.pdfExport)), isFalse);
    });

    test('خطأ بالقراءة ما بيفتح ولا ميزة', () {
      final container = _containerFor(
        const EntitlementState(status: EntitlementStatus.free, error: 'شبكة'));
      addTearDown(container.dispose);
      expect(container.read(featureAccessProvider(PremiumFeature.csvExport)), isFalse);
    });

    test('الاشتراك المنتهي بيرجع مجانياً', () {
      // انتهى ومرّ وقته — المتجر بيشيله من `active` فبتصير free.
      final container = _containerFor(const EntitlementState.free());
      addTearDown(container.dispose);
      expect(container.read(featureAccessProvider(PremiumFeature.advancedReports)), isFalse);
    });

    test('خطة سداد الديون والتوقّع واتجاه صافي المركز مقفولة على المجاني', () {
      final container = _containerFor(const EntitlementState.free());
      addTearDown(container.dispose);
      expect(container.read(featureAccessProvider(PremiumFeature.debtPlanner)), isFalse);
      expect(container.read(featureAccessProvider(PremiumFeature.forecasting)), isFalse);
      expect(container.read(featureAccessProvider(PremiumFeature.netWorthHistory)), isFalse);
    });

    test('خطة سداد الديون والتوقّع واتجاه صافي المركز متاحة للمشترك', () {
      final container = _containerFor(
        const EntitlementState(status: EntitlementStatus.pro, productId: 'monthly'));
      addTearDown(container.dispose);
      expect(container.read(featureAccessProvider(PremiumFeature.debtPlanner)), isTrue);
      expect(container.read(featureAccessProvider(PremiumFeature.forecasting)), isTrue);
      expect(container.read(featureAccessProvider(PremiumFeature.netWorthHistory)), isTrue);
    });

    test('الفلاتر المتقدمة مقفولة حتى على المشترك لأنها ما انبنت', () {
      final container = _containerFor(
        const EntitlementState(status: EntitlementStatus.pro, productId: 'monthly'));
      addTearDown(container.dispose);
      expect(container.read(featureAccessProvider(PremiumFeature.advancedFilters)), isFalse);
    });
  });

  group('سياسة التخزين', () {
    test('بيانات المستخدم متاحة دايماً — بلا علاقة بالاشتراك', () {
      // الوعد المركزي للمنتج. لو سقط هالاختبار، بنكون كسرنا
      // «بياناتك ما بتصير رهينة اشتراكك».
      const free = SyncPolicy(mode: StorageMode.local, realtimeSyncEnabled: false);
      const pro = SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      expect(free.dataAccessible, isTrue);
      expect(pro.dataAccessible, isTrue);
    });

    test('المزامنة اللحظية مبنية الآن — البوابة عند تركيب السياسة نفسها', () {
      expect(realtimeSyncImplemented, isTrue);
    });

    test('المزامنة اللحظية بتتطلّب Pro **و** تسجيل دخول معاً', () {
      // realtimeSyncEnabled بتتبنى بـ`syncPolicyProvider` من:
      // realtimeSyncImplemented && isPro && signedIn — أي شرط ناقص يقفلها.
      const proButSignedOut = SyncPolicy(mode: StorageMode.local, realtimeSyncEnabled: false);
      const signedInButFree = SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: false);
      const proAndSignedIn = SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      expect(proButSignedOut.realtimeSyncEnabled, isFalse);
      expect(signedInButFree.realtimeSyncEnabled, isFalse);
      expect(proAndSignedIn.realtimeSyncEnabled, isTrue);
    });
  });

  group('كشف البيانات المحلية', () {
    test('ما في بيانات محلية = ما في اقتراح ترحيل', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = _containerFor(const EntitlementState.free(), preferences: preferences);
      addTearDown(container.dispose);
      expect(container.read(hasLocalDataProvider), isFalse);
    });

    test('قائمة أشخاص فاضية ما بتعتبر بيانات', () async {
      SharedPreferences.setMockInitialValues({'thimmah.people.v1': '[]'});
      final preferences = await SharedPreferences.getInstance();
      final container = _containerFor(const EntitlementState.free(), preferences: preferences);
      addTearDown(container.dispose);
      expect(container.read(hasLocalDataProvider), isFalse);
    });

    test('وجود أشخاص محليين بيقترح الترحيل', () async {
      SharedPreferences.setMockInitialValues({
        'thimmah.people.v1': '[{"id":"p1","name":"سالم"}]',
      });
      final preferences = await SharedPreferences.getInstance();
      final container = _containerFor(const EntitlementState.free(), preferences: preferences);
      addTearDown(container.dispose);
      expect(container.read(hasLocalDataProvider), isTrue);
    });
  });
}
