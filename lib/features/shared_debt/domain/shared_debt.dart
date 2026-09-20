/// حالة الدَّين المشترك — راجع `shared_debts.status` بـ
/// `supabase/migrations/010_shared_debts.sql`.
enum SharedDebtStatus { active, settled, cancelled }

/// حالة الدعوة — راجع `shared_debt_invitations.status`.
enum SharedDebtInvitationStatus { pending, accepted, declined, cancelled, expired }

/// حالة الدفعة — راجع `shared_debt_payments.status`. لا يوجد حذف؛
/// الإبطال هو تغيير الحالة لـ`voided` (يحفظ التاريخ).
enum SharedDebtPaymentStatus { active, voided }

DateTime? _readTimestamp(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}

/// دَين واحد مشترك بين مستخدمين — **مستقل تماماً** عن `Person`/
/// `DebtTransaction`. لا رابط تلقائي بالمجموع المالي الكلي (`DebtSummary`)
/// في v1؛ هذا حد معماري صريح موثّق بوثيقة التصميم، لا نسيان.
///
/// [originalAmount] ثابت بعد الإنشاء — لا يُعدَّل أبداً. الرصيد المتبقي
/// مشتق دائماً من الدفعات النشطة (`SharedDebtBalance`)، لا يُخزَّن هون.
class SharedDebt {
  const SharedDebt({
    required this.id,
    required this.createdByUserId,
    this.counterpartyUserId,
    this.ownerPersonId,
    required this.originalAmount,
    this.currency = 'JOD',
    this.description = '',
    this.status = SharedDebtStatus.active,
    this.createdAt,
    this.updatedAt,
    this.settledAt,
  });

  final String id;

  /// firebase uid للمستخدم اللي أنشأ الدَّين.
  final String createdByUserId;

  /// firebase uid للطرف الثاني — `null` قبل ما تُقبل الدعوة.
  final String? counterpartyUserId;

  /// ربط اختياري بـ`Person` المحلي عند المنشئ (للعرض داخل تفاصيل
  /// الشخص). لا وجود مقابل له عند الطرف الثاني.
  final String? ownerPersonId;

  final double originalAmount;
  final String currency;
  final String description;
  final SharedDebtStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? settledAt;

  bool get isPending => counterpartyUserId == null;
  bool get isActive => status == SharedDebtStatus.active;
  bool get isSettled => status == SharedDebtStatus.settled;
  bool get isCancelled => status == SharedDebtStatus.cancelled;

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdByUserId': createdByUserId,
        'counterpartyUserId': counterpartyUserId,
        'ownerPersonId': ownerPersonId,
        'originalAmount': originalAmount,
        'currency': currency,
        'description': description,
        'status': status.name,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'settledAt': settledAt?.toIso8601String(),
      };

  factory SharedDebt.fromJson(Map<String, dynamic> json) => SharedDebt(
        id: json['id'] as String,
        createdByUserId: json['createdByUserId'] as String,
        counterpartyUserId: json['counterpartyUserId'] as String?,
        ownerPersonId: json['ownerPersonId'] as String?,
        originalAmount: (json['originalAmount'] as num).toDouble(),
        currency: json['currency'] as String? ?? 'JOD',
        description: json['description'] as String? ?? '',
        status: SharedDebtStatus.values.byName(json['status'] as String? ?? 'active'),
        createdAt: _readTimestamp(json['createdAt']),
        updatedAt: _readTimestamp(json['updatedAt']),
        settledAt: _readTimestamp(json['settledAt']),
      );

  SharedDebt copyWith({
    String? counterpartyUserId,
    SharedDebtStatus? status,
    DateTime? updatedAt,
    DateTime? settledAt,
    bool clearSettledAt = false,
  }) =>
      SharedDebt(
        id: id,
        createdByUserId: createdByUserId,
        counterpartyUserId: counterpartyUserId ?? this.counterpartyUserId,
        ownerPersonId: ownerPersonId,
        originalAmount: originalAmount,
        currency: currency,
        description: description,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        settledAt: clearSettledAt ? null : settledAt ?? this.settledAt,
      );
}

/// دفعة واحدة على دَين مشترك — سجل إضافة-فقط، لا يُعدَّل مبلغه أبداً
/// بعد الإنشاء. الإبطال (`status = voided`) هو البديل الوحيد للحذف.
class SharedDebtPayment {
  const SharedDebtPayment({
    required this.id,
    required this.sharedDebtId,
    required this.createdByUserId,
    required this.amount,
    this.note = '',
    this.status = SharedDebtPaymentStatus.active,
    this.idempotencyKey,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String sharedDebtId;
  final String createdByUserId;
  final double amount;
  final String note;
  final SharedDebtPaymentStatus status;

  /// مفتاح ثابت يولّده العميل قبل الإرسال — يمنع إرسال مزدوج لنفس
  /// الدفعة عند إعادة محاولة بعد فشل شبكة (`newId()` كافٍ).
  final String? idempotencyKey;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isActive => status == SharedDebtPaymentStatus.active;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sharedDebtId': sharedDebtId,
        'createdByUserId': createdByUserId,
        'amount': amount,
        'note': note,
        'status': status.name,
        'idempotencyKey': idempotencyKey,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory SharedDebtPayment.fromJson(Map<String, dynamic> json) => SharedDebtPayment(
        id: json['id'] as String,
        sharedDebtId: json['sharedDebtId'] as String,
        createdByUserId: json['createdByUserId'] as String,
        amount: (json['amount'] as num).toDouble(),
        note: json['note'] as String? ?? '',
        status: SharedDebtPaymentStatus.values.byName(json['status'] as String? ?? 'active'),
        idempotencyKey: json['idempotencyKey'] as String?,
        createdAt: _readTimestamp(json['createdAt']),
        updatedAt: _readTimestamp(json['updatedAt']),
      );
}

/// دعوة مشاركة دَين — دورة حياة واحدة من `pending` لحالة نهائية.
class SharedDebtInvitation {
  const SharedDebtInvitation({
    required this.id,
    required this.sharedDebtId,
    required this.inviterUserId,
    required this.inviteeUserId,
    this.status = SharedDebtInvitationStatus.pending,
    this.createdAt,
    this.respondedAt,
    this.expiresAt,
  });

  final String id;
  final String sharedDebtId;
  final String inviterUserId;
  final String inviteeUserId;
  final SharedDebtInvitationStatus status;
  final DateTime? createdAt;
  final DateTime? respondedAt;
  final DateTime? expiresAt;

  bool get isPending => status == SharedDebtInvitationStatus.pending;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sharedDebtId': sharedDebtId,
        'inviterUserId': inviterUserId,
        'inviteeUserId': inviteeUserId,
        'status': status.name,
        'createdAt': createdAt?.toIso8601String(),
        'respondedAt': respondedAt?.toIso8601String(),
        'expiresAt': expiresAt?.toIso8601String(),
      };

  factory SharedDebtInvitation.fromJson(Map<String, dynamic> json) => SharedDebtInvitation(
        id: json['id'] as String,
        sharedDebtId: json['sharedDebtId'] as String,
        inviterUserId: json['inviterUserId'] as String,
        inviteeUserId: json['inviteeUserId'] as String,
        status: SharedDebtInvitationStatus.values.byName(json['status'] as String? ?? 'pending'),
        createdAt: _readTimestamp(json['createdAt']),
        respondedAt: _readTimestamp(json['respondedAt']),
        expiresAt: _readTimestamp(json['expiresAt']),
      );

  SharedDebtInvitation copyWith({SharedDebtInvitationStatus? status, DateTime? respondedAt}) => SharedDebtInvitation(
        id: id,
        sharedDebtId: sharedDebtId,
        inviterUserId: inviterUserId,
        inviteeUserId: inviteeUserId,
        status: status ?? this.status,
        createdAt: createdAt,
        respondedAt: respondedAt ?? this.respondedAt,
        expiresAt: expiresAt,
      );
}

/// الرصيد المشتق لدَين مشترك — يُحسب دائماً، لا يُخزَّن أبداً. يقابل
/// `shared_debt_balances` view بقاعدة البيانات (نفس منطق الحساب
/// مكرّر هون فقط للحالة المحلية/الاختبار قبل وصول القراءة الفعلية).
class SharedDebtBalance {
  const SharedDebtBalance({required this.originalAmount, required this.paid});

  final double originalAmount;
  final double paid;

  double get remaining => originalAmount - paid;
  bool get isSettled => remaining < 0.01;

  factory SharedDebtBalance.compute(SharedDebt debt, List<SharedDebtPayment> payments) {
    final paid = payments
        .where((payment) => payment.sharedDebtId == debt.id && payment.isActive)
        .fold(0.0, (sum, payment) => sum + payment.amount);
    return SharedDebtBalance(originalAmount: debt.originalAmount, paid: paid);
  }
}
