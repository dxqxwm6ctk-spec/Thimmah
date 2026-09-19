import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../settings/settings_controller.dart';
import '../supabase/supabase_client.dart';
import 'audit_repository.dart';
import 'local_audit_repository.dart';
import 'supabase_audit_repository.dart';

/// نفس شرط `peopleRepositoryProvider`/`financeRepositoryProvider`
/// بالضبط: مستخدم مسجّل **و** Supabase مهيّأ يعني سجل سحابي محمي
/// بـRLS؛ غير هيك سجل محلي أضعف على الجهاز نفسه.
final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  final auth = ref.watch(authControllerProvider);
  final preferences = ref.watch(sharedPreferencesProvider);
  final cloudReady = ref.watch(supabaseEnabledProvider) && isSupabaseReady;
  return auth.status == AuthStatus.authenticated && cloudReady
      ? SupabaseAuditRepository(auth.user!.uid)
      : LocalAuditRepository(preferences);
});
