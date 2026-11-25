import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';

const _categoryColors = {
  ExpenseCategory.stay: AppTheme.neutral,
  ExpenseCategory.food: AppTheme.brassLink,
  ExpenseCategory.activities: AppTheme.positive,
  ExpenseCategory.transport: AppTheme.mutedFigureOnLight,
  ExpenseCategory.groceries: AppTheme.negative,
  ExpenseCategory.utilities: AppTheme.neutral,
  ExpenseCategory.other: AppTheme.textMuted,
};

/// إغلاق الرحلة (S11) — جملة عنوان واحدة، شريط فئات، حقيقتان، تأكيد
/// تسوية، ثم أرشفة. لحظة ختامية للمساحات محدودة المدة (رحلة عادةً).
class SpaceSummaryScreen extends ConsumerWidget {
  const SpaceSummaryScreen({super.key, required this.spaceId});
  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceNotFound)));
    final days = space.startDate == null || space.endDate == null ? null : space.endDate!.difference(space.startDate!).inDays + 1;
    final perPerson = space.activeMembers.isEmpty ? 0.0 : space.totalSpent / space.activeMembers.length;
    final diffFromBudget = space.budget == null ? null : space.budget! - space.totalSpent;
    final byCategory = space.spendByCategory.entries.toList()..sort((a, c) => c.value.compareTo(a.value));
    final topPayer = space.topPayer;
    final mostExpensiveDay = space.mostExpensiveDay;
    final isSettled = space.isFullySettled;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.pop()),
        actions: [IconButton(tooltip: l.spaceShare, icon: const Icon(Icons.ios_share_rounded), onPressed: () => _sharePdf(context, space, days, perPerson, byCategory))],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(space.archived ? '${l.spaceTripEnded}${days == null ? '' : ' · ${l.spaceDaysCount(days)}'}' : l.spaceSummaryTitle, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: spaceBrass(b))),
                  const SizedBox(height: 4),
                  Text(l.spaceCostTotal(space.name, spaceAmount(space.totalSpent), spaceCurrency), style: AppTheme.titleStyle.copyWith(fontSize: 26)),
                  const SizedBox(height: 4),
                  Text([if (diffFromBudget != null) (diffFromBudget >= 0 ? l.spaceUnderBudgetBy(spaceAmount(diffFromBudget)) : l.spaceOverBudgetBy(spaceAmount(-diffFromBudget))), l.spacePerPersonAmount(spaceAmount(perPerson))].join(' · '), style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: spaceSecondaryText(b))),
                ]),
                const SizedBox(height: 15),
                if (byCategory.isNotEmpty)
                  SpaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: SizedBox(
                          height: 14,
                          child: Row(children: [for (final entry in byCategory) Expanded(flex: (entry.value * 1000).round().clamp(1, 1 << 30), child: Container(color: _categoryColors[entry.key] ?? AppTheme.textMuted))]),
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 4.2,
                        mainAxisSpacing: 9,
                        crossAxisSpacing: 14,
                        children: [for (final entry in byCategory) Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: _categoryColors[entry.key] ?? AppTheme.textMuted, borderRadius: BorderRadius.circular(2))), const SizedBox(width: 7), Expanded(child: Text(spaceCategoryLabel(entry.key), style: AppTheme.bodyStyle.copyWith(fontSize: 13))), Text(spaceAmount(entry.value), style: AppTheme.bodyStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]))])],
                      ),
                    ]),
                  ),
                const SizedBox(height: 9),
                Row(children: [
                  if (topPayer != null) Expanded(child: _factCard(b, l.spaceTopPayer, space.members.isNotEmpty && space.members.first.id == topPayer.id ? l.rentYou : topPayer.name, spaceAmount(space.activeExpenses.fold(0.0, (sum, e) => sum + e.payerAmount(topPayer.id))))),
                  if (topPayer != null && mostExpensiveDay != null) const SizedBox(width: 9),
                  if (mostExpensiveDay != null) Expanded(child: _factCard(b, l.spaceMostExpensiveDay, spaceDayMonth(mostExpensiveDay.day), spaceAmount(mostExpensiveDay.amount))),
                ]),
                const SizedBox(height: 9),
                if (isSettled)
                  Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), decoration: BoxDecoration(color: AppTheme.positiveBgOn(b), borderRadius: BorderRadius.circular(16)), child: Row(children: [Icon(Icons.task_alt_rounded, size: 22, color: AppTheme.positiveOn(b)), const SizedBox(width: 12), Expanded(child: Text(l.spaceAllSettledAmongEveryone, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.positiveOn(b))))]))
                else
                  Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), decoration: BoxDecoration(color: AppTheme.proBgOn(b), borderRadius: BorderRadius.circular(16)), child: Row(children: [Icon(Icons.hourglass_top_rounded, size: 22, color: spaceBrass(b)), const SizedBox(width: 12), Expanded(child: Text(l.spaceStillUnsettled, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: spaceBrass(b))))])),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
            child: Column(children: [
              SpacePrimaryButton(label: space.archived ? l.spaceUnarchive : l.spaceArchiveSpace, onPressed: () => _toggleArchive(context, ref, space)),
              const SizedBox(height: 6),
              TextButton(onPressed: () => _sharePdf(context, space, days, perPerson, byCategory), child: Text(l.spaceShareSummaryAsPdf)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _factCard(Brightness b, String label, String value, String sub) => SpaceCard(
    padding: const EdgeInsets.all(14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
      const SizedBox(height: 3),
      Text(value, style: AppTheme.bodyStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
      Text(sub, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b), fontFeatures: const [FontFeature.tabularFigures()])),
    ]),
  );

  Future<void> _toggleArchive(BuildContext context, WidgetRef ref, Space space) async {
    final controller = ref.read(spaceControllerProvider.notifier);
    if (space.archived) {
      await controller.unarchiveSpace(space.id);
    } else {
      await controller.archiveSpace(space.id);
    }
    if (context.mounted) context.pop();
  }

  Future<void> _sharePdf(BuildContext context, Space space, int? days, double perPerson, List<MapEntry<ExpenseCategory, double>> byCategory) async {
    try {
      final l = AppLocalizations.of(context);
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final naskh = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf'));
      final base = rtl ? naskh : pw.Font.helvetica();
      final doc = pw.Document();
      doc.addPage(pw.Page(
        theme: pw.ThemeData.withFont(base: base, bold: rtl ? naskh : pw.Font.helveticaBold(), fontFallback: [rtl ? pw.Font.helvetica() : naskh]),
        textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          pw.Text(space.name, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text('${spaceAmount(space.totalSpent)} $spaceCurrency${days == null ? '' : ' · ${l.spaceDaysCount(days)}'}', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
          pw.Divider(),
          for (final entry in byCategory)
            pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 3), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text(spaceCategoryLabel(entry.key), style: const pw.TextStyle(fontSize: 11)), pw.Text(spaceAmount(entry.value), style: const pw.TextStyle(fontSize: 11))])),
          pw.Divider(),
          for (final member in space.activeMembers)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 3),
              child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text(member.name, style: const pw.TextStyle(fontSize: 11)),
                pw.Text(spaceAmount(space.netBalanceOf(member.id).abs()), style: const pw.TextStyle(fontSize: 11)),
              ]),
            ),
        ]),
      ));
      final bytes = await doc.save();
      await Share.shareXFiles([XFile.fromData(bytes, name: '${space.name}.pdf', mimeType: 'application/pdf')]);
    } catch (error) {
      if (context.mounted) showSpaceError(context, error);
    }
  }
}
