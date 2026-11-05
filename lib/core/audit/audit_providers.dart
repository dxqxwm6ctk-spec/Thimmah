import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/settings_controller.dart';
import 'audit_repository.dart';
import 'local_audit_repository.dart';

/// الحفظ وسجل التدقيق محلي بالكامل حالياً على هذا الجهاز
final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  return LocalAuditRepository(preferences);
});
