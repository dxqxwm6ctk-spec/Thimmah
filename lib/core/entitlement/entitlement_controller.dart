import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../features/pro/presentation/paywall_diagnostics.dart';
import '../auth/auth_controller.dart';
import 'entitlement_state.dart';
import 'revenuecat_service.dart';
import 'supabase_entitlement_source.dart';

final revenueCatServiceProvider = Provider<RevenueCatService>((ref) => RevenueCatService());
final supabaseEntitlementSourceProvider = Provider<SupabaseEntitlementSource>((ref) => SupabaseEntitlementSource());

/// الحالة اللي تقرأها الواجهة.
final entitlementProvider =
    StateNotifierProvider<EntitlementController, EntitlementState>((ref) {
  return EntitlementController(
    ref.watch(revenueCatServiceProvider),
    ref.watch(authControllerProvider),
    ref.watch(supabaseEntitlementSourceProvider),
  );
});

/// اختصار للفحص السريع بالواجهة.
final isProProvider = Provider<bool>((ref) => ref.watch(entitlementProvider).isPro);

/// يحدّد حالة Pro من مصدرين، والأولوية للأقوى.
///
/// الحالة المحلية مصدر عرض فقط. RevenueCat يبقى مستقلاً عن مخزن بيانات Thimmah.
class EntitlementController extends StateNotifier<EntitlementState> {
  EntitlementController(this._service, this._auth, [EntitlementSource? supabaseSource])
    : _supabaseSource = supabaseSource ?? SupabaseEntitlementSource(),
      super(const EntitlementState.unknown()) {
    _initialise();
  }

  final RevenueCatService _service;
  final AuthState _auth;
  final EntitlementSource _supabaseSource;

  void Function(CustomerInfo)? _sdkListener;

  Future<void> _initialise() async {
    final uid = _auth.status == AuthStatus.authenticated ? _auth.user?.uid : null;

    await _service.configure(appUserId: uid);
    if (!mounted) return;

    if (!_service.isConfigured) {
      // ما انهيّأ الـSDK (مفتاح ناقص أو منصّة غير مدعومة): بيضل
      // Supabase entitlements آخر مصدر ممكن — بلاه، مجاني بالكامل
      // بدل ما يعلق بحالة تحميل أبدية.
      await _refreshFromSupabaseOnly(uid);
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

  /// إعادة قراءة الحالة من RevenueCat، ثم Supabase `entitlements`
  /// كمصدر ثانٍ — أيّهما أكّد Pro يفوز (راجع تعليق
  /// [SupabaseEntitlementSource] لمبرر وجود هالمصدر الثاني).
  Future<void> refresh() async {
    final info = await _service.getCustomerInfo();
    if (!mounted) return;
    final fromSdk = entitlementFromCustomerInfo(info);
    if (fromSdk.isPro) {
      state = fromSdk;
      return;
    }
    await _refreshFromSupabaseOnly(_auth.status == AuthStatus.authenticated ? _auth.user?.uid : null, fallback: fromSdk);
  }

  /// يقرأ Supabase `entitlements` فقط ويستعمله لو أكّد Pro، وإلا
  /// يرجع لـ[fallback] (افتراضياً مجاني).
  Future<void> _refreshFromSupabaseOnly(String? uid, {EntitlementState fallback = const EntitlementState.free()}) async {
    if (uid == null) {
      if (mounted) state = fallback;
      return;
    }
    final fromSupabase = await _supabaseSource.read(uid);
    if (!mounted) return;
    state = fromSupabase ?? fallback;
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
