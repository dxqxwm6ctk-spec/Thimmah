/// نوع الفعل المسجَّل بسجل التدقيق.
enum AuditAction { created, updated, deleted, settled, reconciled }

/// نوع الحدث المسجَّل — بيتخزن كرمز ثابت بقاعدة البيانات، والجملة
/// المعروضة بتتبني وقت العرض حسب لغة الواجهة (`audit_summary.dart`).
///
/// **ليش رمز لا نص جاهز**: السجل بينكتب مرة وبينقرأ بعد شهور. لو
/// خزّنّا الجملة نفسها («إضافة شخص: أحمد»)، بتضل بلغة وقت الكتابة
/// للأبد — فمستخدم بدّل للإنجليزي بيشوف سجل نصّه عربي، وبالعكس.
enum AuditEvent {
  personCreated,
  personRenamed,
  personDeleted,
  debtCreated,
  paymentRecorded,
  debtSettled,
  accountCreated,
  transactionCreated,
  transactionUpdated,
  transactionDeleted,
  recurringRuleCreated,
  recurringRuleDeleted,
}

/// سطر واحد بسجل التدقيق — **إضافة فقط**، ما بينكتب فوقه ولا بينمحى.
/// الحماية الفعلية من التلاعب بسياسات RLS (`007_audit_log.sql`)، مو
/// بمنطق التطبيق.
class AuditEntry {
  const AuditEntry({required this.id, required this.action, required this.entityType, required this.entityId, required this.event, this.args = const {}, this.metadata, this.createdAt});
  final String id;
  final AuditAction action;

  /// نوع الكيان: 'person', 'debtTransaction', 'account', 'financeTransaction'...
  final String entityType;
  final String entityId;

  /// الحدث كرمز ثابت — الجملة المعروضة بتتبني منه وقت العرض حسب
  /// اللغة، بدل نص جاهز بلغة وحدة (شوف [AuditEvent]).
  final AuditEvent event;

  /// قيم الجملة (اسم الشخص، المبلغ، الاسم القديم...) — بتتعبّى
  /// بالقالب وقت العرض. القيم نفسها بيانات مستخدم فما بتُترجم.
  final Map<String, String> args;

  /// تفاصيل إضافية اختيارية (مبلغ، اسم قديم/جديد...) — بلا بيانات حسّاسة
  /// زيادة عن اللزوم.
  final Map<String, dynamic>? metadata;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => {'id': id, 'action': action.name, 'entityType': entityType, 'entityId': entityId, 'event': event.name, 'args': args, 'metadata': metadata, 'createdAt': createdAt?.toIso8601String()};
  factory AuditEntry.fromJson(Map<String, dynamic> json) => AuditEntry(
        id: json['id'] as String,
        action: AuditAction.values.byName(json['action'] as String),
        entityType: json['entityType'] as String,
        entityId: json['entityId'] as String,
        // سطر بصيغة غير معروفة (نسخة أقدم من التطبيق) ما لازم يفجّر
        // قراءة السجل كله — منرجّع حدث محايد بدل ما نرمي.
        event: AuditEvent.values.asNameMap()[json['event'] as String?] ?? AuditEvent.transactionUpdated,
        args: json['args'] == null ? const {} : Map<String, String>.from((json['args'] as Map).map((key, value) => MapEntry('$key', '$value'))),
        metadata: json['metadata'] == null ? null : Map<String, dynamic>.from(json['metadata'] as Map),
        createdAt: json['createdAt'] == null ? null : DateTime.tryParse(json['createdAt'] as String),
      );
}
