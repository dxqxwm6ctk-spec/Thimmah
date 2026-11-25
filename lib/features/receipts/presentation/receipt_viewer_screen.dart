import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/receipt.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/presentation/finance_controller.dart';
import 'receipt_controller.dart';

/// عارض الفاتورة كامل الشاشة — تكبير/تصغير بحركة الأصابع (`InteractiveViewer`)،
/// ومشاركة وحذف بأسفل الشاشة.
class ReceiptViewerScreen extends ConsumerWidget {
  const ReceiptViewerScreen({super.key, required this.receiptId});
  final String receiptId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receipts = ref.watch(receiptControllerProvider).valueOrNull ?? const <Receipt>[];
    final receipt = receipts.where((item) => item.id == receiptId).firstOrNull;
    if (receipt == null) {
      return const Scaffold(backgroundColor: Color(0xFF0D0C0A), body: Center(child: Text('الفاتورة لم تعد موجودة', style: TextStyle(color: Colors.white))));
    }
    final finance = ref.watch(financeControllerProvider).valueOrNull;
    final transaction = receipt.transactionId == null ? null : finance?.transactions.where((item) => item.id == receipt.transactionId).firstOrNull;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0C0A),
      body: SafeArea(
        child: Column(children: [
          _header(context, receipt, transaction),
          Expanded(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Center(child: Image.file(File(receipt.imagePath), fit: BoxFit.contain)),
            ),
          ),
          _actions(context, ref, receipt),
        ]),
      ),
    );
  }

  Widget _header(BuildContext context, Receipt receipt, FinanceTransaction? transaction) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(children: [
      IconButton(onPressed: () => Navigator.of(context).maybePop(), icon: const Icon(Icons.close, color: Colors.white)),
      Expanded(
        child: Column(children: [
          Text(receipt.merchantName?.isNotEmpty == true ? receipt.merchantName! : 'فاتورة', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
          Text('${formatDate(receipt.capturedAt)}${transaction != null ? ' · ${formatMoney(transaction.amount)}' : ''}', style: const TextStyle(color: Colors.white60, fontSize: 12)),
        ]),
      ),
      const SizedBox(width: 48),
    ]),
  );

  Widget _actions(BuildContext context, WidgetRef ref, Receipt receipt) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
    child: Row(children: [
      Expanded(
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white24)),
          onPressed: () => _share(receipt),
          icon: const Icon(Icons.ios_share_outlined),
          label: const Text('مشاركة'),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: AppTheme.darkNegative, side: BorderSide(color: AppTheme.darkNegative.withValues(alpha: 0.5))),
          onPressed: () => _confirmDelete(context, ref, receipt),
          icon: const Icon(Icons.delete_outline),
          label: const Text('حذف'),
        ),
      ),
    ]),
  );

  Future<void> _share(Receipt receipt) => Share.shareXFiles([XFile(receipt.imagePath)]);

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Receipt receipt) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('حذف الفاتورة؟'),
        content: const Text('هذا الإجراء نهائي وبيحذف صورة الفاتورة من جهازك.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('حذف')),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(receiptControllerProvider.notifier).delete(receipt.id);
    if (context.mounted) Navigator.of(context).maybePop();
  }
}
