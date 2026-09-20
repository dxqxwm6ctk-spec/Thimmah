import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/core/auth/account_deletion_service.dart';

/// هوية وهمية — بتثبت إن الخدمة بتاخد الـuid من مصدر هوية Firebase
/// (أو ما يعادله بالاختبار)، لا من `supabaseClient.auth.currentUser`
/// اللي بيضل null دايماً بهالمشروع (Supabase Auth ما بينستعمل للهوية).
class FakeIdentity implements CurrentIdentity {
  FakeIdentity({this.uid});
  @override
  String? uid;
  bool deleteCalled = false;
  Object? deleteError;

  @override
  Future<void> deleteCurrentUser() async {
    deleteCalled = true;
    if (deleteError != null) throw deleteError!;
  }
}

/// مسجّل حذف وهمي — بيسجّل كل نداء (جدول، عمود، قيمة) بلا اتصال شبكة
/// فعلي، وبيقدر يفشل على جدول معيّن لمحاكاة عطل بالنص.
class RecordingRowDeleter implements RowDeleter {
  RecordingRowDeleter({this.failOnTable});
  final String? failOnTable;
  final List<String> calls = [];

  @override
  Future<void> deleteWhere({required String table, required String column, required String value}) async {
    calls.add(table);
    if (table == failOnTable) throw Exception('network failure');
  }
}

/// ملغي دُيون مشتركة وهمي — بيسجّل هل انستدعى وبأي uid، وبيقدر يفشل
/// لمحاكاة عطل شبكة بهالخطوة تحديداً.
class RecordingSharedDebtCanceller implements SharedDebtCanceller {
  RecordingSharedDebtCanceller({this.shouldFail = false});
  final bool shouldFail;
  String? cancelledForUid;
  int callCount = 0;

  @override
  Future<void> cancelSharedDebtsFor(String uid) async {
    callCount++;
    cancelledForUid = uid;
    if (shouldFail) throw Exception('network failure');
  }
}

void main() {
  group('AccountDeletionService', () {
    test('throws a FormatException and touches no table when no user is signed in', () async {
      final rows = RecordingRowDeleter();
      final identity = FakeIdentity(uid: null);
      final service = AccountDeletionService(rowDeleter: rows, identity: identity, sharedDebtCanceller: RecordingSharedDebtCanceller());

      await expectLater(service.deleteAccount(), throwsA(isA<FormatException>()));
      expect(identity.deleteCalled, isFalse);
      expect(rows.calls, isEmpty, reason: 'ما لازم تلمس أي جدول قبل ما تتأكد من وجود مستخدم');
    });

    test('resolves the uid from CurrentIdentity, not Supabase Auth', () async {
      // هذا هو العطل الأصلي بالتحقيق: الخدمة كانت تقرأ
      // `supabaseClient.auth.currentUser` اللي ما بينتعبى إطلاقاً بهالمعمارية
      // (الهوية عند Firebase فقط، الجلسة السحابية بتتوصل بتوكن Firebase JWT
      // لا بمصادقة Supabase حقيقية). لازم الخدمة تشتغل بلا أي جلسة
      // Supabase Auth — الـFakeIdentity هون بيثبت هيك بالضبط، بلا ما تلمس
      // أي حالة Supabase Auth إطلاقاً.
      final rows = RecordingRowDeleter();
      final identity = FakeIdentity(uid: 'firebase-uid-123');
      final service = AccountDeletionService(rowDeleter: rows, identity: identity, sharedDebtCanceller: RecordingSharedDebtCanceller());

      await service.deleteAccount();

      // ما رفضت الـuid — قدرت تحذف الجداول والهوية بنجاح.
      expect(rows.calls, isNotEmpty);
      expect(identity.deleteCalled, isTrue);
    });

    test('deletes every client-writable table and the profile row', () async {
      final rows = RecordingRowDeleter();
      final identity = FakeIdentity(uid: 'uid-1');
      final service = AccountDeletionService(rowDeleter: rows, identity: identity, sharedDebtCanceller: RecordingSharedDebtCanceller());

      await service.deleteAccount();

      const expectedTables = [
        'finance_transactions', 'bills', 'subscriptions', 'budgets',
        'templates', 'recurring_transactions', 'finance_categories',
        'accounts', 'goals', 'people', 'profiles',
      ];
      for (final table in expectedTables) {
        expect(rows.calls, contains(table), reason: '$table لازم ينحذف');
      }
    });

    test('deletes the Firebase identity only after every table succeeds', () async {
      final rows = RecordingRowDeleter();
      final identity = FakeIdentity(uid: 'uid-1');
      final service = AccountDeletionService(rowDeleter: rows, identity: identity, sharedDebtCanceller: RecordingSharedDebtCanceller());

      await service.deleteAccount();

      expect(identity.deleteCalled, isTrue);
      expect(rows.calls.last, 'profiles', reason: 'profiles آخر جدول، وبعده مباشرة حذف الهوية');
    });

    test('cancels shared debts for this uid before deleting the profile row — never deletes shared_debts itself', () async {
      final rows = RecordingRowDeleter();
      final identity = FakeIdentity(uid: 'uid-1');
      final sharedDebts = RecordingSharedDebtCanceller();
      final service = AccountDeletionService(rowDeleter: rows, identity: identity, sharedDebtCanceller: sharedDebts);

      await service.deleteAccount();

      expect(sharedDebts.callCount, 1, reason: 'لازم يُستدعى بالضبط مرة، لا يُتجاهل ولا يتكرر');
      expect(sharedDebts.cancelledForUid, 'uid-1');
      // RowDeleter لا يلمس shared_debts إطلاقاً — الإلغاء وحده مسؤول
      // عنه، وهو تحديث حالة لا حذف صف.
      expect(rows.calls, isNot(contains('shared_debts')));
    });

    test('a shared-debt cancellation failure stops before deleting the profile or the Firebase identity', () async {
      final rows = RecordingRowDeleter();
      final identity = FakeIdentity(uid: 'uid-1');
      final sharedDebts = RecordingSharedDebtCanceller(shouldFail: true);
      final service = AccountDeletionService(rowDeleter: rows, identity: identity, sharedDebtCanceller: sharedDebts);

      await expectLater(service.deleteAccount(), throwsException);

      expect(sharedDebts.callCount, 1);
      expect(rows.calls, isNot(contains('profiles')), reason: 'فشل إلغاء الدُّيون المشتركة لازم يوقف قبل حذف profiles');
      expect(identity.deleteCalled, isFalse, reason: 'وقبل حذف الهوية بالتأكيد');
    });
  });

  group('client-deletable table order respects the FK dependency constraint', () {
    // `finance_transactions`, `bills`, `subscriptions`, `budgets`,
    // `templates`, و`recurring_transactions` كلها عندها foreign key بلا
    // `on delete cascade`/`set null` نحو `finance_categories`/`accounts`
    // (شوف supabase/migrations/001_initial_schema.sql +
    // 002_firebase_uid_ownership.sql). حذف `accounts`/`finance_categories`
    // قبلها بيرمي foreign key violation بقاعدة بيانات حقيقية.
    test('dependents are deleted before finance_categories and accounts, people last', () async {
      final rows = RecordingRowDeleter();
      final identity = FakeIdentity(uid: 'uid-1');
      final service = AccountDeletionService(rowDeleter: rows, identity: identity, sharedDebtCanceller: RecordingSharedDebtCanceller());

      await service.deleteAccount();

      final calls = rows.calls;
      final dependents = ['finance_transactions', 'bills', 'subscriptions', 'budgets', 'templates', 'recurring_transactions'];
      final categoriesIndex = calls.indexOf('finance_categories');
      final accountsIndex = calls.indexOf('accounts');
      for (final dependent in dependents) {
        final dependentIndex = calls.indexOf(dependent);
        expect(dependentIndex, greaterThanOrEqualTo(0), reason: '$dependent لازم ينحذف');
        expect(dependentIndex, lessThan(categoriesIndex), reason: '$dependent لازم ينحذف قبل finance_categories وإلا بترمي FK violation');
        expect(dependentIndex, lessThan(accountsIndex), reason: '$dependent لازم ينحذف قبل accounts وإلا بترمي FK violation');
      }
      expect(calls[calls.length - 2], 'people', reason: 'people قبل الأخير — بعده profiles فقط');
      expect(calls.last, 'profiles');
    });

    test('never attempts to delete entitlements or audit_log — RLS forbids client deletes there', () async {
      final rows = RecordingRowDeleter();
      final identity = FakeIdentity(uid: 'uid-1');
      final service = AccountDeletionService(rowDeleter: rows, identity: identity, sharedDebtCanceller: RecordingSharedDebtCanceller());

      await service.deleteAccount();

      expect(rows.calls, isNot(contains('entitlements')),
          reason: 'entitlements للقراءة فقط بـRLS — الاستحقاق يُكتب من الخادم حصراً');
      expect(rows.calls, isNot(contains('audit_log')),
          reason: 'audit_log إضافة-فقط بـRLS — بلا سياسة حذف عمداً');
    });

    test('a mid-loop table failure stops before deleting the Firebase identity', () async {
      final rows = RecordingRowDeleter(failOnTable: 'accounts');
      final identity = FakeIdentity(uid: 'uid-1');
      final service = AccountDeletionService(rowDeleter: rows, identity: identity, sharedDebtCanceller: RecordingSharedDebtCanceller());

      await expectLater(service.deleteAccount(), throwsException);

      expect(identity.deleteCalled, isFalse,
          reason: 'ما لازم تنحذف الهوية لو فشل حذف بيانات سحابية بالنص');
      expect(rows.calls, isNot(contains('people')), reason: 'الجداول اللي بعد accounts بالترتيب ما لازم تتحاول');
      expect(rows.calls, isNot(contains('profiles')));
    });
  });
}
