import 'audit_entry.dart';

abstract interface class AuditRepository {
  /// يسجّل فعلاً بسجل التدقيق. **لا يرمي أبداً بشكل يوقف العملية
  /// الأصلية** — تسجيل التدقيق مساعد، مش لازم لنجاح العملية المالية
  /// نفسها. المستدعي (controllers) بيتجاهل فشل هذا الاستدعاء عمداً.
  Future<void> record(AuditEntry entry);

  /// يحمّل كل سجلّات التدقيق، الأحدث أولاً.
  Future<List<AuditEntry>> loadHistory();
}
