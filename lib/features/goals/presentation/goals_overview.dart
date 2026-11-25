import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/domain/finance_models.dart';
import '../domain/goal_contribution.dart';
import 'goal_detail_screen.dart' show goalIcon;

/// تبويب الأهداف: إجمالي المدّخر عبر كل الأهداف، وقائمة الأهداف بحلقة
/// تقدّم مصغّرة لكل هدف — الضغط بيفتح التفاصيل.
class GoalsOverview extends StatelessWidget {
  const GoalsOverview({super.key, required this.goals, required this.onAdd});
  final List<Goal> goals;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final saved = goals.fold<double>(0, (sum, goal) => sum + goal.currentAmount);
    final target = goals.fold<double>(0, (sum, goal) => sum + goal.targetAmount);
    final progress = target <= 0 ? 0.0 : (saved / target).clamp(0.0, 1.0);
    final sorted = [...goals]..sort((a, b) => (a.progress >= 1 ? 1 : 0).compareTo(b.progress >= 1 ? 1 : 0));
    final heroMuted = AppTheme.heroMutedOn(brightness);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.goalsTotalSaved, style: AppTheme.labelStyle.copyWith(color: heroMuted)),
          const SizedBox(height: 6),
          Text(formatMoney(saved), style: AppTheme.figureStyle.copyWith(fontSize: 30, color: AppTheme.heroOnSurfaceOn(brightness))),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusPill),
            child: LinearProgressIndicator(value: progress, minHeight: 7, color: AppTheme.brassOn(brightness), backgroundColor: heroMuted.withValues(alpha: .2)),
          ),
          const SizedBox(height: 8),
          Text(l10n.goalsPercentOf((progress * 100).round(), formatMoney(target)), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: heroMuted)),
        ]),
      ),
      const SizedBox(height: 18),
      if (goals.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(children: [
            Icon(Icons.flag_outlined, size: 40, color: AppTheme.textMutedOn(brightness)),
            const SizedBox(height: 10),
            Text(l10n.goalsEmptyTitle, style: AppTheme.sectionStyle),
            const SizedBox(height: 4),
            Text(l10n.goalsEmptyBody, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
          ]),
        )
      else ...[
        Text(l10n.goalsYours, style: AppTheme.sectionStyle),
        const SizedBox(height: 10),
        Material(
          color: AppTheme.cardBgOn(brightness),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard), side: BorderSide(color: AppTheme.cardBorderOn(brightness))),
          child: Column(children: [
            for (final (index, goal) in sorted.indexed) ...[
              if (index > 0) Divider(height: 1, indent: 72, color: AppTheme.cardBorderOn(brightness)),
              _GoalRow(goal: goal),
            ],
          ]),
        ),
      ],
      const SizedBox(height: 12),
      TextButton.icon(onPressed: onAdd, icon: const Icon(Icons.add_rounded), label: Text(l10n.addGoal)),
    ]);
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final complete = goal.progress >= 1;
    final color = complete ? AppTheme.positiveOn(brightness) : AppTheme.brassOn(brightness);
    final days = goalDaysLeft(goal);
    return InkWell(
      onTap: () => context.push('/goals/${goal.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          SizedBox(
            width: 46,
            height: 46,
            child: Stack(alignment: Alignment.center, children: [
              CircularProgressIndicator(value: goal.progress, strokeWidth: 3.5, color: color, backgroundColor: color.withValues(alpha: .14)),
              Icon(complete ? Icons.check_rounded : goalIcon(goal), size: 20, color: color),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(goal.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(l10n.goalsRowProgress(formatMoney(goal.currentAmount), formatMoney(goal.targetAmount)), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${(goal.progress * 100).round()}%', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: color)),
            Text(complete ? l10n.goalReachedShort : (days >= 0 ? l10n.goalDaysLeft(days) : l10n.goalOverdue), style: AppTheme.labelStyle.copyWith(fontSize: 11.5, color: AppTheme.textMutedOn(brightness))),
          ]),
          const SizedBox(width: 4),
          Icon(Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: AppTheme.textMutedOn(brightness)),
        ]),
      ),
    );
  }
}
