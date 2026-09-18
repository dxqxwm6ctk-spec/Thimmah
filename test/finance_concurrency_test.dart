import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/people/domain/people_repository.dart' show ConcurrentModificationConflict;

/// مستودع وهمي بيحاكي تحقق `updated_at` اللي بيسويه Supabase فعلياً عبر
/// `.eq('updated_at', expectedUpdatedAt)`: الكتابة بترفض لو الطابع الزمني
/// المخزّن اختلف عمّا توقّعه العميل. كل كتابة — حتى الإنشاء — بتختم وقتاً
/// حقيقياً بالخزن المشترك، تماماً متل عمود `updated_at not null default now()`
/// الفعلي. مشترك بين "جهازين" (نسختين من المستودع تشيران لنفس الخزن)
/// لمحاكاة تعارض حقيقي — نفس بنية `firestore_concurrency_test.dart`
/// القديم لكن فوق العقد الجديد.
class ConcurrentFinanceRepository implements FinanceRepository {
  ConcurrentFinanceRepository._(this._store);
  factory ConcurrentFinanceRepository.shared() => ConcurrentFinanceRepository._(_SharedStore());
  ConcurrentFinanceRepository sibling() => ConcurrentFinanceRepository._(_store);

  final _SharedStore _store;

  @override
  Future<FinanceSnapshot> load() async => FinanceSnapshot(bills: _store.bills.values.toList(), subscriptions: _store.subscriptions.values.toList());
  @override
  Future<void> save(FinanceSnapshot s) async {}
  @override
  Future<void> saveMeta(FinanceSnapshot s) async {}

  @override
  Future<void> upsertRecord(FinanceCollection collection, String id, Map<String, dynamic> data, {DateTime? expectedUpdatedAt}) async {
    final stored = _store.updatedAt[id];
    if (expectedUpdatedAt != null && stored != null && stored != expectedUpdatedAt) {
      throw const ConcurrentModificationConflict('تم تعديل العملية من جهاز آخر');
    }
    // نفس إصلاح SupabaseFinanceRepository: نثبّت updatedAt اللي بعثه
    // العميل، بدل ما نحسب وقتاً جديداً هون — وإلا الحالة المحلية
    // المتفائلة ما بتطابق المخزّن أبداً.
    final stamped = data['updatedAt'] != null ? DateTime.parse(data['updatedAt'] as String) : DateTime.now().add(Duration(microseconds: _store.tick++));
    _store.updatedAt[id] = stamped;
    switch (collection) {
      case FinanceCollection.bills:
        _store.bills[id] = Bill.fromJson({...data, 'updatedAt': stamped.toIso8601String()});
      case FinanceCollection.subscriptions:
        _store.subscriptions[id] = Subscription.fromJson({...data, 'updatedAt': stamped.toIso8601String()});
      case FinanceCollection.transactions:
        break;
    }
  }

  @override
  Future<void> deleteRecord(FinanceCollection collection, String id) async {
    _store.updatedAt.remove(id);
    _store.bills.remove(id);
    _store.subscriptions.remove(id);
  }
}

class _SharedStore {
  final Map<String, Bill> bills = {};
  final Map<String, Subscription> subscriptions = {};
  final Map<String, DateTime> updatedAt = {};
  int tick = 0;
}

void main() {
  test('two devices editing the same bill: the second stale write is rejected', () async {
    final repoA = ConcurrentFinanceRepository.shared();
    final repoB = repoA.sibling();

    final deviceA = FinanceController(repoA);
    await deviceA.load();
    await deviceA.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = deviceA.state.value!.accounts.single.id;
    await deviceA.addBill(name: 'كهرباء', amount: 30, dueDate: DateTime(2026, 10), accountId: accountId);
    final billId = deviceA.state.value!.bills.single.id;

    final deviceB = FinanceController(repoB);
    await deviceB.load(); // بيقرأ نفس الفاتورة، بنفس updatedAt اللي الخزن سجّله وقت الإنشاء.

    // الجهاز A يعدّل أولاً وينجح — هذا بيغيّر updated_at بالخزن المشترك.
    final billOnA = deviceA.state.value!.bills.single;
    await deviceA.updateBill(Bill(id: billOnA.id, name: billOnA.name, amount: 40, dueDate: billOnA.dueDate, categoryId: billOnA.categoryId, accountId: billOnA.accountId));

    // الجهاز B لسا شايل updatedAt القديم (من قبل تعديل A) ويحاول التعديل.
    final billOnB = deviceB.state.value!.bills.single;
    expect(billOnB.updatedAt, isNotNull);
    expect(
      () => deviceB.updateBill(Bill(id: billOnB.id, name: billOnB.name, amount: 999, dueDate: billOnB.dueDate, categoryId: billOnB.categoryId, accountId: billOnB.accountId)),
      throwsA(isA<ConcurrentModificationConflict>()),
    );

    // تعديل الجهاز A هو الوحيد اللي انحفظ بالخزن المشترك.
    final stored = await repoA.load();
    expect(stored.bills.firstWhere((b) => b.id == billId).amount, 40);
  });

  test('a rejected update does not change the controller\'s local state', () async {
    final repo = ConcurrentFinanceRepository.shared();
    final controller = FinanceController(repo);
    await controller.load();
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = controller.state.value!.accounts.single.id;
    await controller.addSubscription(name: 'نتفلكس', amount: 10, nextPayment: DateTime(2026, 10), accountId: accountId);
    // إعادة تحميل حتى يصير عند الـcontroller updatedAt حقيقي من الخزن،
    // بدل null (اللي كان بيلغي شرط CAS بالغلط).
    await controller.load();
    final subId = controller.state.value!.subscriptions.single.id;

    // جهاز آخر يكتب فوق نفس السجل مباشرة بالمخزن المشترك، بدون المرور
    // بالـcontroller — يحاكي كتابة ناجحة من جهاز ثانٍ.
    final other = repo.sibling();
    final onOther = (await other.load()).subscriptions.single;
    await other.upsertRecord(FinanceCollection.subscriptions, subId, Subscription(id: subId, name: onOther.name, amount: 77, nextPayment: onOther.nextPayment, categoryId: onOther.categoryId, accountId: onOther.accountId, recurrence: onOther.recurrence).toJson());

    final beforeConflict = controller.state.value!.subscriptions.single;
    try {
      await controller.updateSubscription(Subscription(id: subId, name: beforeConflict.name, amount: 999, nextPayment: beforeConflict.nextPayment, categoryId: beforeConflict.categoryId, accountId: beforeConflict.accountId, recurrence: beforeConflict.recurrence));
      fail('expected a ConcurrentModificationConflict');
    } on ConcurrentModificationConflict {
      // متوقّع.
    }

    expect(controller.state.value!.subscriptions.single.amount, beforeConflict.amount,
        reason: 'a thrown conflict must roll back to the previous local state, not apply the stale edit');
  });

  test('sequential updates from the same controller succeed without conflict', () async {
    final repo = ConcurrentFinanceRepository.shared();
    final controller = FinanceController(repo);
    await controller.load();
    await controller.addAccount(name: 'ك', type: AccountType.cash);
    final accountId = controller.state.value!.accounts.single.id;
    await controller.addBill(name: 'ماء', amount: 8, dueDate: DateTime(2026, 11), accountId: accountId);
    final bill = controller.state.value!.bills.single;

    await controller.updateBill(Bill(id: bill.id, name: bill.name, amount: 12, dueDate: bill.dueDate, categoryId: bill.categoryId, accountId: bill.accountId));
    final afterFirst = controller.state.value!.bills.single;
    await controller.updateBill(Bill(id: bill.id, name: bill.name, amount: 15, dueDate: bill.dueDate, categoryId: bill.categoryId, accountId: bill.accountId));

    expect(controller.state.value!.bills.single.amount, 15);
    expect(afterFirst.updatedAt, isNotNull);
  });
}
