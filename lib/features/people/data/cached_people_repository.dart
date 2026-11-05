import 'package:flutter/foundation.dart';

import '../domain/people_repository.dart';
import '../domain/person.dart';
import 'local_people_repository.dart';
import 'supabase_people_repository.dart';

/// مستودع أشخاص Offline-First — نفس نمط [CachedFinanceRepository]:
///
/// 1. `loadPeople()` يُعيد المحلي **فوراً** — الشاشة تظهر بلا تأخير.
/// 2. ينطلق `_refreshFromCloud()` في الخلفية بعد الإعادة.
/// 3. عند النجاح: يُحدّث المحلي ويستدعي [onRemoteRefreshBound].
///
/// timeout على كل طلب سحابي (15 ثانية) لمنع التعليق اللانهائي على
/// أندرويد عند ضعف الشبكة أو عدم الاتصال.
class CachedPeopleRepository implements PeopleRepository {
  CachedPeopleRepository({
    required this.local,
    required this.remote,
  });

  final LocalPeopleRepository local;
  final SupabasePeopleRepository remote;

  /// callback يُعيّنه `peopleControllerProvider` بعد بناء الـcontroller.
  void Function(List<Person>)? onRemoteRefreshBound;

  static const _timeout = Duration(seconds: 15);

  @override
  Future<List<Person>> loadPeople() async {
    // 1. أرجع المحلي فوراً.
    final cached = await local.loadPeople();

    // 2. شغّل التحديث السحابي بالخلفية — unawaited عمداً.
    _refreshFromCloud(cached);

    return cached;
  }

  Future<void> _refreshFromCloud(List<Person> previous) async {
    try {
      final fresh = await remote
          .loadPeople()
          .timeout(_timeout);

      // لا تكتب إذا العدد نفسه والمحتوى لم يتغير.
      if (_isEquivalent(previous, fresh)) return;

      await local.savePeople(fresh);
      onRemoteRefreshBound?.call(fresh);
    } catch (error, stack) {
      // خطأ شبكة أو timeout أو RLS — التطبيق يضل يعمل بالمحلي.
      debugPrint('CachedPeopleRepository: فشل التحديث السحابي: $error\n$stack');
    }
  }

  /// مقارنة سريعة بعدد السجلات وآخر updatedAt.
  bool _isEquivalent(List<Person> a, List<Person> b) {
    if (a.length != b.length) return false;
    final aLatest = a.fold<DateTime?>(
      null,
      (prev, p) =>
          prev == null || (p.updatedAt != null && p.updatedAt!.isAfter(prev))
              ? p.updatedAt
              : prev,
    );
    final bLatest = b.fold<DateTime?>(
      null,
      (prev, p) =>
          prev == null || (p.updatedAt != null && p.updatedAt!.isAfter(prev))
              ? p.updatedAt
              : prev,
    );
    return aLatest == bLatest;
  }

  // ─── الكتابات: محلي أولاً ثم سحابي ────────────────────────────────────────

  @override
  Future<void> upsertPerson(Person person) async {
    await local.upsertPerson(person);
    await remote.upsertPerson(person);
  }

  @override
  Future<void> deletePerson(String personId) async {
    await local.deletePerson(personId);
    await remote.deletePerson(personId);
  }

  @override
  Future<void> upsertTransaction(
    String personId,
    DebtTransaction transaction, {
    DateTime? expectedUpdatedAt,
  }) async {
    await local.upsertTransaction(
      personId,
      transaction,
      expectedUpdatedAt: expectedUpdatedAt,
    );
    await remote.upsertTransaction(
      personId,
      transaction,
      expectedUpdatedAt: expectedUpdatedAt,
    );
  }

  @override
  Future<void> deleteTransaction(String personId, String transactionId) async {
    await local.deleteTransaction(personId, transactionId);
    await remote.deleteTransaction(personId, transactionId);
  }

  @override
  Future<void> savePeople(List<Person> people) async {
    await local.savePeople(people);
    await remote.savePeople(people);
  }
}
