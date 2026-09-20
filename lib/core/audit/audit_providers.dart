import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../entitlement/sync_policy.dart';
import '../settings/settings_controller.dart';
import '../supabase/supabase_client.dart';
import 'audit_repository.dart';
import 'local_audit_repository.dart';
import 'supabase_audit_repository.dart';

/// نفس شرط `peopleRepositoryProvider`/`financeRepositoryProvider`
/// بالضبط: مستخدم مسجّل، Supabase مهيّأ، وما فعّل «محلي فقط» يعني
/// سجل سحابي محمي بـRLS؛ غير هيك سجل محلي أضعف على الجهاز نفسه.
final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  final auth = ref.watch(authControllerProvider);
  final preferences = ref.watch(sharedPreferencesProvider);
  final cloudReady = ref.watch(supabaseEnabledProvider) && isSupabaseReady;
  final wantsCloud = ref.watch(syncPolicyProvider).mode == StorageMode.cloud;
  return auth.status == AuthStatus.authenticated && cloudReady && wantsCloud
      ? SupabaseAuditRepository(auth.user!.uid)
      : LocalAuditRepository(preferences);
});
