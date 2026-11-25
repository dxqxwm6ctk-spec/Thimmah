import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';
import 'shared_space_controller.dart';

/// تسوية المساحة (S8) — خطة التحويلات المبسّطة (`simplifyDebts`)، مع
/// تسجيل ما وصلك من أي تحويل موجَّه لك تحديداً. التحويلات اللي ما
/// تخصّك تظهر باهتة للشفافية بلا أي إجراء عليها.
class SpaceSettleScreen extends ConsumerStatefulWidget {
  const SpaceSettleScreen({super.key, required this.spaceId});
  final String spaceId;
  @override
  ConsumerState<SpaceSettleScreen> createState() => _SpaceSettleScreenState();
}

class _SpaceSettleScreenState extends ConsumerState<SpaceSettleScreen> {
  SettlementTransfer? selected;
  String method = 'CliQ';
  final amountController = TextEditingController();
  bool saving = false;

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == widget.spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceNotFound)));
    final me = space.members.isEmpty ? null : space.members.first;
    final plan = space.settlementPlan;
    final incomingToMe = me == null ? const <SettlementTransfer>[] : plan.where((item) => item.toMemberId == me.id).toList();
    final theoreticalCount = space.activeMembers.length > 1 ? space.activeMembers.length * (space.activeMembers.length - 1) ~/ 2 : 0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: Icon(spaceBackArrow(context)), onPressed: () => context.pop()),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.spaceSettleTitle(space.name), style: AppTheme.titleStyle.copyWith(fontSize: 20)),
          Text(l.spaceExpensesCountSubtitle(space.name, space.activeExpenses.length), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
        ]),
      ),
      body: plan.isEmpty
          ? Padding(padding: const EdgeInsets.all(28), child: Center(child: Text(l.spaceAllSettledNote, textAlign: TextAlign.center, style: AppTheme.bodyStyle.copyWith(color: spaceSecondaryText(b)))))
          : ListView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 30),
              children: [
                if (theoreticalCount > plan.length)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(color: AppTheme.positiveBgOn(b), borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      Icon(Icons.auto_awesome_rounded, size: 22, color: AppTheme.positiveOn(b)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.spaceTransfersInsteadOf(plan.length, theoreticalCount), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.positiveOn(b))),
                          Text(l.spaceSimplifiedDebtsNote, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.positiveOn(b))),
                        ]),
                      ),
                    ]),
                  ),
                const SizedBox(height: 14),
                SpaceCard(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                  child: Column(children: [for (final (index, transfer) in plan.indexed) _transferRow(b, space, me, transfer, divider: index < plan.length - 1)]),
                ),
                if (incomingToMe.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(l.spaceRecordReceivedFrom(spaceFirstName(space.memberById(selected?.fromMemberId ?? incomingToMe.first.fromMemberId)?.name ?? '')), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
                  const SizedBox(height: 8),
                  _confirmCard(context, b, space, incomingToMe),
                ],
                const SizedBox(height: 13),
                Text(l.spaceSettlementRecordsIncomeNote, style: AppTheme.labelStyle.copyWith(fontSize: 12, height: 1.7, color: spaceMutedText(b))),
              ],
            ),
    );
  }

  Widget _transferRow(Brightness b, Space space, SpaceMember? me, SettlementTransfer transfer, {required bool divider}) {
    final l = AppLocalizations.of(context);
    final involvesMe = me != null && (transfer.fromMemberId == me.id || transfer.toMemberId == me.id);
    final from = space.memberById(transfer.fromMemberId);
    final to = space.memberById(transfer.toMemberId);
    final color = involvesMe ? AppTheme.textPrimaryOn(b) : spaceMutedText(b);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
      child: Row(children: [
        SizedBox(width: 48, child: Text(me != null && from?.id == me.id ? l.rentYou : (from == null ? '' : spaceFirstName(from.name)), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: involvesMe ? FontWeight.w600 : FontWeight.w500, color: color))),
        Expanded(
          child: Row(children: [
            Expanded(child: Container(height: 1.5, color: involvesMe ? spacePillBorder(b) : spaceSoftFill(b))),
            const SizedBox(width: 6),
            Text(spaceAmount(transfer.amount), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: color, fontFeatures: const [FontFeature.tabularFigures()])),
            const SizedBox(width: 6),
            Expanded(child: Container(height: 1.5, color: involvesMe ? spacePillBorder(b) : spaceSoftFill(b))),
            const SizedBox(width: 6),
            Icon(spaceBackArrow(context), size: 16, color: involvesMe ? (b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive) : spaceSoftFill(b)),
          ]),
        ),
        SizedBox(width: 44, child: Text(me != null && to?.id == me.id ? l.rentYou : (to == null ? '' : spaceFirstName(to.name)), textAlign: TextAlign.end, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: involvesMe ? FontWeight.w600 : FontWeight.w500, color: color))),
        SizedBox(
          width: 46,
          child: me != null && to?.id == me.id
              ? TextButton(onPressed: () => setState(() { selected = transfer; amountController.text = transfer.amount.toStringAsFixed(2); }), child: Text(l.spaceRemindShort, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: spaceBrass(b))))
              : const SizedBox.shrink(),
        ),
      ]),
    );
  }

  Widget _confirmCard(BuildContext context, Brightness b, Space space, List<SettlementTransfer> incoming) {
    final l = AppLocalizations.of(context);
    final transfer = selected ?? incoming.first;
    if (amountController.text.isEmpty) amountController.text = transfer.amount.toStringAsFixed(2);
    final methods = ['CliQ', l.rentMethodCash, l.spaceMethodTransfer, l.spaceMethodPartial];
    return SpaceYourTurnCard(
      padding: const EdgeInsets.all(15),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (incoming.length > 1) ...[
          SpaceChoicePills<SettlementTransfer>(values: incoming, selected: transfer, label: (item) => spaceFirstName(space.memberById(item.fromMemberId)?.name ?? ''), onSelected: (item) => setState(() { selected = item; amountController.text = item.amount.toStringAsFixed(2); })),
          const SizedBox(height: 12),
        ],
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(
            child: TextField(controller: amountController, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: spaceFigure(28, color: AppTheme.positiveOn(b)), decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero)),
          ),
          Text(l.spaceFullAmount, style: AppTheme.labelStyle.copyWith(fontSize: 13, color: spaceMutedText(b))),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 6, children: [for (final option in methods) _methodPill(b, option)]),
        const SizedBox(height: 12),
        SpacePrimaryButton(label: l.spaceReceivedConfirm, height: 46, busy: saving, onPressed: () => _confirm(space, transfer)),
      ]),
    );
  }

  Widget _methodPill(Brightness b, String option) {
    final selectedMethod = method == option;
    return GestureDetector(
      onTap: () => setState(() => method = option),
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7), decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: selectedMethod ? AppTheme.ink : null, border: selectedMethod ? null : Border.all(color: spacePillBorder(b))), child: Text(option, style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: selectedMethod ? FontWeight.w600 : FontWeight.w400, color: selectedMethod ? AppTheme.paper : spaceSecondaryText(b)))),
    );
  }

  Future<void> _confirm(Space space, SettlementTransfer transfer) async {
    final amount = double.tryParse(amountController.text.trim().replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      showSpaceError(context, FormatException(AppLocalizations.of(context).spaceEnterValidAmount));
      return;
    }
    setState(() => saving = true);
    try {
      final controller = ref.read(spaceControllerProvider.notifier);
      await controller.confirmSettlement(spaceId: space.id, fromMemberId: transfer.fromMemberId, toMemberId: transfer.toMemberId, amount: amount, method: method);
      final fresh = controller.byId(space.id)!;
      if (fresh.isShared) await ref.read(sharedSpaceControllerProvider.notifier).confirmSettlement(local: fresh, fromMemberId: transfer.fromMemberId, toMemberId: transfer.toMemberId, amount: amount, method: method);
      if (mounted) setState(() { selected = null; amountController.clear(); });
    } catch (error) {
      if (mounted) showSpaceError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}
