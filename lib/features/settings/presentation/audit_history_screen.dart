import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audit/audit_entry.dart';
import '../../../core/audit/audit_providers.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../core/audit/audit_summary.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart' show formatDate;

final auditHistoryProvider = FutureProvider.autoDispose<List<AuditEntry>>(
  (ref) => ref.watch(auditRepositoryProvider).loadHistory(),
);

class AuditHistoryScreen extends ConsumerWidget {
  const AuditHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(auditHistoryProvider);
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.auditHistory)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(auditHistoryProvider.future),
        child: history.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(children: [
            Padding(padding: const EdgeInsets.all(24), child: Text(userFacingError(error), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))),
          ]),
          data: (entries) => entries.isEmpty
              ? ListView(children: [
                  Padding(padding: const EdgeInsets.all(24), child: Text(l10n.auditHistoryEmpty, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))),
                ])
              : _groupedList(entries, brightness, l10n),
        ),
      ),
    );
  }

  /// تجميع السجل حسب اليوم — "اليوم" و"أمس" بتسمية خاصة، وبعدها تاريخ
  /// عادي لكل يوم أقدم، متل ما بالتقويم المالي.
  Widget _groupedList(List<AuditEntry> entries, Brightness brightness, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final groups = <String, List<AuditEntry>>{};
    final order = <String>[];
    for (final entry in entries) {
      final date = entry.createdAt;
      final label = date == null
          ? l10n.unknownDate
          : () {
              final day = DateTime(date.year, date.month, date.day);
              if (day == today) return l10n.today;
              if (day == yesterday) return l10n.yesterday;
              return formatDate(date);
            }();
      if (!groups.containsKey(label)) { groups[label] = []; order.add(label); }
      groups[label]!.add(entry);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        for (final label in order) ...[
          Padding(padding: const EdgeInsets.fromLTRB(4, 8, 4, 8), child: Text(label, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w700, color: AppTheme.textMutedOn(brightness)))),
          ...groups[label]!.map((entry) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(_iconFor(entry.action), color: _colorFor(entry.action, brightness)),
              title: Text(auditSummary(entry, l10n), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text(entry.createdAt == null ? '' : formatDate(entry.createdAt!), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
            ),
          )),
        ],
      ],
    );
  }

  IconData _iconFor(AuditAction action) => switch (action) {
        AuditAction.created => Icons.add_circle_outline,
        AuditAction.updated => Icons.edit_outlined,
        AuditAction.deleted => Icons.delete_outline_rounded,
        AuditAction.settled => Icons.check_circle_outline,
        AuditAction.reconciled => Icons.balance_outlined,
      };

  Color _colorFor(AuditAction action, Brightness brightness) => switch (action) {
        AuditAction.created => AppTheme.positiveOn(brightness),
        AuditAction.updated => AppTheme.neutralOn(brightness),
        AuditAction.deleted => AppTheme.negativeOn(brightness),
        AuditAction.settled => AppTheme.positiveOn(brightness),
        AuditAction.reconciled => AppTheme.brassOn(brightness),
      };
}
