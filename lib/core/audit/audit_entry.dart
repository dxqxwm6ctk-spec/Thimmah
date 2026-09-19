/// نوع الفعل المسجَّل بسجل التدقيق.
enum AuditAction { created, updated, deleted, settled, reconciled }

/// سطر واحد بسجل التدقيق — **إضافة فقط**، ما بينكتب فوقه ولا بينمحى.
/// الحماية الفعلية من التلاعب بسياسات RLS (`007_audit_log.sql`)، مو
/// بمنطق التطبيق.
class AuditEntry {
  const AuditEntry({required this.id, required this.action, required this.entityType, required this.entityId, required this.summary, this.metadata, this.createdAt});
  final String id;
  final AuditAction action;

  /// نوع الكيان: 'person', 'debtTransaction', 'account', 'financeTransaction'...
  final String entityType;
  final String entityId;

  /// وصف مفهوم بالعربي — "تسوية حساب الكاش" لا "UPDATE finance_transactions".
  final String summary;

  /// تفاصيل إضافية اختيارية (مبلغ، اسم قديم/جديد...) — بلا بيانات حسّاسة
  /// زيادة عن اللزوم.
  final Map<String, dynamic>? metadata;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => {'id': id, 'action': action.name, 'entityType': entityType, 'entityId': entityId, 'summary': summary, 'metadata': metadata, 'createdAt': createdAt?.toIso8601String()};
  factory AuditEntry.fromJson(Map<String, dynamic> json) => AuditEntry(
        id: json['id'] as String,
        action: AuditAction.values.byName(json['action'] as String),
        entityType: json['entityType'] as String,
        entityId: json['entityId'] as String,
        summary: json['summary'] as String,
        metadata: json['metadata'] == null ? null : Map<String, dynamic>.from(json['metadata'] as Map),
        createdAt: json['createdAt'] == null ? null : DateTime.tryParse(json['createdAt'] as String),
      );
}
