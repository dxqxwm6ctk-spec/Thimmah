import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import 'entitlement_state.dart';
import 'pro_plans.dart';
import 'store_service.dart';
import 'supabase_entitlement_source.dart';

final storeServiceProvider = Provider<StoreService>((ref) => StoreService());
final supabaseEntitlementSourceProvider = Provider<SupabaseEntitlementSource>((ref) => SupabaseEntitlementSource());

/// الحالة اللي تقرأها الواجهة.
final entitlementProvider =
    StateNotifierProvider<EntitlementController, EntitlementState>((ref) {
  return EntitlementController(
    ref.watch(storeServiceProvider),
    ref.watch(authControllerProvider),
    ref.watch(supabaseEntitlementSourceProvider),
  );
});

/// اختصار للفحص السريع بالواجهة.
final isProProvider = Provider<bool>((ref) => ref.watch(entitlementProvider).isPro);

/// يحدّد حالة Pro: المتجر أولاً، ثم منحة يدوية من الخادم لو موجودة.
///
/// الاشتراك مربوط بحساب المتجر (Apple ID / Google) مش بحساب ذمّتي، فبيشتغل
/// بلا تسجيل دخول وبينتقل بين أجهزة نفس الحساب.
class EntitlementController extends StateNotifier<EntitlementState> {
  EntitlementController(this._store, this._auth, [EntitlementSource? supabaseSource])
    : _supabaseSource = supabaseSource ?? SupabaseEntitlementSource(),
      super(const EntitlementState.unknown()) {
    _initialise();
  }

  final StoreService _store;
  final AuthState _auth;
  final EntitlementSource _supabaseSource;
  StreamSubscription<void>? _changes;

  Future<void> _initialise() async {
    _changes = _store.changes.listen((_) => refresh());
    await _store.start();
    if (mounted) await refresh();
  }

  Future<void> refresh() async {
    final fromStore = await _store.entitlement();
    if (!mounted) return;
    if (fromStore != null && fromStore.isPro) {
      state = fromStore;
      return;
    }
    final uid = _auth.status == AuthStatus.authenticated ? _auth.user?.uid : null;
    final granted = uid == null ? null : await _supabaseSource.read(uid);
    if (!mounted) return;
    if (granted != null) {
      state = granted;
    } else if (fromStore == null && state.isPro) {
      // تعذّرت القراءة: منضل على آخر حالة أكيدة بهالجلسة.
      return;
    } else {
      state = const EntitlementState.free();
    }
  }

  /// بيرجّع true لو صار المستخدم Pro، وبيرمي [PurchaseFailure] لو ما تمّ.
  Future<bool> purchase(ProPlan plan) async {
    await _store.purchase(plan);
    if (!mounted) return false;
    await refresh();
    return mounted && state.isPro;
  }

  Future<bool> restore() async {
    await _store.restore();
    if (!mounted) return false;
    await refresh();
    return mounted && state.isPro;
  }

  Future<void> manage() async {
    await _store.manage();
    if (mounted) await refresh();
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }
}
