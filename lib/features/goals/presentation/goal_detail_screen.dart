import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/presentation/finance_controller.dart';
import '../../finance/presentation/finance_visuals.dart';
import '../domain/goal_contribution.dart';
import 'goal_controller.dart';

IconData goalIcon(Goal goal) => financeIconFor('${goal.name} ${goal.description}', fallback: Icons.flag_outlined);

/// تفاصيل هدف ادخار: حلقة التقدّم، إضافة/سحب، المطلوب شهرياً، ورسم الرصيد.
class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});
  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final goal = ref.watch(financeControllerProvider).valueOrNull?.goals.where((item) => item.id == goalId).firstOrNull;
    ref.watch(goalContributionsProvider);
    if (goal == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.goalNotFound)));
    final contributions = ref.read(goalContributionsProvider.notifier).forGoal(goal.id);
    final daysLeft = goalDaysLeft(goal);
    final complete = goal.progress >= 1;
    final accent = complete ? AppTheme.positiveOn(brightness) : AppTheme.brassOn(brightness);
    final heroText = AppTheme.heroOnSurfaceOn(brightness);
    final heroMuted = AppTheme.heroMutedOn(brightness);
    final behind = !complete && daysLeft > 0 && goal.requiredMonthly > 0;
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        title: Text(goal.name),
        actions: [
          IconButton(tooltip: l10n.scEdit, icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(context, ref, goal)),
          IconButton(tooltip: l10n.delete, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref, goal)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
            child: Column(children: [
              SizedBox(
                width: 112,
                height: 112,
                child: CustomPaint(
                  painter: _RingPainter(progress: goal.progress, color: accent, track: heroMuted.withValues(alpha: .22)),
                  child: Center(child: Icon(complete ? Icons.check_rounded : goalIcon(goal), size: 40, color: accent)),
                ),
              ),
              const SizedBox(height: 14),
              Text(formatMoney(goal.currentAmount), style: AppTheme.figureStyle.copyWith(fontSize: 32, color: heroText)),
              const SizedBox(height: 4),
              Text(
                daysLeft >= 0 ? l10n.goalOfWithDays(formatMoney(goal.targetAmount), daysLeft) : l10n.goalOfDeadlinePassed(formatMoney(goal.targetAmount)),
                style: AppTheme.labelStyle.copyWith(color: heroMuted),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface),
                    onPressed: () => _contribute(context, ref, goal, withdraw: false),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.goalAddMoney),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: heroText, side: BorderSide(color: heroMuted.withValues(alpha: .5))),
                    onPressed: goal.currentAmount <= 0 ? null : () => _contribute(context, ref, goal, withdraw: true),
                    icon: const Icon(Icons.south_rounded, size: 18),
                    label: Text(l10n.goalWithdraw),
                  ),
                ),
              ]),
              if (behind) ...[
                const SizedBox(height: 12),
                Text(l10n.goalNeedMonthly(formatMoney(goal.requiredMonthly)), textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: accent)),
              ],
              if (complete) ...[
                const SizedBox(height: 12),
                Text(l10n.goalReached, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w700, color: accent)),
              ],
            ]),
          ),
          const SizedBox(height: 20),
          Text(l10n.goalBalanceOverTime, style: AppTheme.sectionStyle),
          const SizedBox(height: 10),
          Container(
            height: 180,
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
            decoration: BoxDecoration(color: AppTheme.cardBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard), border: Border.all(color: AppTheme.cardBorderOn(brightness))),
            child: CustomPaint(painter: _StepChartPainter(points: goalBalanceHistory(goal, contributions), target: goal.targetAmount, color: accent, grid: AppTheme.cardBorderOn(brightness)), child: const SizedBox.expand()),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: Text(l10n.goalContributions, style: AppTheme.sectionStyle)),
            Text('${contributions.length}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
          ]),
          const SizedBox(height: 10),
          if (contributions.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: AppTheme.cardBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard), border: Border.all(color: AppTheme.cardBorderOn(brightness))),
              child: Text(l10n.goalNoContributions, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
            )
          else
            Material(
              color: AppTheme.cardBgOn(brightness),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard), side: BorderSide(color: AppTheme.cardBorderOn(brightness))),
              child: Column(children: [
                for (final (index, item) in contributions.indexed) ...[
                  if (index > 0) Divider(height: 1, indent: 60, color: AppTheme.cardBorderOn(brightness)),
                  ListTile(
                    leading: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: item.amount > 0 ? AppTheme.positiveBgOn(brightness) : AppTheme.negativeBgOn(brightness), shape: BoxShape.circle),
                      child: Icon(item.amount > 0 ? Icons.add_rounded : Icons.remove_rounded, size: 18, color: item.amount > 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness)),
                    ),
                    title: Text('${item.amount > 0 ? '+' : '−'}${formatMoney(item.amount.abs())}', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
                    subtitle: Text([formatDate(item.date), if (item.note.isNotEmpty) item.note].join(' · '), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
                  ),
                ],
              ]),
            ),
        ],
      ),
    );
  }

  Future<void> _contribute(BuildContext context, WidgetRef ref, Goal goal, {required bool withdraw}) async {
    final l10n = AppLocalizations.of(context);
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    final quick = [50.0, 100.0, 250.0, 500.0];
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(sheetContext).bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(withdraw ? l10n.goalWithdrawTitle(goal.name) : l10n.goalAddTitle(goal.name), style: AppTheme.sectionStyle),
            const SizedBox(height: 14),
            TextField(controller: amountController, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.pcAmount)),
            if (!withdraw) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, children: [
                for (final value in quick) ActionChip(label: Text(formatMoney(value)), onPressed: () => setSheetState(() => amountController.text = value.toStringAsFixed(0))),
                if (goal.requiredMonthly > 0) ActionChip(label: Text(l10n.goalMonthlyChip(formatMoney(goal.requiredMonthly))), onPressed: () => setSheetState(() => amountController.text = goal.requiredMonthly.toStringAsFixed(goal.requiredMonthly.truncateToDouble() == goal.requiredMonthly ? 0 : 2))),
              ]),
            ],
            const SizedBox(height: 12),
            TextField(controller: noteController, decoration: InputDecoration(labelText: l10n.scNotesOptional)),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => Navigator.pop(sheetContext, true), child: Text(withdraw ? l10n.goalWithdraw : l10n.goalAddMoney)),
          ]),
        ),
      ),
    );
    final amount = double.tryParse(amountController.text.trim().replaceAll(',', '.'));
    final note = noteController.text;
    amountController.dispose();
    noteController.dispose();
    if (result != true) return;
    if (amount == null || amount <= 0) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.pcInvalidAmount)));
      return;
    }
    try {
      await ref.read(goalContributionsProvider.notifier).contribute(goal, withdraw ? -amount : amount, note: note);
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error is FormatException ? error.message : userFacingError(error))));
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Goal goal) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController(text: goal.name);
    final target = TextEditingController(text: goal.targetAmount.toStringAsFixed(goal.targetAmount.truncateToDouble() == goal.targetAmount ? 0 : 2));
    var deadline = goal.deadline;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(sheetContext).bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l10n.goalEditTitle, style: AppTheme.sectionStyle),
            const SizedBox(height: 14),
            TextField(controller: name, decoration: InputDecoration(labelText: l10n.nameLabel)),
            const SizedBox(height: 12),
            TextField(controller: target, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.targetAmount)),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(context: sheetContext, initialDate: deadline, firstDate: DateTime(2015), lastDate: DateTime(2100));
                if (picked != null) setSheetState(() => deadline = picked);
              },
              child: InputDecorator(decoration: InputDecoration(labelText: l10n.goalDeadline, suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18)), child: Text(formatDate(deadline))),
            ),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => Navigator.pop(sheetContext, true), child: Text(l10n.save)),
          ]),
        ),
      ),
    );
    final newName = name.text.trim();
    final newTarget = double.tryParse(target.text.trim().replaceAll(',', '.'));
    name.dispose();
    target.dispose();
    if (saved != true) return;
    if (newName.isEmpty || newTarget == null || newTarget <= 0) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.goalSaveFailed)));
      return;
    }
    await ref.read(financeControllerProvider.notifier).updateGoal(Goal(id: goal.id, name: newName, targetAmount: newTarget, currentAmount: goal.currentAmount, deadline: deadline, description: goal.description));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Goal goal) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteGoalAction),
        content: Text(l10n.goalDeleteBody(goal.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.commonCancel)),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: AppTheme.negativeOn(Theme.of(dialogContext).brightness)), onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(financeControllerProvider.notifier).deleteGoal(goal.id);
    await ref.read(goalContributionsProvider.notifier).removeForGoal(goal.id);
    if (context.mounted) context.pop();
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color, required this.track});
  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    canvas.drawArc(arcRect, 0, math.pi * 2, false, Paint()..color = track..style = PaintingStyle.stroke..strokeWidth = stroke);
    if (progress > 0) {
      canvas.drawArc(arcRect, -math.pi / 2, math.pi * 2 * progress.clamp(0, 1), false, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = stroke..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress || old.color != color || old.track != track;
}

/// رسم درجات: الرصيد بيضل ثابت لحد الإضافة الجاية — أوضح من خط مائل
/// لمدّخرات بتنضاف على دفعات. خط متقطّع للهدف.
class _StepChartPainter extends CustomPainter {
  _StepChartPainter({required this.points, required this.target, required this.color, required this.grid});
  final List<GoalPoint> points;
  final double target;
  final Color color;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final start = points.first.date.millisecondsSinceEpoch.toDouble();
    final end = math.max(points.last.date.millisecondsSinceEpoch.toDouble(), start + 1);
    final maxValue = math.max(target, points.map((point) => point.balance).reduce(math.max)) * 1.08;
    if (maxValue <= 0) return;
    double x(DateTime date) => (date.millisecondsSinceEpoch - start) / (end - start) * size.width;
    double y(double value) => size.height - (value / maxValue) * size.height;

    final gridPaint = Paint()..color = grid..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final gy = size.height * i / 4;
      canvas.drawLine(Offset(0, gy), Offset(size.width, gy), gridPaint);
    }
    // خط الهدف المتقطّع.
    final targetY = y(target);
    final dash = Paint()..color = color.withValues(alpha: .45)..strokeWidth = 1.2;
    for (double dx = 0; dx < size.width; dx += 8) {
      canvas.drawLine(Offset(dx, targetY), Offset(math.min(dx + 4, size.width), targetY), dash);
    }

    final path = Path()..moveTo(x(points.first.date), y(points.first.balance));
    for (var i = 1; i < points.length; i++) {
      path.lineTo(x(points[i].date), y(points[i - 1].balance));
      path.lineTo(x(points[i].date), y(points[i].balance));
    }
    final fill = Path.from(path)
      ..lineTo(x(points.last.date), size.height)
      ..lineTo(x(points.first.date), size.height)
      ..close();
    canvas.drawPath(fill, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [color.withValues(alpha: .22), color.withValues(alpha: 0)]).createShader(Offset.zero & size));
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2.4..strokeJoin = StrokeJoin.round);
    canvas.drawCircle(Offset(x(points.last.date), y(points.last.balance)), 4.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _StepChartPainter old) => old.points != points || old.target != target || old.color != color;
}
