import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audit/audit_entry.dart';
import '../../../core/audit/audit_providers.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../shared/widgets/app_page.dart' show formatDate;

final auditHistoryProvider = FutureProvider.autoDispose<List<AuditEntry>>(
  (ref) => ref.watch(auditRepositoryProvider).loadHistory(),
);

class AuditHistoryScreen extends ConsumerWidget {
  const AuditHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(auditHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('سجل التدقيق')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(auditHistoryProvider.future),
        child: history.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(children: [
            Padding(padding: const EdgeInsets.all(24), child: Text(userFacingError(error))),
          ]),
          data: (entries) => entries.isEmpty
              ? ListView(children: const [
                  Padding(padding: EdgeInsets.all(24), child: Text('لا يوجد سجل تدقيق بعد — بيظهر هون كل تعديل على بياناتك.')),
                ])
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return Card(
                      child: ListTile(
                        leading: Icon(_iconFor(entry.action), color: _colorFor(entry.action)),
                        title: Text(entry.summary),
                        subtitle: Text(entry.createdAt == null ? '' : formatDate(entry.createdAt!)),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  IconData _iconFor(AuditAction action) => switch (action) {
        AuditAction.created => Icons.add_circle_outline,
        AuditAction.updated => Icons.edit_outlined,
        AuditAction.deleted => Icons.delete_outline_rounded,
        AuditAction.settled => Icons.check_circle_outline,
        AuditAction.reconciled => Icons.balance_outlined,
      };

  Color _colorFor(AuditAction action) => switch (action) {
        AuditAction.created => Colors.green,
        AuditAction.updated => Colors.blue,
        AuditAction.deleted => Colors.red,
        AuditAction.settled => Colors.teal,
        AuditAction.reconciled => Colors.orange,
      };
}
