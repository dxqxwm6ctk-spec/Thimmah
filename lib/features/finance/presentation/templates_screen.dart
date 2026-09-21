import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/finance_models.dart';
import 'finance_controller.dart';

class TemplatesScreen extends ConsumerStatefulWidget {
  const TemplatesScreen({super.key});
  @override
  ConsumerState<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends ConsumerState<TemplatesScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeControllerProvider);
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppBar(title: const Text('القوالب')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(userFacingError(error))),
        data: (snapshot) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            if (snapshot.accounts.isNotEmpty) ...[_addTemplateButton(brightness, snapshot), const SizedBox(height: 12)],
            if (snapshot.templates.isEmpty)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('لا توجد قوالب بعد — أضف قالباً لعملية متكررة لإنشائها بضغطة واحدة.')))
            else
              ...snapshot.templates.map((template) => Card(
                child: ListTile(
                  leading: Icon(template.type == FinanceTransactionType.expense ? Icons.arrow_upward : Icons.arrow_downward, color: template.type == FinanceTransactionType.expense ? AppTheme.negativeOn(brightness) : AppTheme.positiveOn(brightness)),
                  title: Text(template.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: Text(template.note.isEmpty ? formatMoney(template.amount) : '${formatMoney(template.amount)} • ${template.note}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                  trailing: IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(template.id), tooltip: 'حذف القالب'),
                ),
              )),
          ],
        ),
      ),
    );
  }

  Widget _addTemplateButton(Brightness brightness, FinanceSnapshot snapshot) => DashedRoundedBorder(
    color: AppTheme.brassOn(brightness),
    radius: AppTheme.radiusButton,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusButton),
        onTap: () => _addTemplate(snapshot),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add, color: AppTheme.brassOn(brightness), size: 20),
            const SizedBox(width: 8),
            Text('إضافة قالب', style: AppTheme.bodyStyle.copyWith(color: AppTheme.brassOn(brightness), fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    ),
  );

  Future<void> _delete(String id) async {
    try {
      await ref.read(financeControllerProvider.notifier).deleteTemplate(id);
    } catch (error) {
      _message(userFacingError(error));
    }
  }

  Future<void> _addTemplate(FinanceSnapshot snapshot) async {
    final name = TextEditingController();
    final amount = TextEditingController();
    final note = TextEditingController();
    var type = FinanceTransactionType.expense;
    final accountId = snapshot.accounts.first.id;

    await showDialog<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('إضافة قالب'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم القالب')),
              const SizedBox(height: 10),
              TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'المبلغ')),
              const SizedBox(height: 10),
              TextField(controller: note, decoration: const InputDecoration(labelText: 'الملاحظة (اختياري)')),
              const SizedBox(height: 12),
              SegmentedButton<FinanceTransactionType>(
                segments: const [
                  ButtonSegment(value: FinanceTransactionType.expense, label: Text('مصروف')),
                  ButtonSegment(value: FinanceTransactionType.income, label: Text('دخل')),
                ],
                selected: {type},
                onSelectionChanged: (value) => setDialogState(() => type = value.first),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                final parsedAmount = double.tryParse(amount.text);
                if (parsedAmount == null || parsedAmount <= 0) { _message('أدخل مبلغاً أكبر من صفر'); return; }
                try {
                  await ref.read(financeControllerProvider.notifier).addTemplate(name: name.text, amount: parsedAmount, type: type, categoryId: type == FinanceTransactionType.expense ? 'other' : 'income', accountId: accountId, note: note.text);
                  if (dialog.mounted) Navigator.pop(dialog);
                } catch (error) {
                  _message(userFacingError(error));
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _message(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
}
