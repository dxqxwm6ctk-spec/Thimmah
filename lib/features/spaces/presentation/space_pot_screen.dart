import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';
import 'shared_space_controller.dart';

/// صندوق مشترك (S10) — الكل يساهم برصيد واحد، والمصاريف تُسحب منه
/// مباشرة. لا تقسيم فردي هون: السحب مصروف "هدية" ضمنياً (الكل ساهم
/// أصلاً بالإيداع)، فلا ذمّة فردية تُنشأ عنه.
class SpacePotScreen extends ConsumerWidget {
  const SpacePotScreen({super.key, required this.spaceId});
  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceNotFound)));
    final now = DateTime.now();
    final spentThisMonth = space.potSpentInMonth(now);
    final budget = space.budget;
    final fraction = budget == null || budget <= 0 ? 0.0 : (spentThisMonth / budget).clamp(0.0, 1.0);
    final dailyBurn = spentThisMonth <= 0 || now.day <= 0 ? 0.0 : spentThisMonth / now.day;
    final runwayDays = dailyBurn <= 0 ? null : (space.potBalance / dailyBurn).floor();
    final recentEntries = [...space.potEntries]..sort((a, c) => (c.date ?? DateTime.now()).compareTo(a.date ?? DateTime.now()));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: Icon(spaceBackArrow(context)), onPressed: () => context.pop()),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(space.name, style: AppTheme.titleStyle.copyWith(fontSize: 20)),
          Text(l.spacePotSubtitle(space.activeMembers.length), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
        ]),
        actions: [IconButton(tooltip: l.spaceSettings, icon: const Icon(Icons.settings_outlined), onPressed: () => context.push('/spaces/$spaceId/settings'))],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(sharedSpaceControllerProvider.notifier).load(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 30),
          children: [
            SpaceHero(children: [
              SpaceHeroLabel(l.spaceInThePot),
              const SizedBox(height: 8),
              SpaceHeroAmount(spaceAmount(space.potBalance), size: 40),
              if (budget != null) ...[
                const SizedBox(height: 10),
                ClipRRect(borderRadius: BorderRadius.circular(99), child: SizedBox(height: 6, child: LinearProgressIndicator(value: fraction, backgroundColor: const Color(0xFF3A342C), valueColor: const AlwaysStoppedAnimation(AppTheme.dashedPillBorder)))),
                const SizedBox(height: 8),
                Text('${l.spaceSpentOfBudgetThisMonth(spaceAmount(spentThisMonth), spaceAmount(budget))}${runwayDays == null ? '' : ' · ${l.spaceRunwayDays(runwayDays)}'}', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMutedLight)),
              ],
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: () => _potEntrySheet(context, ref, space, PotEntryType.deposit), style: OutlinedButton.styleFrom(backgroundColor: AppTheme.paper, foregroundColor: AppTheme.ink, side: BorderSide.none, padding: const EdgeInsets.symmetric(vertical: 11)), icon: const Icon(Icons.add_rounded, size: 18), label: Text(l.spaceDeposit, style: const TextStyle(fontWeight: FontWeight.w600)))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton.icon(onPressed: () => _potEntrySheet(context, ref, space, PotEntryType.withdrawal), style: OutlinedButton.styleFrom(foregroundColor: AppTheme.paper, side: const BorderSide(color: AppTheme.textSecondary), padding: const EdgeInsets.symmetric(vertical: 11)), icon: const Icon(Icons.remove_rounded, size: 18), label: Text(l.spaceWithdrawal, style: const TextStyle(fontWeight: FontWeight.w600)))),
              ]),
            ]),
            const SizedBox(height: 16),
            Text(l.spaceMonthContributions, style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            SpaceCard(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2), child: Column(children: [for (final (index, member) in space.activeMembers.indexed) _contributionRow(context, ref, b, space, member, now, divider: index < space.activeMembers.length - 1)])),
            const SizedBox(height: 16),
            Text(l.spaceLastSpent, style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            if (recentEntries.where((e) => e.type == PotEntryType.withdrawal).isEmpty)
              SpaceInfoNote.text(Icons.receipt_outlined, l.spaceNoPotSpendingYet)
            else
              SpaceCard(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
                child: Column(children: [
                  for (final (index, entry) in recentEntries.where((e) => e.type == PotEntryType.withdrawal).take(10).toList().indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(border: index < 9 ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
                      child: Row(children: [
                        Icon(Icons.local_grocery_store_rounded, size: 20, color: spaceBrass(b)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(entry.note.isEmpty ? space.name : entry.note, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
                            Text('${space.members.isNotEmpty && space.members.first.id == entry.memberId ? l.rentYou : spaceFirstName(space.memberById(entry.memberId)?.name ?? '')} · ${entry.date == null ? '' : _dayLabel(l, entry.date!)}', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
                          ]),
                        ),
                        Text('−${spaceAmount(entry.amount)}', style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.negativeOn(b), fontFeatures: const [FontFeature.tabularFigures()])),
                      ]),
                    ),
                ]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _contributionRow(BuildContext context, WidgetRef ref, Brightness b, Space space, SpaceMember member, DateTime now, {required bool divider}) {
    final l = AppLocalizations.of(context);
    final contributed = space.memberContributionInMonth(member.id, now);
    final target = member.potTargetAmount;
    final done = target == null ? contributed > 0 : contributed >= target;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
      child: Row(children: [
        SpaceAvatar(member, size: 34, showGuestBadge: false),
        const SizedBox(width: 12),
        Expanded(
          child: target != null
              ? Text.rich(TextSpan(children: [TextSpan(text: space.members.isNotEmpty && space.members.first.id == member.id ? l.rentYou : member.name), TextSpan(text: ' ${l.spacePersonalExpenseSuffix}', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b)))]), style: AppTheme.bodyStyle.copyWith(fontSize: 14))
              : Text(space.members.isNotEmpty && space.members.first.id == member.id ? l.rentYou : member.name, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
        ),
        Text(target != null ? '${spaceAmount(contributed)} / ${spaceAmount(target)}' : spaceAmount(contributed), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: done ? null : spaceMutedText(b), fontFeatures: const [FontFeature.tabularFigures()])),
        const SizedBox(width: 8),
        done
            ? Icon(Icons.check_circle_rounded, size: 20, color: AppTheme.positiveOn(b))
            : TextButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.spaceReminderSentTo(spaceFirstName(member.name))))), child: Text(l.spaceRemindShort, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: spaceBrass(b)))),
      ]),
    );
  }

  String _dayLabel(AppLocalizations l, DateTime date) {
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
    if (diff == 0) return l.rentToday;
    if (diff == 1) return l.rentYesterday;
    return spaceDayMonth(date);
  }

  Future<void> _potEntrySheet(BuildContext context, WidgetRef ref, Space space, PotEntryType type) async {
    final l = AppLocalizations.of(context);
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    var memberId = space.members.isEmpty ? null : space.members.first.id;
    var saving = false;

    await showSpaceSheet<void>(
      context,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SpaceSheetHeader(title: type == PotEntryType.deposit ? l.spaceDepositToPot : l.spaceWithdrawalFromPot),
          const SizedBox(height: 14),
          SpaceFieldLabel(l.spaceAmount),
          SpaceAmountField(controller: amountController, autofocus: true, color: type == PotEntryType.deposit ? AppTheme.positiveOn(Theme.of(context).brightness) : AppTheme.negativeOn(Theme.of(context).brightness)),
          const SizedBox(height: 13),
          if (type == PotEntryType.deposit) ...[
            SpaceFieldLabel(l.spaceWhoContributed),
            SpaceChoicePills<String>(values: space.activeMembers.map((m) => m.id).toList(), selected: memberId, label: (id) => space.members.isNotEmpty && space.members.first.id == id ? l.rentYou : spaceFirstName(space.memberById(id)?.name ?? ''), onSelected: (id) => setSheetState(() => memberId = id)),
            const SizedBox(height: 13),
          ],
          SpaceFieldLabel(l.spaceNote, optional: true),
          TextField(controller: noteController, decoration: InputDecoration(hintText: type == PotEntryType.deposit ? l.spaceMonthContributionHint : l.spacePotSpendingHint)),
          const SizedBox(height: 16),
          SpacePrimaryButton(
            label: type == PotEntryType.deposit ? l.spaceDeposit : l.spaceWithdrawal,
            busy: saving,
            onPressed: () async {
              final amount = double.tryParse(amountController.text.trim().replaceAll(',', '.'));
              if (amount == null || amount <= 0 || memberId == null) return;
              setSheetState(() => saving = true);
              try {
                await ref.read(spaceControllerProvider.notifier).addPotEntry(spaceId: space.id, memberId: memberId!, type: type, amount: amount, note: noteController.text.trim());
                if (sheetContext.mounted) Navigator.pop(sheetContext);
              } catch (error) {
                if (context.mounted) showSpaceError(context, error);
                setSheetState(() => saving = false);
              }
            },
          ),
        ]),
      ),
    );
  }
}
