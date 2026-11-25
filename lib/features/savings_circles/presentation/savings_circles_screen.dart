import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/savings_circle.dart';
import 'savings_circle_controller.dart';
import '../../../l10n/app_localizations.dart';

/// قائمة الجمعيات — كل جمعية ببطاقة فيها التقدّم، الدور الحالي، ودوري.
class SavingsCirclesScreen extends ConsumerWidget {
  const SavingsCirclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final circles = ref.watch(savingsCircleControllerProvider);
    final active = circles.where((circle) => !circle.isFinished).toList();
    final finished = circles.where((circle) => circle.isFinished).toList();
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        title: Text(context.l10n.savingsCircles),
        actions: [TextButton.icon(onPressed: () => context.push('/circles/join'), icon: const Icon(Icons.qr_code_2_rounded, size: 18), label: Text(context.l10n.scJoinByCode))],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'circle-add',
        onPressed: () => context.push('/circles/new'),
        backgroundColor: AppTheme.brassOn(brightness),
        foregroundColor: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.l10n.scNewCircle),
      ),
      body: circles.isEmpty
          ? _EmptyState(onCreate: () => context.push('/circles/new'))
          : RefreshIndicator(
              onRefresh: () => ref.read(savingsCircleControllerProvider.notifier).syncRemote().catchError((_) {}),
              child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                for (final circle in active) _CircleCard(circle: circle),
                if (finished.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(context.l10n.scFinishedCircles, style: AppTheme.sectionStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                  const SizedBox(height: 10),
                  for (final circle in finished) _CircleCard(circle: circle),
                ],
              ],
            ),
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), shape: BoxShape.circle),
            child: Icon(Icons.diversity_3_rounded, size: 34, color: AppTheme.brassOn(brightness)),
          ),
          const SizedBox(height: 16),
          Text(context.l10n.scEmptyTitle, style: AppTheme.sectionStyle.copyWith(fontSize: 20)),
          const SizedBox(height: 6),
          Text(
            context.l10n.scEmptyBody,
            textAlign: TextAlign.center,
            style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness), height: 1.5),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(onPressed: onCreate, icon: const Icon(Icons.add_rounded), label: Text(context.l10n.scCreateCircle)),
        ]),
      ),
    );
  }
}

class _CircleCard extends StatelessWidget {
  const _CircleCard({required this.circle});
  final SavingsCircle circle;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final current = circle.currentRound;
    final completed = circle.payoutsDone.length;
    final myRound = circle.myRound;
    final brass = AppTheme.brassOn(brightness);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppTheme.cardBgOn(brightness),
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          onTap: () => context.push('/circles/${circle.id}'),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppTheme.radiusCard), border: Border.all(color: AppTheme.cardBorderOn(brightness))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 42, height: 42, decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.diversity_3_rounded, color: brass)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(child: Text(circle.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700))),
                      if (circle.isShared) Padding(padding: const EdgeInsetsDirectional.only(start: 6), child: Icon(Icons.cloud_done_outlined, size: 15, color: AppTheme.neutralOn(brightness))),
                    ]),
                    Text(context.l10n.scCardSubtitle(circle.members.length, formatMoney(circle.contribution), circleFrequencyLabel(context.l10n, circle.frequency)), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(formatMoney(circle.pot), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: brass, fontFeatures: const [FontFeature.tabularFigures()])),
                  Text(context.l10n.scPerRound, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness))),
                ]),
              ]),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                child: LinearProgressIndicator(value: circle.rounds == 0 ? 0 : completed / circle.rounds, minHeight: 6, color: brass, backgroundColor: AppTheme.proBgOn(brightness)),
              ),
              const SizedBox(height: 10),
              if (circle.isFinished)
                Text(context.l10n.scFinished(circle.rounds), style: AppTheme.labelStyle.copyWith(color: AppTheme.positiveOn(brightness), fontWeight: FontWeight.w600))
              else
                Row(children: [
                  Expanded(child: Text(context.l10n.scCurrentRound(current + 1, circle.rounds, circle.members[current].name, formatDate(circle.roundDate(current))), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 12.5))),
                  if (myRound != null && !circle.isRoundComplete(myRound))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppTheme.positiveBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                      child: Text(myRound == current ? context.l10n.scYourTurnNow : context.l10n.scYourTurnOn(formatDate(circle.roundDate(myRound))), style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.positiveOn(brightness))),
                    ),
                ]),
            ]),
          ),
        ),
      ),
    );
  }
}

String circleFrequencyLabel(AppLocalizations l10n, CircleFrequency frequency) => switch (frequency) {
  CircleFrequency.weekly => l10n.scWeekly,
  CircleFrequency.biweekly => l10n.scBiweekly,
  CircleFrequency.monthly => l10n.scMonthly,
};

/// اختصار للترجمات داخل هالملف.
extension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
