import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/rent_models.dart';
import 'rent_controller.dart';
import 'rent_ui.dart';

/// إحصائيات الإيجار (T12) — دخل السنة شهراً بشهر (المحصّل والمتأخر)،
/// متوسط شهري، نسبة التحصيل، وملخّص صافٍ يجمع الدورين.
class RentStatsScreen extends ConsumerStatefulWidget {
  const RentStatsScreen({super.key});
  @override
  ConsumerState<RentStatsScreen> createState() => _RentStatsScreenState();
}

class _RentStatsScreenState extends ConsumerState<RentStatsScreen> {
  late int year = DateTime.now().year;

  AppLocalizations get l => AppLocalizations.of(context);

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final contracts = ref.watch(rentControllerProvider).valueOrNull ?? const <RentContract>[];
    final now = DateTime.now();
    final stats = RentYearStats.compute(contracts, year, now);
    final years = {for (final contract in contracts) for (final payment in contract.payments) payment.period.year}.toList()..sort();
    final maxValue = [for (var i = 0; i < 12; i++) stats.collectedByMonth[i] + stats.lateByMonth[i]].fold(0.0, (a, c) => a > c ? a : c);
    final lastMonth = year == now.year ? now.month : 12;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.rentStatsTitle, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
        actions: [
          PopupMenuButton<int>(
            initialValue: year,
            onSelected: (value) => setState(() => year = value),
            itemBuilder: (context) => [for (final item in years.isEmpty ? [year] : years) PopupMenuItem(value: item, child: Text('$item'))],
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Text('$year', style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: rentBrass(b)))),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(22, 4, 22, 40), children: [
        RentHero(padding: const EdgeInsets.all(20), children: [
          RentHeroLabel(l.rentIncomeThisYear),
          const SizedBox(height: 5),
          RentHeroAmount(rentAmount(stats.landlordIncome), size: 36),
          const SizedBox(height: 14),
          SizedBox(
            height: 96,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              for (var month = 0; month < lastMonth; month++) ...[
                if (month > 0) const SizedBox(width: 5),
                Expanded(child: _bar(b, stats, month, maxValue, highlight: year == now.year && month == now.month - 1)),
              ],
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            _legend(b, AppTheme.healthBadgeGreen, l.rentCollected),
            const SizedBox(width: 14),
            _legend(b, AppTheme.darkCardSalmon, l.rentFilterLate),
          ]),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _tile(b, l.rentMonthlyAverage, rentAmount(stats.monthlyAverage), null)),
          const SizedBox(width: 9),
          Expanded(child: _tile(b, l.rentCollectionRate, '${(stats.collectionRate * 100).round()}%', AppTheme.positiveOn(b))),
        ]),
        const SizedBox(height: 14),
        RentCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.rentSummary, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 11),
            _summaryRow(b, l.rentIncomeAsLandlord, '+${rentAmount(stats.landlordIncome)}', AppTheme.positiveOn(b)),
            _summaryRow(b, l.rentExpenseAsTenant, rentAmount(-stats.tenantExpense), AppTheme.negativeOn(b)),
            _summaryRow(b, l.rentCurrentlyLate, rentAmount(stats.currentlyLate), AppTheme.negativeOn(b)),
            const SizedBox(height: 6),
            Divider(height: 1, color: AppTheme.cardBorderOn(b)),
            const SizedBox(height: 11),
            Row(children: [
              Expanded(child: Text(l.rentNet, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600))),
              Text(rentAmount(stats.net), style: AppTheme.bodyStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _bar(Brightness b, RentYearStats stats, int month, double maxValue, {required bool highlight}) {
    final collected = stats.collectedByMonth[month];
    final late = stats.lateByMonth[month];
    final total = collected + late;
    final fraction = maxValue <= 0 ? 0.04 : (total / maxValue).clamp(0.04, 1.0);
    final muted = b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMuted;
    return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
      Expanded(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: fraction * 0.92,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: highlight || late > 0
                  ? Column(children: [
                      if (late > 0) Expanded(flex: (late * 100).round().clamp(1, 1 << 30), child: Container(color: AppTheme.darkCardSalmon)),
                      if (collected > 0) Expanded(flex: (collected * 100).round().clamp(1, 1 << 30), child: Container(color: AppTheme.healthBadgeGreen)),
                      if (total <= 0) Expanded(child: Container(color: AppTheme.healthBadgeGreen.withValues(alpha: .3))),
                    ])
                  : Container(color: b == Brightness.dark ? AppTheme.borderPill : AppTheme.textSecondary),
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(rentChartMonth(month + 1), style: AppTheme.labelStyle.copyWith(fontSize: 9, fontWeight: highlight ? FontWeight.w600 : FontWeight.w400, color: highlight ? AppTheme.healthBadgeGreen : muted)),
    ]);
  }

  Widget _legend(Brightness b, Color color, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 6),
    Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMuted)),
  ]);

  Widget _tile(Brightness b, String label, String value, Color? color) => RentCard(
    padding: const EdgeInsets.all(14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
      const SizedBox(height: 6),
      Text(value, style: rentFigure(18, color: color ?? AppTheme.textPrimaryOn(b))),
    ]),
  );

  Widget _summaryRow(Brightness b, String label, String value, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Row(children: [
      Expanded(child: Text(label, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: rentSecondaryText(b)))),
      Text(value, style: AppTheme.labelStyle.copyWith(color: color, fontFeatures: const [FontFeature.tabularFigures()])),
    ]),
  );
}
