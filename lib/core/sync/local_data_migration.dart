import '../../features/finance/domain/finance_models.dart';
import '../../features/finance/domain/finance_repository.dart';
import '../../features/people/domain/people_repository.dart';
import '../../features/people/domain/person.dart';
import '../entitlement/sync_policy.dart';

/// نتيجة فحص ما قبل الترحيل — هل عند الحساب السحابي بيانات فعلية
/// أصلاً؟ لازم نعرف هذا **قبل** أي كتابة: لو في بيانات سحابية حقيقية،
/// الكتابة فوقها بصمت ممكن تمسح عمل مستخدم على جهاز تاني.
class CloudDataCheck {
  const CloudDataCheck({required this.hasCloudData});
  final bool hasCloudData;
}

/// ينفّذ الترحيل الموصوف بـ[LocalDataMigration]: يقرأ المحلي، يفحص
/// السحابي، وبيرفض يكتب فوق بيانات سحابية موجودة بلا تأكيد صريح من
/// المستدعي.
///
/// بيعتمد على واجهتي [PeopleRepository]/[FinanceRepository] لا الصنفين
/// الملموسين — بيشتغل مع أي تنفيذ (Supabase فعلياً، أو مزيّف بالاختبار)
/// بلا اتصال شبكة حقيقي وقت الفحص.
///
/// **لا يحذف المحلي أبداً** — يضل نسخة احتياطية على الجهاز حتى لو
/// نجح الترحيل، تماماً متل ما موثّق بـ[LocalDataMigration].
class SupabaseLocalDataMigration implements LocalDataMigration {
  SupabaseLocalDataMigration({
    required this.localPeople,
    required this.localFinance,
    required PeopleRepository cloudPeople,
    required FinanceRepository cloudFinance,
  }) : _cloudPeople = cloudPeople,
       _cloudFinance = cloudFinance;

  final PeopleRepository localPeople;
  final FinanceRepository localFinance;
  final PeopleRepository _cloudPeople;
  final FinanceRepository _cloudFinance;

  /// هل عند الحساب بيانات سحابية فعلية أصلاً (من جهاز تاني سبق ودخل
  /// عليه)؟ لازم يُستدعى قبل [migrate] لتحديد إذا لازم تأكيد المستخدم.
  Future<CloudDataCheck> checkCloudData() async {
    final people = await _cloudPeople.loadPeople();
    if (people.isNotEmpty) return const CloudDataCheck(hasCloudData: true);
    final finance = await _cloudFinance.load();
    final hasFinance = finance.accounts.isNotEmpty ||
        finance.transactions.isNotEmpty ||
        finance.bills.isNotEmpty ||
        finance.subscriptions.isNotEmpty ||
        finance.budgets.isNotEmpty ||
        finance.goals.isNotEmpty;
    return CloudDataCheck(hasCloudData: hasFinance);
  }

  @override
  Future<void> migrateToCloud() async {
    final people = await localPeople.loadPeople();
    final finance = await localFinance.load();
    await _writePeople(people);
    await _writeFinance(finance);
  }

  /// يدمج المحلي فوق السحابي بدل ما يستبدله بالكامل — للحالة اللي فيها
  /// الحساب عنده بيانات سحابية حقيقية والمستخدم أكّد إنه بدّه يضيف
  /// بيانات الجهاز فوقها (لا يفقد أي طرف).
  ///
  /// الدمج بمعرّف السجل (`id`): لو نفس الـid موجود بالطرفين، تفوز نسخة
  /// السحابة (المصدر الأحدث عادة، وهذا نفس مبدأ `updatedAt` بالتعديل
  /// الدقيق بباقي التطبيق) — الغاية الأساسية هون نقل ما هو **جديد** من
  /// الجهاز، لا الكتابة فوق ما هو موجود أصلاً بالسحابة.
  Future<void> mergeIntoCloud() async {
    final localPeopleList = await localPeople.loadPeople();
    final cloudPeopleList = await _cloudPeople.loadPeople();
    final cloudPeopleIds = cloudPeopleList.map((p) => p.id).toSet();
    final mergedPeople = [
      ...cloudPeopleList,
      ...localPeopleList.where((p) => !cloudPeopleIds.contains(p.id)),
    ];
    await _writePeople(mergedPeople, replaceAll: false);

    final localFinanceSnapshot = await localFinance.load();
    final cloudFinanceSnapshot = await _cloudFinance.load();
    final merged = _mergeFinance(cloudFinanceSnapshot, localFinanceSnapshot);
    await _writeFinance(merged, replaceAll: false);
  }

  Future<void> _writePeople(List<Person> people, {bool replaceAll = true}) async {
    if (replaceAll) {
      await _cloudPeople.savePeople(people);
      return;
    }
    for (final person in people) {
      await _cloudPeople.upsertPerson(person);
      for (final transaction in person.transactions) {
        await _cloudPeople.upsertTransaction(person.id, transaction);
      }
    }
  }

  Future<void> _writeFinance(FinanceSnapshot snapshot, {bool replaceAll = true}) async {
    if (replaceAll) {
      await _cloudFinance.save(snapshot);
      return;
    }
    await _cloudFinance.saveMeta(snapshot);
    for (final transaction in snapshot.transactions) {
      await _cloudFinance.upsertRecord(FinanceCollection.transactions, transaction.id, transaction.toJson());
    }
    for (final bill in snapshot.bills) {
      await _cloudFinance.upsertRecord(FinanceCollection.bills, bill.id, bill.toJson());
    }
    for (final subscription in snapshot.subscriptions) {
      await _cloudFinance.upsertRecord(FinanceCollection.subscriptions, subscription.id, subscription.toJson());
    }
  }

  FinanceSnapshot _mergeFinance(FinanceSnapshot cloud, FinanceSnapshot local) {
    List<T> mergeById<T>(List<T> cloudItems, List<T> localItems, String Function(T) idOf) {
      final cloudIds = cloudItems.map(idOf).toSet();
      return [...cloudItems, ...localItems.where((item) => !cloudIds.contains(idOf(item)))];
    }

    return FinanceSnapshot(
      accounts: mergeById(cloud.accounts, local.accounts, (a) => a.id),
      transactions: mergeById(cloud.transactions, local.transactions, (t) => t.id),
      categories: mergeById(cloud.categories, local.categories, (c) => c.id),
      bills: mergeById(cloud.bills, local.bills, (b) => b.id),
      subscriptions: mergeById(cloud.subscriptions, local.subscriptions, (s) => s.id),
      budgets: mergeById(cloud.budgets, local.budgets, (b) => b.id),
      goals: mergeById(cloud.goals, local.goals, (g) => g.id),
      templates: mergeById(cloud.templates, local.templates, (t) => t.id),
      recurringTransactions: mergeById(cloud.recurringTransactions, local.recurringTransactions, (r) => r.id),
    );
  }
}
