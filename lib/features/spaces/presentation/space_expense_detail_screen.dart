import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';

/// تفاصيل مصروف — من يدفع وحصّة كل عضو، مع إمكانية الحذف.
class SpaceExpenseDetailScreen extends ConsumerWidget {
  const SpaceExpenseDetailScreen({super.key, required this.spaceId, required this.expenseId});
  final String spaceId;
  final String expenseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == spaceId).firstOrNull;
    final expense = space?.expenses.where((item) => item.id == expenseId).firstOrNull;
    if (space == null || expense == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceExpenseNotFound)));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: Icon(spaceBackArrow(context)), onPressed: () => context.pop()),
        actions: [IconButton(tooltip: l.rentDelete, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _confirmDelete(context, ref, space, expense))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 30),
        children: [
          Row(children: [
            SpaceIconTile(icon: spaceExpenseCategoryIcon(expense.category), color: spaceKindColor(space.kind, b), background: spaceKindBg(space.kind, b), size: 52, radius: 15, iconSize: 26),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(expense.title, style: AppTheme.titleStyle.copyWith(fontSize: 20)),
                Text('${spaceCategoryLabel(expense.category)} · ${spaceDayMonth(expense.date)}', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
              ]),
            ),
            Text(spaceAmount(expense.amount), style: spaceFigure(20)),
          ]),
          const SizedBox(height: 16),
          Text(l.spaceWhoPaid, style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          SpaceCard(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2), child: Column(children: [for (final (index, payer) in expense.payers.indexed) _memberAmountRow(context, b, space, payer.memberId, payer.amount, divider: index < expense.payers.length - 1)])),
          if (!expense.isGift) ...[
            const SizedBox(height: 16),
            Text(l.spaceShares, style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            SpaceCard(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2), child: Column(children: [for (final (index, share) in expense.shares.indexed) _memberAmountRow(context, b, space, share.memberId, share.amount, divider: index < expense.shares.length - 1)])),
          ],
          if (expense.isGift) ...[const SizedBox(height: 16), SpaceInfoNote.text(Icons.redeem_rounded, l.spaceGiftNoDebtNote)],
        ],
      ),
    );
  }

  Widget _memberAmountRow(BuildContext context, Brightness b, Space space, String memberId, double amount, {required bool divider}) {
    final member = space.memberById(memberId);
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
      child: Row(children: [
        if (member != null) SpaceAvatar(member, size: 32, showGuestBadge: false),
        const SizedBox(width: 12),
        Expanded(child: Text(member == null ? '' : (space.members.isNotEmpty && space.members.first.id == member.id ? l.rentYou : member.name), style: AppTheme.bodyStyle.copyWith(fontSize: 14))),
        Text(spaceAmount(amount), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Space space, SpaceExpense expense) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.spaceDeleteExpenseTitle),
        content: Text(l.spaceDeleteExpenseBody),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)), TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.rentDelete))],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(spaceControllerProvider.notifier).deleteExpense(space.id, expense.id);
      if (context.mounted) context.pop();
    } catch (error) {
      if (context.mounted) showSpaceError(context, error);
    }
  }
}
