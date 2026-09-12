import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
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
/// **مصدر الحقيقة النهائي هو Firestore**: `users/{uid}/entitlement/current`
/// اللي ما بيكتبه إلا الخادم (webhook من RevenueCat عبر Admin SDK).
/// قواعد الأمان بتمنع كتابته من العميل نهائياً، فما بيقدر أحد يزوّر
/// اشتراكه بتعديل محلي.
///
/// أما SDK فبيعطي **استجابة فورية** بعد الشراء مباشرة (قبل ما يوصل
/// الـwebhook)، وبيشتغل للمستخدم الضيف اللي ما عنده حساب Firebase.
/// بس ما منعتمد عليه وحده لحماية أي شي فعلي — الحماية الحقيقية
/// بالقواعد وبالتحقق من الخادم.
class EntitlementController extends StateNotifier<EntitlementState> {
  EntitlementController(this._service, this._auth) : super(const EntitlementState.unknown()) {
    _initialise();
  }

  final RevenueCatService _service;
  final AuthState _auth;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _serverSubscription;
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
      _watchServerEntitlement(uid);
    }

    _sdkListener = (info) {
      if (!mounted) return;
      final fromSdk = entitlementFromCustomerInfo(info);
      // لو الخادم أكّد Pro، ما بنخفّضها بناءً على الـSDK وحده — ممكن
      // يكون الـSDK لسا ما تحدّث. أما الترقية فمسموحة فوراً لأن
      // المستخدم دفع للتو ولازم يشوف النتيجة.
      if (state.isPro && !fromSdk.isPro && _serverConfirmedPro) return;
      state = fromSdk;
    };
    _service.addListener(_sdkListener!);

    await refresh();

    // فحص الإعداد بوضع التطوير فقط: بيكشف اختلاف اسم الاستحقاق أو
    // نقص الـOffering قبل ما نكتشفها بشراء فاشل.
    if (kDebugMode) await printPaywallDiagnostics();
  }

  bool _serverConfirmedPro = false;

  /// الاستماع لمستند الاستحقاق اللي يكتبه الخادم.
  void _watchServerEntitlement(String uid) {
    _serverSubscription?.cancel();
    _serverSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('entitlement')
        .doc('current')
        .snapshots()
        .listen((snapshot) {
      if (!mounted) return;
      final data = snapshot.data();
      if (data == null) {
        _serverConfirmedPro = false;
        return;
      }

      final expiresRaw = data['expiresAt'];
      final expires = expiresRaw is Timestamp ? expiresRaw.toDate() : null;
      final active = data['status'] == 'active' &&
          (expires == null || expires.isAfter(DateTime.now()));

      _serverConfirmedPro = active;
      if (active) {
        state = EntitlementState(
          status: EntitlementStatus.pro,
          productId: data['productId'] as String?,
          expiresAt: expires,
          willRenew: data['willRenew'] as bool? ?? false,
        );
      } else if (!state.isPro) {
        state = const EntitlementState.free();
      }
    }, onError: (Object error) {
      // فشل القراءة ما بيرفع أحداً لـPro — منسكت ومنكمل بالـSDK.
      debugPrint('entitlement listener error: $error');
    });
  }

  /// إعادة قراءة الحالة من الـSDK.
  Future<void> refresh() async {
    final info = await _service.getCustomerInfo();
    if (!mounted) return;
    final fromSdk = entitlementFromCustomerInfo(info);
    if (_serverConfirmedPro && !fromSdk.isPro) return;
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
    _serverSubscription?.cancel();
    if (_sdkListener != null) _service.removeListener(_sdkListener!);
    super.dispose();
  }
}
