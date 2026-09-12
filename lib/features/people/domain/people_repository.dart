import 'person.dart';

/// يُرمى عند فشل الكتابة بسبب تعديل متزامن من جهاز آخر.
///
/// وجوده مقصود: البديل هو الكتابة فوق تعديل الجهاز الآخر بصمت، وهذا
/// في تطبيق ذمم يعني اختفاء دَين بلا أي أثر. الفشل الصريح أسلم من
/// النجاح الكاذب — التطبيق بيقدر يعيد التحميل ويسأل المستخدم.
class ConcurrentModificationConflict implements Exception {
  const ConcurrentModificationConflict(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract interface class PeopleRepository {
  Future<List<Person>> loadPeople();

  /// إنشاء أو تحديث شخص واحد — بلا لمس باقي الأشخاص.
  Future<void> upsertPerson(Person person);

  /// حذف شخص ومعاملاته.
  Future<void> deletePerson(String personId);

  /// إنشاء أو تحديث معاملة واحدة — بلا لمس باقي المعاملات.
  ///
  /// [expectedUpdatedAt] شرط التزامن التفاؤلي: لو انبعت وما طابق
  /// المخزّن، بترتمي [ConcurrentModificationConflict] وما بتنكتب ولا
  /// بايت. تُترك `null` عند الإنشاء أو عند سجل قديم بلا طابع زمني.
  Future<void> upsertTransaction(
    String personId,
    DebtTransaction transaction, {
    DateTime? expectedUpdatedAt,
  });

  Future<void> deleteTransaction(String personId, String transactionId);

  /// كتابة المجموعة كاملة.
  ///
  /// للاستيراد والترحيل والنسخ الاحتياطي **فقط**. ممنوع استعمالها في
  /// التحرير العادي: هي اللي كانت بتعيد كتابة الشجرة كلها عند أي تعديل،
  /// وبتفقد تعديلات الأجهزة الأخرى.
  Future<void> savePeople(List<Person> people);
}
