import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_facing_error.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('القوالب')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(userFacingError(error))),
        data: (snapshot) => snapshot.templates.isEmpty
            ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('لا توجد قوالب بعد — أضف قالباً لعملية متكررة لإنشائها بضغطة واحدة.')))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                children: snapshot.templates.map((template) => Card(
                  child: ListTile(
                    leading: Icon(template.type == FinanceTransactionType.expense ? Icons.arrow_upward : Icons.arrow_downward),
                    title: Text(template.name),
                    subtitle: Text(template.note.isEmpty ? formatMoney(template.amount) : '${formatMoney(template.amount)} • ${template.note}'),
                    trailing: IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(template.id), tooltip: 'حذف القالب'),
                  ),
                )).toList(),
              ),
      ),
      floatingActionButton: state.valueOrNull != null && state.value!.accounts.isNotEmpty
          ? FloatingActionButton(onPressed: () => _addTemplate(state.value!), child: const Icon(Icons.add))
          : null,
    );
  }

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
              TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ')),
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
