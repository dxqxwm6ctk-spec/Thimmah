import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../features/pro/presentation/paywall_diagnostics.dart';
import '../auth/auth_controller.dart';
import 'entitlement_state.dart';
import 'revenuecat_service.dart';

final revenueCatServiceProvider = Provider<RevenueCatService>((ref) => RevenueCatService());

/// الحالة اللي تقرأها الواجهة.
final entitlementProvider =
    StateNotifierProvider<EntitlementController, EntitlementState>((ref) {
  return EntitlementController(
    ref.watch(revenueCatServiceProvider),
    ref.watch(authControllerProvider),
  );
});

/// اختصار للفحص السريع بالواجهة.
final isProProvider = Provider<bool>((ref) => ref.watch(entitlementProvider).isPro);

/// يحدّد حالة Pro من مصدرين، والأولوية للأقوى.
///
/// الحالة المحلية مصدر عرض فقط. RevenueCat يبقى مستقلاً عن مخزن بيانات Thimmah.
class EntitlementController extends StateNotifier<EntitlementState> {
  EntitlementController(this._service, this._auth) : super(const EntitlementState.unknown()) {
    _initialise();
  }

  final RevenueCatService _service;
  final AuthState _auth;

  void Function(CustomerInfo)? _sdkListener;

  Future<void> _initialise() async {
    final uid = _auth.status == AuthStatus.authenticated ? _auth.user?.uid : null;

    await _service.configure(appUserId: uid);
    if (!mounted) return;

    if (!_service.isConfigured) {
      // ما انهيّأ الـSDK (مفتاح ناقص أو منصّة غير مدعومة): بيضل التطبيق
      // شغّالاً مجاناً بالكامل بدل ما يعلق بحالة تحميل أبدية.
      state = const EntitlementState.free();
      return;
    }

    if (uid != null) {
      await _service.logIn(uid);
    } else {
      // تسجيل خروج (أو ضيف بلا حساب) — لازم نفكّ ربط RevenueCat عن آخر
      // مستخدم، وإلا لو دخل مستخدم تاني على نفس الجهاز بلا تسجيل دخول
      // فوري، بيضل يشوف CustomerInfo المخزّن مؤقتاً تبع المستخدم
      // السابق لحد ما يسجّل دخوله هو ويستدعي logIn الخاص فيه.
      await _service.logOut();
    }

    _sdkListener = (info) {
      if (!mounted) return;
      final fromSdk = entitlementFromCustomerInfo(info);
      // لو الخادم أكّد Pro، ما بنخفّضها بناءً على الـSDK وحده — ممكن
      // يكون الـSDK لسا ما تحدّث. أما الترقية فمسموحة فوراً لأن
      // المستخدم دفع للتو ولازم يشوف النتيجة.
      state = fromSdk;
    };
    _service.addListener(_sdkListener!);

    await refresh();

    // فحص الإعداد بوضع التطوير فقط: بيكشف اختلاف اسم الاستحقاق أو
    // نقص الـOffering قبل ما نكتشفها بشراء فاشل.
    if (kDebugMode) await printPaywallDiagnostics();
  }

  /// إعادة قراءة الحالة من الـSDK.
  Future<void> refresh() async {
    final info = await _service.getCustomerInfo();
    if (!mounted) return;
    final fromSdk = entitlementFromCustomerInfo(info);
    state = fromSdk;
  }

  /// شراء باقة. بيرجّع true لو صار المستخدم Pro.
  Future<bool> purchase(Package package) async {
    final info = await _service.purchase(package);
    if (!mounted) return false;
    state = entitlementFromCustomerInfo(info);
    return state.isPro;
  }

  /// استعادة المشتريات.
  Future<bool> restore() async {
    final info = await _service.restore();
    if (!mounted) return false;
    final restored = entitlementFromCustomerInfo(info);
    state = restored;
    return restored.isPro;
  }

  @override
  void dispose() {
    if (_sdkListener != null) _service.removeListener(_sdkListener!);
    super.dispose();
  }
}
