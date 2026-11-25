import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/shared_debt.dart';
import 'shared_debt_controller.dart';

/// شاشة "الدَّيون المشتركة" — قائمة الدُّيون المشتركة المقبولة +
/// الدعوات الواردة المعلّقة. نقطة الدخول الوحيدة للميزة، تُفتح من
/// `/shared-debts`.
class SharedDebtsScreen extends ConsumerWidget {
  const SharedDebtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    final available = ref.watch(sharedDebtAvailableProvider);
    if (!available) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.sharedDebts)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.sharedDebtNeedsAuth,
              textAlign: TextAlign.center,
              style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMutedOn(brightness)),
            ),
          ),
        ),
      );
    }

    final state = ref.watch(sharedDebtControllerProvider);
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(title: Text(l10n.sharedDebts)),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.loadFailed, style: AppTheme.bodyStyle.copyWith(color: AppTheme.negativeOn(brightness))),
          ),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () => ref.read(sharedDebtControllerProvider.notifier).load(),
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 100), children: [
            if (data.pendingReceivedInvitations.isNotEmpty) ...[
              Text(l10n.incomingInvites, style: AppTheme.sectionStyle),
              const SizedBox(height: 10),
              ...data.pendingReceivedInvitations.map((invitation) => _InvitationCard(invitation: invitation)),
              const SizedBox(height: 20),
            ],
            Text(l10n.yourSharedDebts, style: AppTheme.sectionStyle),
            const SizedBox(height: 10),
            if (data.debts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    l10n.noSharedDebtsYet,
                    textAlign: TextAlign.center,
                    style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)),
                  ),
                ),
              ),
            ...data.debts.map((debt) => _SharedDebtCard(debt: debt, balance: data.balanceOf(debt))),
          ]),
        ),
      ),
    );
  }
}

class _InvitationCard extends ConsumerWidget {
  const _InvitationCard({required this.invitation});
  final SharedDebtInvitation invitation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(sharedDebtControllerProvider).valueOrNull;
    final debt = state?.debtOfInvitation(invitation);
    final inviterName = state?.inviterNameByInvitationId[invitation.id];
    return Card(
      color: AppTheme.proBgOn(brightness),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        side: BorderSide(color: AppTheme.proBorderOn(brightness)),
      ),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.mail_outline_rounded, size: 18, color: AppTheme.brassOn(brightness)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                inviterName == null || inviterName.isEmpty ? l10n.shareDebtInvite : l10n.inviteFrom(inviterName),
                style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ]),
          if (debt != null) ...[
            const SizedBox(height: 8),
            if (debt.description.isNotEmpty)
              Text(debt.description, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
            const SizedBox(height: 2),
            Text(
              formatMoney(debt.originalAmount),
              style: AppTheme.sectionStyle.copyWith(color: AppTheme.brassOn(brightness)),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            l10n.sharedDebtScopeNote,
            style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness)),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  await ref.read(sharedDebtControllerProvider.notifier).declineInvitation(invitation.id);
                },
                child: Text(l10n.decline),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () async {
                  try {
                    await ref.read(sharedDebtControllerProvider.notifier).acceptInvitation(invitation.id);
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.acceptInviteFailed)));
                    }
                  }
                },
                child: Text(l10n.accept),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _SharedDebtCard extends StatelessWidget {
  const _SharedDebtCard({required this.debt, required this.balance});
  final SharedDebt debt;
  final SharedDebtBalance balance;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    final statusColor = debt.isSettled
        ? AppTheme.textMutedOn(brightness)
        : debt.isPending
            ? AppTheme.brassOn(brightness)
            : AppTheme.positiveOn(brightness);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => context.push('/shared-debts/${debt.id}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: .16),
          child: Icon(Icons.group_outlined, color: statusColor),
        ),
        title: Text(
          debt.description.isEmpty ? formatMoney(debt.originalAmount) : debt.description,
          style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          debt.isPending
              ? l10n.awaitingInviteAcceptance
              : debt.isSettled
                  ? l10n.settled
                  : l10n.remainingAmount(formatMoney(balance.remaining)),
          style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)),
        ),
        trailing: Text(formatMoney(debt.originalAmount), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: statusColor)),
      ),
    );
  }
}
