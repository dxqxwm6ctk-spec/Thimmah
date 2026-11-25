import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/presentation/finance_controller.dart';
import '../domain/installment.dart';
import 'installment_controller.dart';
import 'installments_screen.dart' show installmentVisual, installmentDueLabel;

class InstallmentDetailScreen extends ConsumerWidget {
  const InstallmentDetailScreen({super.key, required this.installmentId});
  final String installmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final item = ref.watch(installmentControllerProvider).where((entry) => entry.id == installmentId).firstOrNull;
    if (item == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.instNotFound)));
    final visual = installmentVisual(item, brightness);
    final heroText = AppTheme.heroOnSurfaceOn(brightness);
    final heroMuted = AppTheme.heroMutedOn(brightness);
    final next = item.nextDueDate;
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        actions: [
          IconButton(tooltip: l10n.scEdit, icon: const Icon(Icons.edit_outlined), onPressed: () => context.push('/installments/${item.id}/edit')),
          IconButton(tooltip: l10n.delete, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref, item)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
            child: Column(children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(color: visual.background, borderRadius: BorderRadius.circular(18)),
                child: Icon(visual.icon, size: 28, color: visual.color),
              ),
              const SizedBox(height: 12),
              Text(item.name, textAlign: TextAlign.center, style: AppTheme.sectionStyle.copyWith(color: heroText)),
              if (item.provider.isNotEmpty) Text(l10n.instPaidVia(item.provider), style: AppTheme.labelStyle.copyWith(color: heroMuted)),
              const SizedBox(height: 10),
              Text(formatMoney(item.monthlyAmount), style: AppTheme.figureStyle.copyWith(fontSize: 34, color: heroText)),
              Text(l10n.recurrenceMonthlyShort, style: AppTheme.labelStyle.copyWith(color: heroMuted)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: heroMuted.withValues(alpha: .16), borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                child: Text(next == null ? l10n.instAllPaid : l10n.instNextDue(installmentDueLabel(l10n, item)), style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: heroText)),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          _Card(
            child: Row(children: [
              Expanded(child: _Stat(label: l10n.instRemaining, value: formatMoney(item.remainingAmount))),
              Expanded(child: _Stat(label: l10n.instTotalCost, value: formatMoney(item.totalAmount))),
              Expanded(child: _Stat(label: l10n.instRemainingPayments, value: '${item.remainingPayments}')),
            ]),
          ),
          const SizedBox(height: 12),
          _Card(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(l10n.instPaidOf(item.paidPayments, item.totalPayments), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700))),
                Text('${(item.progress * 100).round()}%', style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w700, color: visual.color)),
              ]),
              const SizedBox(height: 4),
              Text(l10n.instExpectedEnd(formatDate(item.endDate)), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
              const SizedBox(height: 12),
              // نقطة لكل دفعة: المسدّدة معبّاة، الجاية بإطار، والباقي باهت.
              Wrap(spacing: 5, runSpacing: 5, children: [
                for (var index = 0; index < item.totalPayments; index++)
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index < item.paidPayments ? visual.color : visual.background,
                      border: index == item.paidPayments ? Border.all(color: visual.color, width: 2) : null,
                    ),
                  ),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          _Card(
            padding: EdgeInsets.zero,
            child: Column(children: [
              _DetailRow(label: l10n.instFirstPayment, value: formatDate(item.firstDueDate)),
              _DetailRow(label: l10n.instLastPayment, value: formatDate(item.endDate)),
              if (item.note.isNotEmpty) _DetailRow(label: l10n.scNotesOptional, value: item.note),
            ]),
          ),
          const SizedBox(height: 20),
          if (!item.isFinished)
            FilledButton.icon(
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text(l10n.instMarkPaid(item.paidPayments + 1)),
              onPressed: () => _markPaid(context, ref, item),
            ),
          if (item.paidPayments > 0)
            TextButton(onPressed: () => ref.read(installmentControllerProvider.notifier).undoLastPayment(item.id), child: Text(l10n.instUndoLast)),
        ],
      ),
    );
  }

  Future<void> _markPaid(BuildContext context, WidgetRef ref, Installment item) async {
    final l10n = AppLocalizations.of(context);
    final finance = ref.read(financeControllerProvider).valueOrNull;
    final accounts = finance?.accounts.where((account) => account.active).toList() ?? const [];
    String? accountId = accounts.where((account) => account.id == item.accountId).firstOrNull?.id ?? accounts.firstOrNull?.id;
    var record = accounts.isNotEmpty;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.instMarkPaid(item.paidPayments + 1)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            if (accounts.isNotEmpty) ...[
              SwitchListTile(contentPadding: EdgeInsets.zero, value: record, onChanged: (value) => setDialogState(() => record = value), title: Text(l10n.instRecordExpense(formatMoney(item.monthlyAmount)))),
              if (record && accounts.length > 1)
                DropdownButtonFormField<String>(
                  initialValue: accountId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.commonAccount),
                  items: [for (final account in accounts) DropdownMenuItem(value: account.id, child: Text(account.name))],
                  onChanged: (value) => setDialogState(() => accountId = value),
                ),
            ],
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.commonCancel)),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.scSave)),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(installmentControllerProvider.notifier).markNextPaid(item.id, accountId: record ? accountId : null);
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Installment item) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.instDeleteTitle),
        content: Text(l10n.instDeleteBody(item.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.commonCancel)),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: AppTheme.negativeOn(Theme.of(dialogContext).brightness)), onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(installmentControllerProvider.notifier).delete(item.id);
    if (context.mounted) context.pop();
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: AppTheme.cardBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard), border: Border.all(color: AppTheme.cardBorderOn(brightness))),
      child: child,
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Column(children: [
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
      const SizedBox(height: 2),
      Text(label, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(fontSize: 11.5, color: AppTheme.textMutedOn(brightness))),
    ]);
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Text(label, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        const SizedBox(width: 12),
        Expanded(child: Text(value, textAlign: TextAlign.end, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600))),
      ]),
    );
  }
}
