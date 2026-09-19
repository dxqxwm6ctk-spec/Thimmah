import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/core/errors/sync_failure_reporter.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';

/// مستودع بيفشل كل upsertRecord — يحاكي فشل كتابة متكرر (صلاحيات،
/// انقطاع شبكة) لإثبات إن المعاملات المستحقة ما بتوقف الباقي، وما
/// بترمي، حتى لو الكتابة كلها فاشلة.
class AlwaysFailingUpsertRepository implements FinanceRepository {
  FinanceSnapshot snapshot = const FinanceSnapshot();
  int upsertAttempts = 0;

  @override
  Future<FinanceSnapshot> load() async => snapshot;
  @override
  Future<void> save(FinanceSnapshot s) async => snapshot = s;
  @override
  Future<void> saveMeta(FinanceSnapshot s) async => snapshot = s;
  @override
  Future<void> upsertRecord(FinanceCollection c, String id, Map<String, dynamic> d, {DateTime? expectedUpdatedAt}) async {
    upsertAttempts++;
    throw Exception('permission denied');
  }

  @override
  Future<void> deleteRecord(FinanceCollection c, String id) async {}
}

void main() {
  group('reportSyncFailure', () {
    test('never throws even when Firebase/Crashlytics is not initialized', () {
      // بيئة الاختبار ما فيها Firebase.initializeApp() — هذا بالضبط
      // السيناريو اللي لازم reportSyncFailure تتعامل معه بأمان (تحاول
      // Crashlytics، تفشل بهدوء، تكتفي بـdebugPrint).
      expect(
        () => reportSyncFailure('test context', Exception('boom'), StackTrace.current),
        returnsNormally,
      );
    });
  });

  group('FinanceController._materializeRecurring failure handling', () {
    test('a repeatedly failing write does not throw and does not block the controller', () async {
      final repo = AlwaysFailingUpsertRepository();
      final controller = FinanceController(repo);
      await controller.load();
      await controller.addAccount(name: 'كاش', type: AccountType.cash);
      final accountId = controller.state.value!.accounts.single.id;

      // قاعدة تكرار بتاريخ بدء بالماضي — فوراً في مناسبة مستحقة.
      // addRecurringTransaction بينادي _materializeRecurring داخلياً،
      // واللي بيحاول upsertRecord ويفشل — ما لازم يرمي فوق الاستدعاء.
      await expectLater(
        controller.addRecurringTransaction(
          name: 'اشتراك',
          amount: 20,
          type: FinanceTransactionType.expense,
          categoryId: 'other',
          accountId: accountId,
          recurrence: Recurrence.monthly,
          startDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
        completes,
      );

      expect(repo.upsertAttempts, greaterThan(0), reason: 'لازم تحاول الكتابة فعلاً، مش تتجاهلها بصمت من البداية');
      // الكتابة فشلت، فالمعاملة ما لازم تظهر بالحالة المحلية — بترجع
      // تتولّد بالتحميل التالي.
      expect(controller.state.value!.transactions, isEmpty);
      // بس القاعدة نفسها انحفظت (saveMeta منفصلة عن upsertRecord).
      expect(controller.state.value!.recurringTransactions, hasLength(1));
    });
  });
}
