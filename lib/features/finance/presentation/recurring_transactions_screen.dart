import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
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
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppBar(title: const Text('العمليات المتكررة')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(userFacingError(error))),
        data: (snapshot) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            if (snapshot.recurringTransactions.any((rule) => rule.active)) ...[_netImpactCard(snapshot, brightness), const SizedBox(height: 14)],
            if (snapshot.accounts.isNotEmpty) ...[_addRuleButton(brightness, snapshot), const SizedBox(height: 12)],
            if (snapshot.recurringTransactions.isEmpty)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('لا توجد عمليات متكررة بعد — أضف قاعدة تكرار لعملية تتكرر تلقائياً (راتب، إيجار، اشتراك...).')))
            else
              ...snapshot.recurringTransactions.map((rule) => Card(
                child: ListTile(
                  leading: Icon(rule.type == FinanceTransactionType.expense ? Icons.arrow_upward : Icons.arrow_downward, color: rule.active ? (rule.type == FinanceTransactionType.expense ? AppTheme.negativeOn(brightness) : AppTheme.positiveOn(brightness)) : AppTheme.iconInactive),
                  title: Text(rule.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, decoration: rule.active ? null : TextDecoration.lineThrough, color: rule.active ? null : AppTheme.textMutedOn(brightness))),
                  subtitle: Text('${formatMoney(rule.amount)} • ${_recurrenceLabels[rule.recurrence]}${rule.active ? '' : ' • موقوفة'}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (rule.active) IconButton(icon: const Icon(Icons.pause_circle_outline), onPressed: () => _deactivate(rule.id), tooltip: 'إيقاف التكرار'),
                    IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(rule.id), tooltip: 'حذف القاعدة'),
                  ]),
                ),
              )),
          ],
        ),
      ),
    );
  }

  double _monthlyEquivalent(RecurringTransaction rule) => switch (rule.recurrence) {
    Recurrence.daily => rule.amount * 30,
    Recurrence.weekly => rule.amount * 4.33,
    Recurrence.monthly => rule.amount,
    Recurrence.yearly => rule.amount / 12,
  };

  /// بطاقة الأثر الشهري الصافي بسطح الحبر (hero) — دخل متكرر ناقص
  /// مصروف متكرر، بالقواعد النشطة فقط.
  Widget _netImpactCard(FinanceSnapshot snapshot, Brightness brightness) {
    final active = snapshot.recurringTransactions.where((rule) => rule.active);
    final income = active.where((rule) => rule.type == FinanceTransactionType.income).fold<double>(0, (sum, rule) => sum + _monthlyEquivalent(rule));
    final expense = active.where((rule) => rule.type == FinanceTransactionType.expense).fold<double>(0, (sum, rule) => sum + _monthlyEquivalent(rule));
    final net = income - expense;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('الأثر الشهري الصافي', style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
        const SizedBox(height: 8),
        Text(formatMoney(net, signed: true), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 28)),
      ]),
    );
  }

  Widget _addRuleButton(Brightness brightness, FinanceSnapshot snapshot) => DashedRoundedBorder(
    color: AppTheme.brassOn(brightness),
    radius: AppTheme.radiusButton,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusButton),
        onTap: () => _addRule(snapshot),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add, color: AppTheme.brassOn(brightness), size: 20),
            const SizedBox(width: 8),
            Text('إضافة عملية متكررة', style: AppTheme.bodyStyle.copyWith(color: AppTheme.brassOn(brightness), fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    ),
  );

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
              Text('إضافة عملية متكررة', style: AppTheme.sectionStyle.copyWith(fontSize: 20)),
              const SizedBox(height: 12),
              TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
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
