import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/presentation/finance_controller.dart';
import 'receipt_controller.dart';
import 'transaction_receipt_card.dart';

/// تفاصيل عملية مالية واحدة — شاشة بسيطة تعرض بيانات العملية وقسم
/// إرفاق الفاتورة. أول شاشة تفاصيل مخصّصة لعمليات المال (كانت الصفوف
/// بـMoney Screen بلا `onTap` قبل هالميزة).
class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});
  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final finance = ref.watch(financeControllerProvider).valueOrNull;
    final transaction = finance?.transactions.where((item) => item.id == transactionId).firstOrNull;

    if (transaction == null) {
      return const Scaffold(body: Center(child: Text('العملية غير موجودة')));
    }

    final category = finance?.categories.where((item) => item.id == transaction.categoryId).firstOrNull;
    final isExpense = transaction.type == FinanceTransactionType.expense;

    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل العملية'), actions: [
        IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'حذف العملية', onPressed: () => _confirmDelete(context, ref)),
      ]),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 32), children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(transaction.note.isEmpty ? (category?.name ?? 'عملية') : transaction.note, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
              const SizedBox(height: 8),
              Text(formatMoney(transaction.amount, signed: true), style: AppTheme.figureStyle.copyWith(fontSize: 30, color: isExpense ? AppTheme.negativeOn(brightness) : AppTheme.heroOnSurfaceOn(brightness))),
              const SizedBox(height: 8),
              Text(formatDate(transaction.date), style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
            ]),
          ),
          const SizedBox(height: 20),
          Text('الفاتورة المرفقة', style: AppTheme.sectionStyle.copyWith(color: AppTheme.textPrimaryOn(brightness))),
          const SizedBox(height: 10),
          Consumer(builder: (context, ref, _) {
            ref.watch(receiptControllerProvider);
            return TransactionReceiptSection(transactionId: transactionId);
          }),
        ]),
      ),
    );
  }

  /// حذف العملية بيفكّ ربط فواتيرها (لا يحذفها) — تصفّح الفواتير
  /// غير المربوطة بالأرشيف سلوك مقصود بالتصميم.
  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('حذف العملية؟'),
        content: const Text('لن يتم حذف الفاتورة المرفقة — بتضل بالأرشيف بلا ربط.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('حذف')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(financeControllerProvider.notifier).deleteTransaction(transactionId);
      await ref.read(receiptControllerProvider.notifier).unlinkTransaction(transactionId);
      if (context.mounted) Navigator.of(context).maybePop();
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }
}
