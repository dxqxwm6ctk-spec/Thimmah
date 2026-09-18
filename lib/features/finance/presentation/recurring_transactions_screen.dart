import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/finance_models.dart';
import 'finance_controller.dart';

const _recurrenceLabels = {Recurrence.daily: 'يومي', Recurrence.weekly: 'أسبوعي', Recurrence.monthly: 'شهري', Recurrence.yearly: 'سنوي'};

class RecurringTransactionsScreen extends ConsumerStatefulWidget {
  const RecurringTransactionsScreen({super.key});
  @override
  ConsumerState<RecurringTransactionsScreen> createState() => _RecurringTransactionsScreenState();
}

class _RecurringTransactionsScreenState extends ConsumerState<RecurringTransactionsScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('العمليات المتكررة')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(userFacingError(error))),
        data: (snapshot) => snapshot.recurringTransactions.isEmpty
            ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('لا توجد عمليات متكررة بعد — أضف قاعدة تكرار لعملية تتكرر تلقائياً (راتب، إيجار، اشتراك...).')))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                children: snapshot.recurringTransactions.map((rule) => Card(
                  child: ListTile(
                    leading: Icon(rule.type == FinanceTransactionType.expense ? Icons.arrow_upward : Icons.arrow_downward, color: rule.active ? null : Colors.grey),
                    title: Text(rule.name, style: TextStyle(decoration: rule.active ? null : TextDecoration.lineThrough, color: rule.active ? null : Colors.grey)),
                    subtitle: Text('${formatMoney(rule.amount)} • ${_recurrenceLabels[rule.recurrence]}${rule.active ? '' : ' • موقوفة'}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (rule.active) IconButton(icon: const Icon(Icons.pause_circle_outline), onPressed: () => _deactivate(rule.id), tooltip: 'إيقاف التكرار'),
                      IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(rule.id), tooltip: 'حذف القاعدة'),
                    ]),
                  ),
                )).toList(),
              ),
      ),
      floatingActionButton: state.valueOrNull != null && state.value!.accounts.isNotEmpty
          ? FloatingActionButton(onPressed: () => _addRule(state.value!), child: const Icon(Icons.add))
          : null,
    );
  }

  Future<void> _deactivate(String id) async {
    try {
      await ref.read(financeControllerProvider.notifier).deactivateRecurringTransaction(id);
    } catch (error) {
      _message(userFacingError(error));
    }
  }

  Future<void> _delete(String id) async {
    try {
      await ref.read(financeControllerProvider.notifier).deleteRecurringTransaction(id);
    } catch (error) {
      _message(userFacingError(error));
    }
  }

  Future<void> _addRule(FinanceSnapshot snapshot) async {
    final name = TextEditingController();
    final amount = TextEditingController();
    final note = TextEditingController();
    var type = FinanceTransactionType.expense;
    var recurrence = Recurrence.monthly;
    var startDate = DateTime.now();
    DateTime? endDate;
    final accountId = snapshot.accounts.first.id;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('إضافة عملية متكررة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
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
                onSelectionChanged: (value) => setSheetState(() => type = value.first),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Recurrence>(
                initialValue: recurrence,
                decoration: const InputDecoration(labelText: 'التكرار'),
                items: Recurrence.values.map((item) => DropdownMenuItem(value: item, child: Text(_recurrenceLabels[item]!))).toList(),
                onChanged: (value) { if (value != null) setSheetState(() => recurrence = value); },
              ),
              const SizedBox(height: 10),
              ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.event_outlined), title: Text('تاريخ البدء: ${formatDate(startDate)}'), onTap: () async {
                final picked = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 3650)), lastDate: DateTime.now().add(const Duration(days: 3650)), initialDate: startDate);
                if (picked != null) setSheetState(() => startDate = picked);
              }),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_busy_outlined),
                title: Text(endDate == null ? 'بلا تاريخ انتهاء' : 'تاريخ الانتهاء: ${formatDate(endDate!)}'),
                trailing: endDate == null ? null : IconButton(onPressed: () => setSheetState(() => endDate = null), icon: const Icon(Icons.clear)),
                onTap: () async {
                  final picked = await showDatePicker(context: context, firstDate: startDate, lastDate: DateTime.now().add(const Duration(days: 3650 * 2)), initialDate: endDate ?? startDate);
                  if (picked != null) setSheetState(() => endDate = picked);
                },
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final parsedAmount = double.tryParse(amount.text);
                  if (parsedAmount == null || parsedAmount <= 0) { _message('أدخل مبلغاً أكبر من صفر'); return; }
                  try {
                    await ref.read(financeControllerProvider.notifier).addRecurringTransaction(name: name.text, amount: parsedAmount, type: type, categoryId: type == FinanceTransactionType.expense ? 'other' : 'income', accountId: accountId, recurrence: recurrence, startDate: startDate, endDate: endDate, note: note.text);
                    if (sheet.mounted) Navigator.pop(sheet);
                  } catch (error) {
                    _message(userFacingError(error));
                  }
                },
                child: const Text('حفظ'),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  void _message(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
}
