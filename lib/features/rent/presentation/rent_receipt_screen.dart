import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/rent_models.dart';
import 'rent_controller.dart';
import 'rent_ui.dart';

/// إيصال استلام إيجار (T8) — يظهر مباشرة بعد تسجيل الدفعة، ومن أي صف
/// مدفوع بجدول الدفعات. يُحفظ PDF أو يُشارك.
class RentReceiptScreen extends ConsumerWidget {
  const RentReceiptScreen({super.key, required this.contractId, required this.paymentId, this.fresh = false});
  final String contractId;
  final String paymentId;
  final bool fresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final contract = ref.watch(rentControllerProvider).valueOrNull?.where((item) => item.id == contractId).firstOrNull;
    final payment = contract?.payments.where((item) => item.id == paymentId).firstOrNull;
    if (contract == null || payment == null || payment.paidAt == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.rentReceiptNotFound)));
    final me = ref.watch(authControllerProvider).user?.displayName ?? '';
    final receipt = _ReceiptData.from(l, contract, payment, me);

    return Scaffold(
      appBar: AppBar(leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(context).maybePop())),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(22, 4, 22, 20), children: [
              Row(children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: payment.awaitingConfirmation ? AppTheme.proBgOn(b) : AppTheme.positiveBgOn(b), shape: BoxShape.circle),
                  child: Icon(payment.awaitingConfirmation ? Icons.hourglass_top_rounded : Icons.check_rounded, size: 26, color: payment.awaitingConfirmation ? rentBrass(b) : AppTheme.positiveOn(b)),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(payment.awaitingConfirmation ? l.rentAwaitingLandlordConfirmation : (fresh ? l.rentPaidDone : l.rentReceiptFor(rentMonthName(payment.period))), style: AppTheme.titleStyle.copyWith(fontSize: 20)),
                    const SizedBox(height: 3),
                    Text(contract.isLandlord ? l.rentAddedAsIncome(rentIncomeCategoryName) : l.rentAddedAsExpense(rentExpenseCategoryName), style: AppTheme.labelStyle.copyWith(color: rentMutedText(b))),
                  ]),
                ),
              ]),
              const SizedBox(height: 16),
              RentCard(
                radius: 18,
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.rentReceiptTitle, style: AppTheme.sectionStyle.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text(receipt.number, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b), fontFeatures: const [FontFeature.tabularFigures()])),
                      ]),
                    ),
                    Text(l.rentBrand, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: AppTheme.cardBorderOn(b)),
                  const SizedBox(height: 6),
                  for (final (label, value) in receipt.rows)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(children: [
                        Expanded(child: Text(label, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: rentMutedText(b)))),
                        Flexible(child: Text(value, textAlign: TextAlign.end, style: AppTheme.labelStyle.copyWith(color: AppTheme.textPrimaryOn(b)))),
                      ]),
                    ),
                  const SizedBox(height: 6),
                  Divider(height: 1, color: AppTheme.cardBorderOn(b)),
                  const SizedBox(height: 14),
                  Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                    Expanded(child: Text(l.rentAmountLabel, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600))),
                    Text(rentAmount(receipt.amount), style: rentFigure(28)),
                    const SizedBox(width: 5),
                    Text(rentCurrency, style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: rentMutedText(b))),
                  ]),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
            child: Row(children: [
              Expanded(child: RentOutlineButton(label: l.rentSavePdf, icon: Icons.download_rounded, strong: true, height: 54, onPressed: () => _sharePdf(context, l, receipt))),
              const SizedBox(width: 9),
              Expanded(child: RentPrimaryButton(label: l.rentShare, icon: Icons.ios_share_rounded, onPressed: () => Share.share(receipt.asText(l)))),
            ]),
          ),
        ]),
      ),
    );
  }

  Future<void> _sharePdf(BuildContext context, AppLocalizations l, _ReceiptData receipt) async {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    try {
      final naskh = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf'));
      // Naskh ما فيه حروف لاتينية كاملة، وHelvetica ما فيه عربي — الخط
      // الأساسي حسب لغة الواجهة، والثاني احتياطي لأسماء بلغة مختلفة.
      final base = rtl ? naskh : pw.Font.helvetica();
      final fallback = rtl ? pw.Font.helvetica() : naskh;
      final doc = pw.Document();
      doc.addPage(pw.Page(
        theme: pw.ThemeData.withFont(base: base, bold: rtl ? naskh : pw.Font.helveticaBold(), fontFallback: [fallback]),
        textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(l.rentReceiptTitle, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 3),
              pw.Text(receipt.number, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
            ]),
            pw.Text(l.rentBrand, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          ]),
          pw.Divider(color: PdfColors.grey400),
          for (final (label, value) in receipt.rows)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 4),
              child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                pw.Text(label, style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
                pw.Text(value, style: const pw.TextStyle(fontSize: 11)),
              ]),
            ),
          pw.Divider(color: PdfColors.grey400, borderStyle: pw.BorderStyle.dashed),
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Text(l.rentAmountLabel, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
            pw.Text('${rentAmount(receipt.amount)} $rentCurrency', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          ]),
        ]),
      ));
      final bytes = await doc.save();
      await Share.shareXFiles([XFile.fromData(bytes, name: '${receipt.number}.pdf', mimeType: 'application/pdf')]);
    } catch (error) {
      if (context.mounted) showRentError(context, error);
    }
  }
}

class _ReceiptData {
  const _ReceiptData({required this.number, required this.rows, required this.amount});
  final String number;
  final List<(String, String)> rows;
  final double amount;

  factory _ReceiptData.from(AppLocalizations l, RentContract contract, RentPayment payment, String me) {
    final landlord = contract.isLandlord ? me : contract.counterpartyName;
    final tenant = contract.isLandlord ? contract.counterpartyName : me;
    return _ReceiptData(
      number: payment.receiptNumber ?? '—',
      amount: payment.paidAmount ?? payment.amount,
      rows: [
        if (landlord.trim().isNotEmpty) (l.rentTheLandlord, landlord),
        if (tenant.trim().isNotEmpty) (l.rentTheTenant, tenant),
        (l.rentRowProperty, [contract.propertyName, if (contract.unit.isNotEmpty) contract.unit].join(' · ')),
        (l.rentRowPeriod, rentMonthYear(payment.period)),
        (l.rentPaymentDate, '${rentDayMonth(payment.paidAt!)} ${payment.paidAt!.year}'),
        if (payment.method != null) (l.rentRowMethod, paymentMethodLabel(payment.method!)),
        if (payment.reference.isNotEmpty) (l.rentRowReference, payment.reference),
      ],
    );
  }

  String asText(AppLocalizations l) => [
    '${l.rentReceiptTitle} — $number',
    for (final (label, value) in rows) '$label: $value',
    '${l.rentAmountLabel}: ${rentAmount(amount)} $rentCurrency',
  ].join('\n');
}
