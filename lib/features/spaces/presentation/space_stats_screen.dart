import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import 'space_controller.dart';
import 'space_ui.dart';

/// إحصائيات المساحة — نفس بيانات S11 لكن دائمة الظهور (لا مرتبطة
/// بإغلاق رحلة)، متاحة من زر `bar_chart` بصفحة المساحة الرئيسية.
class SpaceStatsScreen extends ConsumerWidget {
  const SpaceStatsScreen({super.key, required this.spaceId});
  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceNotFound)));
    final byCategory = space.spendByCategory.entries.toList()..sort((a, c) => c.value.compareTo(a.value));
    final perPerson = space.activeMembers.isEmpty ? 0.0 : space.totalSpent / space.activeMembers.length;
    final byMember = <String, double>{for (final member in space.activeMembers) member.id: space.activeExpenses.fold(0.0, (sum, e) => sum + e.payerAmount(member.id))};
    final maxByMember = byMember.values.fold(0.0, (a, c) => a > c ? a : c);

    return Scaffold(
      appBar: AppBar(leading: IconButton(icon: Icon(spaceBackArrow(context)), onPressed: () => context.pop()), title: Text(l.spaceStatisticsTitle(space.name), style: AppTheme.titleStyle.copyWith(fontSize: 18))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 30),
        children: [
          SpaceHero(children: [
            SpaceHeroLabel(l.spaceTotalExpenses),
            const SizedBox(height: 6),
            SpaceHeroAmount(spaceAmount(space.totalSpent), size: 36),
            const SpaceHeroDivider(),
            Row(children: [
              Expanded(child: Text(l.spacePerPersonAmount(spaceAmount(perPerson)), style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(b)))),
              Text(l.spaceExpensesCountShort(space.activeExpenses.length), style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(b))),
            ]),
          ]),
          const SizedBox(height: 14),
          if (byCategory.isNotEmpty) ...[
            Text(l.spaceByCategory, style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SpaceCard(
              padding: const EdgeInsets.all(15),
              child: Column(children: [for (final entry in byCategory) _barRow(b, spaceCategoryLabel(entry.key), entry.value, byCategory.first.value)]),
            ),
            const SizedBox(height: 14),
          ],
          Text(l.spaceByMember, style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SpaceCard(
            padding: const EdgeInsets.all(15),
            child: Column(children: [for (final member in space.activeMembers) _barRow(b, space.members.isNotEmpty && space.members.first.id == member.id ? l.rentYou : member.name, byMember[member.id] ?? 0, maxByMember)]),
          ),
        ],
      ),
    );
  }

  Widget _barRow(Brightness b, String label, double value, double max) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      SizedBox(width: 70, child: Text(label, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 13, color: spaceSecondaryText(b)))),
      Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(99), child: SizedBox(height: 8, child: LinearProgressIndicator(value: max <= 0 ? 0 : value / max, backgroundColor: spaceSoftFill(b), valueColor: AlwaysStoppedAnimation(spaceBrass(b)))))),
      const SizedBox(width: 10),
      SizedBox(width: 56, child: Text(spaceAmount(value), textAlign: TextAlign.end, style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]))),
    ]),
  );
}
