import 'package:flutter/foundation.dart';

import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';
import 'local_finance_repository.dart';
import 'supabase_finance_repository.dart';

/// مستودع مالي يجمع المحلي والسحابة بنمط Offline-First:
///
/// 1. `load()` بيرجّع البيانات المحلية **فوراً** — الشاشة تظهر بلا تأخير.
/// 2. بعد الإعادة مباشرة، بينطلق `_refreshFromCloud()` بالخلفية.
/// 3. عند نجاح التحديث، بيحدّث الـ cache المحلي ثم بيستدعي [onRemoteRefresh]
///    حتى يعرف `FinanceController` إنه يُحدّث الحالة بالبيانات الجديدة.
///
/// كل الكتابات (`upsertRecord`, `deleteRecord`, `saveMeta`, `save`) بتصير
/// محلياً أولاً (متفائل) ثم سحابياً — نفس السلوك السابق، بس صريح هون.
class CachedFinanceRepository implements FinanceRepository {
  CachedFinanceRepository({
    required this.local,
    required this.remote,
  });

  final LocalFinanceRepository local;
  final SupabaseFinanceRepository remote;

  /// callback يُعيّنه `financeControllerProvider` بعد بناء الـcontroller —
  /// طريقة كسر الدائرة المرجعية بلا تغيير واجهة [FinanceRepository].
  void Function(FinanceSnapshot)? onRemoteRefreshBound;

  /// timeout على كل طلب سحابي — 15 ثانية تكفي لأي حالة شبكة طبيعية،
  /// وتمنع التعليق اللانهائي على أندرويد عند انقطاع الاتصال.
  static const _timeout = Duration(seconds: 15);

  @override
  Future<FinanceSnapshot> load() async {
    // 1. أرجع المحلي فوراً.
    final cached = await local.load();

    // 2. شغّل التحديث السحابي بالخلفية — unawaited عمداً.
    _refreshFromCloud(cached);

    return cached;
  }

  /// يجلب من Supabase بالخلفية ويُحدّث المحلي عند النجاح.
  ///
  /// الأخطاء تُبلَع بهدوء — انقطاع الشبكة لا يُفشل `load()` الأصلية.
  Future<void> _refreshFromCloud(FinanceSnapshot previous) async {
    try {
      final fresh = await remote.load().timeout(_timeout);

      // لا تكتب إذا البيانات لم تتغير (مقارنة سريعة بعدد السجلات +
      // آخر updated_at للعمليات — كافٍ عملياً بلا مقارنة عميقة).
      if (_isEquivalent(previous, fresh)) return;

      // حدّث الـ cache المحلي بالبيانات الطازجة.
      await local.save(fresh);

      // أخبر الـ controller ليحدّث الحالة على الشاشة.
      onRemoteRefreshBound?.call(fresh);
    } catch (error, stack) {
      // خطأ شبكة أو RLS — التطبيق يضل يعمل بالبيانات المحلية.
      debugPrint('CachedFinanceRepository: فشل التحديث السحابي: $error\n$stack');
    }
  }

  /// مقارنة سريعة لتجنّب كتابة غير ضرورية للمحلي والإخطار الوهمي.
  bool _isEquivalent(FinanceSnapshot a, FinanceSnapshot b) {
    if (a.accounts.length != b.accounts.length) return false;
    if (a.transactions.length != b.transactions.length) return false;
    if (a.categories.length != b.categories.length) return false;
    if (a.bills.length != b.bills.length) return false;
    if (a.subscriptions.length != b.subscriptions.length) return false;
    if (a.budgets.length != b.budgets.length) return false;
    if (a.goals.length != b.goals.length) return false;
    if (a.templates.length != b.templates.length) return false;
    if (a.recurringTransactions.length != b.recurringTransactions.length) {
      return false;
    }
    // مقارنة آخر updatedAt للعمليات كإشارة تغيير كافية.
    final aLatest = a.transactions.fold<DateTime?>(
      null,
      (prev, t) =>
          prev == null ||
                  (t.updatedAt != null && t.updatedAt!.isAfter(prev))
              ? t.updatedAt
              : prev,
    );
    final bLatest = b.transactions.fold<DateTime?>(
      null,
      (prev, t) =>
          prev == null ||
                  (t.updatedAt != null && t.updatedAt!.isAfter(prev))
              ? t.updatedAt
              : prev,
    );
    return aLatest == bLatest;
  }

  // ─── الكتابات: محلي أولاً ثم سحابي ────────────────────────────────────────

  @override
  Future<void> upsertRecord(
    FinanceCollection collection,
    String id,
    Map<String, dynamic> data, {
    DateTime? expectedUpdatedAt,
  }) async {
    // محلي أولاً (متفائل — فوري).
    await local.upsertRecord(
      collection,
      id,
      data,
      expectedUpdatedAt: expectedUpdatedAt,
    );
    // سحابي — لو فشل بـ ConcurrentModificationConflict، الـ controller يعالجه.
    await remote.upsertRecord(
      collection,
      id,
      data,
      expectedUpdatedAt: expectedUpdatedAt,
    );
  }

  @override
  Future<void> deleteRecord(FinanceCollection collection, String id) async {
    await local.deleteRecord(collection, id);
    await remote.deleteRecord(collection, id);
  }

  @override
  Future<void> saveMeta(FinanceSnapshot snapshot) async {
    await local.saveMeta(snapshot);
    await remote.saveMeta(snapshot);
  }

  @override
  Future<void> save(FinanceSnapshot snapshot) async {
    await local.save(snapshot);
    await remote.save(snapshot);
  }
}
