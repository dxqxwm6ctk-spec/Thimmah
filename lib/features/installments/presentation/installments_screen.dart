import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/presentation/finance_visuals.dart';
import '../domain/installment.dart';
import 'installment_controller.dart';

/// بصري موحّد للقسط: أيقونة من الاسم/الجهة ولون ثابت حسب الجهة.
FinanceVisual installmentVisual(Installment item, Brightness brightness) {
  final key = item.provider.isNotEmpty ? item.provider : item.name;
  return financeTintFor(key, financeIconFor('${item.name} ${item.provider}', fallback: Icons.event_repeat_rounded), brightness);
}

String installmentDueLabel(AppLocalizations l10n, Installment item) {
  final days = item.daysUntilNext(DateTime.now());
  if (days == null) return l10n.instFinished;
  if (days < 0) return l10n.instOverdueDays(-days);
  if (days == 0) return l10n.subsDueToday;
  if (days <= 14) return l10n.subsDueInDays(days);
  return formatDate(item.nextDueDate!);
}

/// شاشة الأقساط: مجموع الشهري والمتبقّي، أقرب دفعة، وكل الأقساط.
class InstallmentsScreen extends ConsumerWidget {
  const InstallmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final items = ref.watch(installmentControllerProvider);
    final active = items.where((item) => !item.isFinished).toList()..sort((a, b) => a.nextDueDate!.compareTo(b.nextDueDate!));
    final finished = items.where((item) => item.isFinished).toList();
    final summary = summarizeInstallments(items);
    final heroText = AppTheme.heroOnSurfaceOn(brightness);
    final heroMuted = AppTheme.heroMutedOn(brightness);
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        title: Text(l10n.instTitle),
        actions: [IconButton(tooltip: l10n.instAdd, icon: const Icon(Icons.add_rounded), onPressed: () => context.push('/installments/new'))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.instMonthlyTotal, style: AppTheme.labelStyle.copyWith(color: heroMuted)),
              const SizedBox(height: 6),
              Text(formatMoney(summary.monthlyTotal), style: AppTheme.figureStyle.copyWith(fontSize: 32, color: heroText)),
              if (summary.nextDropAmount != null) ...[
                const SizedBox(height: 4),
                Text(l10n.instDropsTo(formatMoney(summary.nextDropAmount!), summary.nextDropMonths!), style: AppTheme.labelStyle.copyWith(fontSize: 12.5, color: heroMuted)),
              ],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: heroMuted.withValues(alpha: .14), borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
                child: Row(children: [
                  Expanded(child: _HeroStat(value: formatMoney(summary.remainingTotal), label: l10n.instRemaining)),
                  Container(width: 1, height: 30, color: heroMuted.withValues(alpha: .3)),
                  Expanded(child: _HeroStat(value: '${summary.activeCount}', label: l10n.instActive)),
                ]),
              ),
            ]),
          ),
          if (active.isNotEmpty) ...[
            const SizedBox(height: 16),
            _UpcomingCard(item: active.first),
          ],
          const SizedBox(height: 20),
          if (items.isEmpty)
            _EmptyState(onAdd: () => context.push('/installments/new'))
          else ...[
            if (active.isNotEmpty) ...[
              Text(l10n.instYours, style: AppTheme.sectionStyle),
              const SizedBox(height: 10),
              for (final item in active) _InstallmentCard(item: item),
            ],
            if (finished.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.instFinishedSection, style: AppTheme.sectionStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
              const SizedBox(height: 10),
              for (final item in finished) _InstallmentCard(item: item),
            ],
          ],
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Column(children: [
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: AppTheme.heroOnSurfaceOn(brightness), fontFeatures: const [FontFeature.tabularFigures()])),
      const SizedBox(height: 2),
      Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11.5, color: AppTheme.heroMutedOn(brightness))),
    ]);
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.item});
  final Installment item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final visual = installmentVisual(item, brightness);
    return Material(
      color: AppTheme.cardBgOn(brightness),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard), side: BorderSide(color: AppTheme.cardBorderOn(brightness))),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        onTap: () => context.push('/installments/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.instComingUp, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
            const SizedBox(height: 10),
            Row(children: [
              _IconTile(visual: visual, size: 36),
              const SizedBox(width: 10),
              Expanded(child: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600))),
              _DuePill(item: item),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _DuePill extends StatelessWidget {
  const _DuePill({required this.item});
  final Installment item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final days = item.daysUntilNext(DateTime.now());
    final urgent = days != null && days <= 3;
    final color = days != null && days < 0 ? AppTheme.negativeOn(brightness) : (urgent ? AppTheme.brassOn(brightness) : AppTheme.neutralOn(brightness));
    final background = days != null && days < 0 ? AppTheme.negativeBgOn(brightness) : (urgent ? AppTheme.proBgOn(brightness) : AppTheme.neutralBgOn(brightness));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
      child: Text(installmentDueLabel(l10n, item), style: AppTheme.labelStyle.copyWith(fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.visual, this.size = 44});
  final FinanceVisual visual;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: visual.background, borderRadius: BorderRadius.circular(size * .3)),
    child: Icon(visual.icon, color: visual.color, size: size * .5),
  );
}

class _InstallmentCard extends StatelessWidget {
  const _InstallmentCard({required this.item});
  final Installment item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final visual = installmentVisual(item, brightness);
    final subtitle = [if (item.provider.isNotEmpty) item.provider, l10n.instPaidOf(item.paidPayments, item.totalPayments)].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppTheme.cardBgOn(brightness),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard), side: BorderSide(color: AppTheme.cardBorderOn(brightness))),
        child: InkWell(
          onTap: () => context.push('/installments/${item.id}'),
          child: Container(
            // شريط جانبي بلون الجهة — نفس فكرة تمييز كل قسط بلونه.
            decoration: BoxDecoration(border: BorderDirectional(end: BorderSide(color: visual.color, width: 3))),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(children: [
              Row(children: [
                Opacity(opacity: item.isFinished ? .5 : 1, child: _IconTile(visual: visual)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(formatMoney(item.monthlyAmount), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
                  const SizedBox(height: 2),
                  Text(installmentDueLabel(l10n, item), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: item.isFinished ? AppTheme.positiveOn(brightness) : AppTheme.neutralOn(brightness))),
                ]),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                child: LinearProgressIndicator(value: item.progress, minHeight: 4, color: visual.color, backgroundColor: visual.background),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(children: [
        Container(width: 64, height: 64, decoration: BoxDecoration(color: AppTheme.neutralBgOn(brightness), shape: BoxShape.circle), child: Icon(Icons.event_repeat_rounded, size: 30, color: AppTheme.neutralOn(brightness))),
        const SizedBox(height: 14),
        Text(l10n.instEmptyTitle, style: AppTheme.sectionStyle),
        const SizedBox(height: 6),
        Text(l10n.instEmptyBody, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness), height: 1.5)),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add_rounded), label: Text(l10n.instAdd)),
      ]),
    );
  }
}
