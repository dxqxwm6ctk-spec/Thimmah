import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/receipt.dart';
import 'receipt_capture_screen.dart';
import 'receipt_controller.dart';
import 'receipt_viewer_screen.dart';

/// بطاقة إرفاق فاتورة بعملية مالية — تُستعمل بشاشة تفاصيل العملية.
/// تعرض كل فواتير العملية (قد تكون أكثر من واحدة لو أُضيفت صفحات)
/// وصفاً بسيطاً "إضافة صفحة أخرى" لفتح التصوير من جديد بنفس معرّف العملية.
class TransactionReceiptSection extends ConsumerWidget {
  const TransactionReceiptSection({super.key, required this.transactionId});
  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final receipts = ref.watch(receiptControllerProvider.notifier).forTransaction(transactionId);
    ref.watch(receiptControllerProvider); // إعادة البناء عند تغيّر قائمة الفواتير.

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ...receipts.map((receipt) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _attachmentCard(context, brightness, receipt))),
      _addPageRow(context, brightness),
    ]);
  }

  Widget _attachmentCard(BuildContext context, Brightness brightness, Receipt receipt) {
    final sizeMb = receipt.fileSizeBytes / (1024 * 1024);
    final file = File(receipt.imagePath);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppTheme.cardBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard), border: Border.all(color: AppTheme.cardBorderOn(brightness))),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: file.existsSync() ? Image.file(file, width: 48, height: 48, fit: BoxFit.cover) : Container(width: 48, height: 48, color: AppTheme.cardBorderOn(brightness), child: const Icon(Icons.receipt_long_outlined)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('صورة الفاتورة', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
            Text('${sizeMb.toStringAsFixed(1)} ميغابايت · ${formatDate(receipt.capturedAt)}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
          ]),
        ),
        IconButton(icon: const Icon(Icons.visibility_outlined), tooltip: 'عرض', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReceiptViewerScreen(receiptId: receipt.id)))),
        IconButton(icon: const Icon(Icons.ios_share_outlined), tooltip: 'مشاركة', onPressed: () => Share.shareXFiles([XFile(receipt.imagePath)])),
      ]),
    );
  }

  Widget _addPageRow(BuildContext context, Brightness brightness) => DashedRoundedBorder(
    color: const Color(0xFFCFC7B8),
    radius: AppTheme.radiusButton,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusButton),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReceiptCaptureScreen(transactionId: transactionId))),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add_photo_alternate_outlined, color: AppTheme.textMutedOn(brightness), size: 20),
            const SizedBox(width: 8),
            Text('إضافة صفحة أخرى', style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMutedOn(brightness), fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    ),
  );
}
