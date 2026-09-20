import 'shared_debt.dart';

/// يُرمى لما محاولة الدفع تتجاوز الرصيد المتبقي — نفس مبدأ
/// `ConcurrentModificationConflict` بـ`PeopleRepository`: فشل صريح
/// أسلم من نجاح كاذب يفسد الرصيد. القاعدة (trigger) ترمي هذا الخطأ
/// أصلاً بالتزامن الحقيقي؛ التطبيق يحوّله هون لنوع Dart واضح بدل
/// PostgrestException خام.
class SharedDebtOverpaymentException implements Exception {
  const SharedDebtOverpaymentException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// واجهة الوصول لبيانات الدَّين المشترك. تنفيذ واحد فقط متوقَّع
/// (Supabase) — الميزة بطبيعتها سحابية (مشاركة بين مستخدمين)، فلا
/// معنى لتنفيذ محلي مثل `LocalPeopleRepository`.
abstract interface class SharedDebtRepository {
  /// كل الدُّيون المشتركة اللي المستخدم الحالي طرف فيها (منشئ أو طرف
  /// ثانٍ) — RLS هو اللي يحصر النتيجة فعلياً، هذا مجرد استدعاء.
  Future<List<SharedDebt>> loadSharedDebts();

  /// كل الدفعات لدَين واحد.
  Future<List<SharedDebtPayment>> loadPayments(String sharedDebtId);

  /// الدعوات الواردة والصادرة للمستخدم الحالي.
  Future<List<SharedDebtInvitation>> loadInvitations();

  /// إنشاء دَين مشترك جديد (بلا طرف ثانٍ بعد — `counterpartyUserId`
  /// فاضي حتى تُقبل دعوة).
  Future<SharedDebt> createSharedDebt({
    required double originalAmount,
    String currency = 'JOD',
    String description = '',
    String? ownerPersonId,
  });

  /// البحث عن مستخدم بالبريد الإلكتروني الكامل — لدعوة دَين مشترك
  /// فقط. يرجّع `null` لو ما في مستخدم بهاد البريد بالضبط.
  Future<({String uid, String displayName})?> findUserByEmail(String email);

  /// اسم مُرسِل دعوة معلّقة موجّهة للمستخدم الحالي — يرجّع `null` لو
  /// ما في دعوة pending فعلية من هاد الـuid (RLS تفرض هالشرط، مش
  /// مجرد اتفاقية عميل). لا يُستعمل لبحث حر عن أي مستخدم.
  Future<String?> findInviterName(String inviterUid);

  /// إرسال دعوة مشاركة لدَين موجود.
  Future<SharedDebtInvitation> sendInvitation({
    required String sharedDebtId,
    required String inviteeUserId,
  });

  /// قبول دعوة — يربط `counterpartyUserId` بالدَّين تلقائياً.
  Future<void> acceptInvitation(String invitationId);

  Future<void> declineInvitation(String invitationId);

  Future<void> cancelInvitation(String invitationId);

  /// تسجيل دفعة. [idempotencyKey] لازم يكون مفتاحاً ثابتاً من
  /// المستدعي (مثل `newId()`) — إعادة نفس المفتاح بعد فشل شبكة
  /// ترجّع نجاحاً بلا تكرار الدفعة، لا خطأ.
  ///
  /// بترمي [SharedDebtOverpaymentException] لو المبلغ أكبر من
  /// المتبقي.
  Future<SharedDebtPayment> addPayment({
    required String sharedDebtId,
    required double amount,
    String note = '',
    required String idempotencyKey,
  });

  /// تسوية الدَّين — أي طرف يقدر يسوّي (لا موافقة الطرفين مطلوبة
  /// بـv1، راجع وثيقة التصميم STEP 14).
  Future<void> settle(String sharedDebtId);

  Future<void> cancel(String sharedDebtId);
}
