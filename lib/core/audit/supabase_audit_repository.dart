import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase/supabase_client.dart';
import 'audit_entry.dart';
import 'audit_repository.dart';

class SupabaseAuditRepository implements AuditRepository {
  SupabaseAuditRepository(this.uid, {SupabaseClient? client}) : _client = client ?? supabaseClient;
  final String uid;
  final SupabaseClient _client;

  @override
  Future<void> record(AuditEntry entry) async {
    await _client.from('audit_log').insert({
      'id': entry.id,
      'user_id': uid,
      'action': entry.action.name,
      'entity_type': entry.entityType,
      'entity_id': entry.entityId,
      'event': entry.event.name,
      'args': entry.args,
      'metadata': entry.metadata,
    });
  }

  @override
  Future<List<AuditEntry>> loadHistory() async {
    final rows = await _client
        .from('audit_log')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(500);
    return rows.map((row) {
      final data = Map<String, dynamic>.from(row);
      return AuditEntry.fromJson({
        'id': data['id'],
        'action': data['action'],
        'entityType': data['entity_type'],
        'entityId': data['entity_id'],
        'event': data['event'],
        'args': data['args'],
        'metadata': data['metadata'],
        'createdAt': data['created_at'],
      });
    }).toList();
  }
}
