import 'finance_models.dart';

/// أنواع السجلات المالية اللي بتنخزّن كمستندات مستقلة.
///
/// الفواتير والاشتراكات والمعاملات بتنمو بلا سقف، فكل وحدة صارت مستند
/// لحاله. أما الحسابات والتصنيفات والميزانيات والأهداف فعددها محدود
/// بطبيعته (عشرات) وبتنقرأ كلها مع بعض دايماً، فبتضل بمستند `meta` واحد.
enum FinanceCollection { transactions, bills, subscriptions }

abstract interface class FinanceRepository {
  /// تحميل اللقطة كاملة.
  ///
  /// بتضل كاملة لأن حسابات `FinanceSnapshot` (مثل `balanceFor` و
  /// `totalBalance`) بتحتاج كل المعاملات بالذاكرة. الترقيم بينضاف
  /// لاحقاً عند الحاجة بلا ما يتغيّر هذا العقد.
  Future<FinanceSnapshot> load();

  /// كتابة اللقطة كاملة — للاستيراد والترحيل فقط، مش للتحرير.
  Future<void> save(FinanceSnapshot snapshot);

  /// الحسابات والتصنيفات والميزانيات والأهداف: مستند واحد صغير.
  Future<void> saveMeta(FinanceSnapshot snapshot);

  /// إنشاء أو تحديث سجل واحد بلا لمس غيره.
  ///
  /// [expectedUpdatedAt] شرط التزامن التفاؤلي — نفس نمط
  /// `PeopleRepository.upsertTransaction`: لو انبعت وما طابق المخزّن،
  /// بترتمي `ConcurrentModificationConflict` (من `people/domain`) وما
  /// بتنكتب ولا بايت. تُترك `null` عند الإنشاء أو عند سجل قديم بلا طابع
  /// زمني.
  Future<void> upsertRecord(FinanceCollection collection, String id, Map<String, dynamic> data, {DateTime? expectedUpdatedAt});

  Future<void> deleteRecord(FinanceCollection collection, String id);
}
