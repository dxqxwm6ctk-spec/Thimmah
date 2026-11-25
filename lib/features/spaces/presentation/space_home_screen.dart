import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_pot_screen.dart';
import 'space_ui.dart';
import 'shared_space_controller.dart';

enum _SpaceTab { expenses, balances, activity }

/// صفحة المساحة الرئيسية (S4) — بطل الرصيد، تبويبات المصاريف/الأرصدة/
/// النشاط، وزر «مصروف» عائم. المساحات بوضع الصندوق تحوّل لـ`SpacePotScreen`.
class SpaceHomeScreen extends ConsumerStatefulWidget {
  const SpaceHomeScreen({super.key, required this.spaceId});
  final String spaceId;
  @override
  ConsumerState<SpaceHomeScreen> createState() => _SpaceHomeScreenState();
}

class _SpaceHomeScreenState extends ConsumerState<SpaceHomeScreen> {
  _SpaceTab tab = _SpaceTab.expenses;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == widget.spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceNotFound)));
    if (space.isPot) return SpacePotScreen(spaceId: space.id);

    final me = space.members.isEmpty ? null : space.members.first;
    final net = me == null ? 0.0 : space.netBalanceOf(me.id);
    final paidByMe = me == null ? 0.0 : space.activeExpenses.fold(0.0, (sum, item) => sum + item.payerAmount(me.id));
    final shareOfMe = me == null ? 0.0 : space.activeExpenses.fold(0.0, (sum, item) => sum + item.shareAmount(me.id));

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (space.kind == SpaceKind.flat) IconButton(tooltip: l.spaceRecurringBills, icon: const Icon(Icons.receipt_long_outlined), onPressed: () => context.push('/spaces/${space.id}/flat')),
          IconButton(tooltip: l.spaceStatistics, icon: const Icon(Icons.bar_chart_rounded), onPressed: () => context.push('/spaces/${space.id}/stats')),
          IconButton(tooltip: l.spaceSettings, icon: const Icon(Icons.settings_outlined), onPressed: () => context.push('/spaces/${space.id}/settings')),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/spaces/${space.id}/expense/new'),
        backgroundColor: AppTheme.brassOn(b),
        foregroundColor: b == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
        icon: const Icon(Icons.add_rounded),
        label: Text(l.spaceExpenseSingular, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(sharedSpaceControllerProvider.notifier).load(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 100),
          children: [
            _header(l, b, space),
            const SizedBox(height: 14),
            SpaceHero(radius: 22, children: [
              SpaceHeroLabel(l.spaceYourBalanceInSpace),
              const SizedBox(height: 8),
              Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text('${net >= 0 ? '+' : '−'}${spaceAmount(net.abs())}', style: spaceFigure(38, color: net >= 0 ? AppTheme.healthBadgeGreen : AppTheme.darkCardSalmon)))),
                const SizedBox(width: 7),
                Flexible(child: Text('$spaceCurrency ${net >= 0 ? l.spaceOwedToYouShort : l.spaceOwedByYouShort}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMuted))),
              ]),
              if (paidByMe > 0 || shareOfMe > 0) ...[
                const SizedBox(height: 4),
                Row(children: [
                  Flexible(child: Text(l.spaceYouPaidAmount(spaceAmount(paidByMe)), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMutedLight))),
                  const SizedBox(width: 16),
                  Flexible(child: Text(l.spaceYourShareAmount(spaceAmount(shareOfMe)), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMutedLight))),
                ]),
              ],
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: space.settlementPlan.isEmpty ? null : () => context.push('/spaces/${space.id}/settle'),
                    style: OutlinedButton.styleFrom(backgroundColor: AppTheme.paper, foregroundColor: AppTheme.ink, side: BorderSide.none, padding: const EdgeInsets.symmetric(vertical: 11)),
                    icon: const Icon(Icons.handshake_outlined, size: 18),
                    label: Text(l.spaceSettleUp, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _remindAll(context, space),
                    style: OutlinedButton.styleFrom(foregroundColor: AppTheme.paper, side: const BorderSide(color: AppTheme.textSecondary), padding: const EdgeInsets.symmetric(vertical: 11)),
                    icon: const Icon(Icons.notifications_none_rounded, size: 18),
                    label: Text(l.spaceRemindEveryone, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
            ]),
            const SizedBox(height: 13),
            SpaceChoicePills<_SpaceTab>(values: _SpaceTab.values, selected: tab, label: (value) => switch (value) { _SpaceTab.expenses => l.spaceExpenses, _SpaceTab.balances => l.spaceBalances, _SpaceTab.activity => l.spaceActivity }, onSelected: (value) => setState(() => tab = value)),
            const SizedBox(height: 13),
            switch (tab) {
              _SpaceTab.expenses => _expensesList(context, b, space),
              _SpaceTab.balances => _balancesList(b, space),
              _SpaceTab.activity => _activityList(b, space),
            },
          ],
        ),
      ),
    );
  }

  Widget _header(AppLocalizations l, Brightness b, Space space) {
    final rangeLabel = space.startDate == null
        ? null
        : (space.endDate != null && DateTime.now().isBefore(space.endDate!) && DateTime.now().isAfter(space.startDate!)
            ? l.spaceDayNumber(DateTime.now().difference(space.startDate!).inDays + 1)
            : '${spaceShortDate(space.startDate!)}${space.endDate == null ? '' : ' – ${spaceShortDate(space.endDate!)}'}');
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(space.name, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
          if (rangeLabel != null) Text(rangeLabel, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
        ]),
      ),
      SizedBox(
        height: 30,
        child: Stack(
          children: [
            for (final entry in space.activeMembers.take(3).toList().asMap().entries.toList().reversed)
              Padding(padding: EdgeInsetsDirectional.only(end: entry.key * 21.0), child: Container(width: 30, height: 30, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppTheme.screenBgOn(b), width: 2)), child: SpaceAvatar(entry.value, size: 30, showGuestBadge: false))),
            if (space.activeMembers.length > 3)
              Padding(
                padding: EdgeInsetsDirectional.only(end: 3 * 21.0),
                child: Container(width: 30, height: 30, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: spaceSoftFill(b), border: Border.all(color: AppTheme.screenBgOn(b), width: 2)), child: Text('+${space.activeMembers.length - 3}', style: AppTheme.labelStyle.copyWith(fontSize: 10, fontWeight: FontWeight.w600, color: spaceSecondaryText(b)))),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _expensesList(BuildContext context, Brightness b, Space space) {
    final l = AppLocalizations.of(context);
    final expenses = space.activeExpenses;
    if (expenses.isEmpty) return Padding(padding: const EdgeInsets.all(30), child: Center(child: Text(l.spaceNoExpensesYet, style: AppTheme.labelStyle.copyWith(color: spaceMutedText(b)))));
    final groups = <String, List<SpaceExpense>>{};
    for (final expense in expenses) {
      groups.putIfAbsent(_dayLabel(l, expense.date), () => []).add(expense);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final entry in groups.entries) ...[
        Padding(padding: const EdgeInsets.only(bottom: 7, top: 4), child: Text(entry.key, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: spaceMutedText(b)))),
        SpaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
          child: Column(children: [for (final (index, expense) in entry.value.indexed) _expenseRow(context, b, space, expense, divider: index < entry.value.length - 1)]),
        ),
        const SizedBox(height: 13),
      ],
    ]);
  }

  Widget _expenseRow(BuildContext context, Brightness b, Space space, SpaceExpense expense, {required bool divider}) {
    final l = AppLocalizations.of(context);
    final me = space.members.isEmpty ? null : space.members.first;
    final net = me == null ? 0.0 : expense.netFor(me.id);
    final payerNames = expense.payers.map((p) => space.memberById(p.memberId)?.name ?? '').where((n) => n.isNotEmpty).toList();
    final payerLine = expense.isGift
        ? l.spaceGiftPayerLine(payerNames.isEmpty ? '' : spaceFirstName(payerNames.first))
        : (payerNames.length == 1
            ? '${me != null && payerNames.first == me.name ? l.spaceYouPaidVerb : l.spacePersonPaidVerb(spaceFirstName(payerNames.first))} ${spaceAmount(expense.totalPaid)}'
            : l.spacePayersCountLine(payerNames.length, spaceAmount(expense.totalPaid)));
    return InkWell(
      onTap: () => context.push('/spaces/${space.id}/expense/${expense.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
        child: Row(children: [
          SpaceIconTile(icon: spaceExpenseCategoryIcon(expense.category), color: spaceKindColor(space.kind, b), background: spaceKindBg(space.kind, b), size: 40, iconSize: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(expense.title, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
              Text(payerLine, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
            ]),
          ),
          if (!expense.isGift && net.abs() >= 0.01)
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(net >= 0 ? l.spaceOwedToYouShort : l.spaceOwedByYouShort, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
              Text(spaceAmount(net.abs()), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: net >= 0 ? AppTheme.positiveOn(b) : AppTheme.negativeOn(b), fontFeatures: const [FontFeature.tabularFigures()])),
            ])
          else if (expense.isGift)
            Text(l.spaceNothing, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
        ]),
      ),
    );
  }

  Widget _balancesList(Brightness b, Space space) {
    final l = AppLocalizations.of(context);
    final balances = space.netBalances.entries.toList()..sort((a, c) => c.value.compareTo(a.value));
    return SpaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
      child: Column(children: [
        for (final (index, entry) in balances.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(border: index < balances.length - 1 ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
            child: Row(children: [
              if (space.memberById(entry.key) != null) SpaceAvatar(space.memberById(entry.key)!, size: 34, showGuestBadge: false),
              const SizedBox(width: 12),
              Expanded(child: Text(space.memberById(entry.key)?.name ?? '', style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w500))),
              Text(entry.value.abs() < 0.01 ? l.spaceEven : '${entry.value >= 0 ? '+' : '−'}${spaceAmount(entry.value.abs())}', style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: entry.value.abs() < 0.01 ? spaceMutedText(b) : (entry.value >= 0 ? AppTheme.positiveOn(b) : AppTheme.negativeOn(b)), fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          ),
      ]),
    );
  }

  Widget _activityList(Brightness b, Space space) {
    final l = AppLocalizations.of(context);
    final events = <({DateTime at, String text})>[
      for (final expense in space.activeExpenses) (at: expense.createdAt ?? expense.date, text: l.spaceActivityAdded(_actorName(l, space, expense), expense.title)),
      for (final settlement in space.settlements) (at: settlement.confirmedAt ?? DateTime.now(), text: l.spaceActivityConfirmedReceipt(space.memberById(settlement.toMemberId)?.name ?? '', space.memberById(settlement.fromMemberId)?.name ?? '')),
    ]..sort((a, c) => c.at.compareTo(a.at));
    if (events.isEmpty) return SpaceInfoNote.text(Icons.history_rounded, l.spaceNoActivityYet);
    return SpaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(children: [
        for (final (index, event) in events.take(20).toList().indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(border: index < events.length - 1 && index < 19 ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 8, height: 8, margin: const EdgeInsets.only(top: 7), decoration: BoxDecoration(color: spaceBrass(b), shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Expanded(child: Text(event.text, style: AppTheme.bodyStyle.copyWith(fontSize: 14))),
              Text(spaceShortDate(event.at), style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
            ]),
          ),
      ]),
    );
  }

  String _actorName(AppLocalizations l, Space space, SpaceExpense expense) {
    final firstPayer = expense.payers.firstOrNull;
    if (firstPayer == null) return '';
    final member = space.memberById(firstPayer.memberId);
    return member == null ? '' : (space.members.isNotEmpty && space.members.first.id == member.id ? l.rentYou : spaceFirstName(member.name));
  }

  String _dayLabel(AppLocalizations l, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return l.rentToday;
    if (diff == 1) return l.rentYesterday;
    return spaceDayMonth(date);
  }

  Future<void> _remindAll(BuildContext context, Space space) async {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).spaceReminderSentToAll)));
  }
}
