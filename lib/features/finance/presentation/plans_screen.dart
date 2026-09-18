import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../core/errors/user_facing_error.dart';
import '../domain/finance_filters.dart';
import '../domain/finance_models.dart';
import 'finance_controller.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});
  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  int tab = 0;
  String billQuery = '';
  BillStatus billStatus = BillStatus.all;
  String subscriptionQuery = '';
  SubscriptionStatus subscriptionStatus = SubscriptionStatus.all;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeControllerProvider);
    return AppPage(title: 'الخطط', subtitle: 'خطط لالتزاماتك وأهدافك', actions: [IconButton(onPressed: () => context.push('/calendar'), icon: const Icon(Icons.calendar_month_outlined), tooltip: 'التقويم المالي')], child: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (error, _) => Center(child: Text(userFacingError(error))), data: (snapshot) => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
      SegmentedButton<int>(segments: const [ButtonSegment(value: 0, label: Text('الفواتير')), ButtonSegment(value: 1, label: Text('الاشتراكات')), ButtonSegment(value: 2, label: Text('الميزانيات')), ButtonSegment(value: 3, label: Text('الأهداف'))], selected: {tab}, onSelectionChanged: (value) => setState(() => tab = value.first)),
      const SizedBox(height: 16),
      if (tab == 0) ...[
        _addButton('إضافة فاتورة', () => _addBill(snapshot)),
        const SizedBox(height: 12),
        _searchField('ابحث باسم الفاتورة...', (value) => setState(() => billQuery = value)),
        const SizedBox(height: 8),
        SegmentedButton<BillStatus>(segments: const [ButtonSegment(value: BillStatus.all, label: Text('الكل')), ButtonSegment(value: BillStatus.unpaid, label: Text('غير مدفوعة')), ButtonSegment(value: BillStatus.overdue, label: Text('متأخرة')), ButtonSegment(value: BillStatus.paid, label: Text('مدفوعة'))], selected: {billStatus}, onSelectionChanged: (value) => setState(() => billStatus = value.first)),
        const SizedBox(height: 12),
        ..._filteredBills(snapshot).map((bill) => ListTile(onTap: () => _editBill(snapshot, bill), leading: Icon(bill.reminderEnabled ? Icons.notifications_active_outlined : Icons.receipt_long_outlined), title: Text(bill.name), subtitle: Text('موعد التسديد: ${formatDate(bill.dueDate)}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text(formatMoney(bill.amount), style: const TextStyle(fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _deleteBill(bill.id), tooltip: 'حذف الفاتورة')]))),
        if (_filteredBills(snapshot).isEmpty) _emptyState('لا توجد فواتير مطابقة', 'جرّب تغيير البحث أو الفلتر.'),
      ],
      if (tab == 1) ...[
        _addButton('إضافة اشتراك', () => _addSubscription(snapshot)),
        const SizedBox(height: 12),
        _searchField('ابحث باسم الاشتراك...', (value) => setState(() => subscriptionQuery = value)),
        const SizedBox(height: 8),
        SegmentedButton<SubscriptionStatus>(segments: const [ButtonSegment(value: SubscriptionStatus.all, label: Text('الكل')), ButtonSegment(value: SubscriptionStatus.active, label: Text('نشطة')), ButtonSegment(value: SubscriptionStatus.inactive, label: Text('موقوفة'))], selected: {subscriptionStatus}, onSelectionChanged: (value) => setState(() => subscriptionStatus = value.first)),
        const SizedBox(height: 12),
        ..._filteredSubscriptions(snapshot).map((item) => ListTile(leading: const Icon(Icons.autorenew_rounded), title: Text(item.name), subtitle: Text('القادم: ${formatDate(item.nextPayment)}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text(formatMoney(item.monthlyCost), style: const TextStyle(fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _deleteSubscription(item.id), tooltip: 'حذف الاشتراك')]))),
        if (_filteredSubscriptions(snapshot).isEmpty) _emptyState('لا توجد اشتراكات مطابقة', 'جرّب تغيير البحث أو الفلتر.'),
      ],
      if (tab == 2) ...[
        _addButton('إضافة ميزانية', () => _addBudget()),
        const SizedBox(height: 8),
        if (snapshot.budgets.isEmpty) _emptyState('لا توجد ميزانيات بعد', 'أضف ميزانية لتصنيف لمتابعة إنفاقك الشهري عليه.'),
        ...snapshot.budgets.map((budget) => _budgetCard(snapshot, budget)),
      ],
      if (tab == 3) ...[_addButton('إضافة هدف', () => _addGoal()), ...snapshot.goals.map((goal) => _goalCard(goal))],
    ])));
  }

  List<Bill> _filteredBills(FinanceSnapshot snapshot) => filterBills(snapshot.bills, query: billQuery, status: billStatus);
  List<Subscription> _filteredSubscriptions(FinanceSnapshot snapshot) => filterSubscriptions(snapshot.subscriptions, query: subscriptionQuery, status: subscriptionStatus);

  Widget _searchField(String hint, ValueChanged<String> onChanged) => TextField(
    decoration: InputDecoration(hintText: hint, prefixIcon: const Icon(Icons.search), isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
    onChanged: onChanged,
  );
  Widget _addButton(String text, VoidCallback onTap) => FilledButton.icon(onPressed: onTap, icon: const Icon(Icons.add), label: Text(text));
  Widget _emptyState(String title, String subtitle) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(children: [
      const Icon(Icons.pie_chart_outline, size: 42, color: Colors.grey),
      const SizedBox(height: 8),
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
    ]),
  );
  Widget _budgetCard(FinanceSnapshot snapshot, Budget budget) {
    final spent = snapshot.spentFor(budget);
    final percent = snapshot.percentUsedFor(budget);
    final over = snapshot.isOverBudget(budget);
    final color = over ? Colors.red : (percent > .8 ? Colors.orange : Colors.green);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(budget.categoryId, style: const TextStyle(fontWeight: FontWeight.bold))),
                IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _editBudget(budget), tooltip: 'تعديل الميزانية'),
                IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _deleteBudget(budget.id), tooltip: 'حذف الميزانية'),
              ],
            ),
            const SizedBox(height: 4),
            Text('${formatMoney(spent)} من ${formatMoney(budget.amount)}', style: TextStyle(color: color, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: percent.clamp(0, 1), minHeight: 8, borderRadius: BorderRadius.circular(6), color: color, backgroundColor: color.withValues(alpha: .12)),
            const SizedBox(height: 6),
            Text(over ? 'تجاوزت الميزانية بمقدار ${formatMoney(spent - budget.amount)}' : 'المتبقي: ${formatMoney(snapshot.remainingFor(budget))}', style: TextStyle(fontSize: 12, color: over ? Colors.red : Colors.grey)),
          ],
        ),
      ),
    );
  }
  Widget _goalCard(Goal goal) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(goal.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('${(goal.progress * 100).round()}%'),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: goal.progress),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text('المتبقي: ${formatMoney(goal.remaining)}')),
              if (goal.remaining > 0)
                FilledButton.icon(
                  icon: const Icon(Icons.check_circle_outline),
                  onPressed: () => _completeGoal(goal),
                  label: const Text('إكمال'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _deleteGoal(goal.id),
              label: const Text('حذف الهدف'),
            ),
          ),
        ],
      ),
    ),
  );
  Future<void> _deleteBudget(String id) async {
    try {
      await ref.read(financeControllerProvider.notifier).deleteBudget(id);
    } catch (_) {
      _message('تعذر حذف الميزانية');
    }
  }

  Future<void> _deleteBill(String id) async {
    try {
      await ref.read(financeControllerProvider.notifier).deleteBill(id);
    } catch (_) {
      _message('تعذر حذف الفاتورة');
    }
  }

  Future<void> _deleteSubscription(String id) async {
    try {
      await ref.read(financeControllerProvider.notifier).deleteSubscription(id);
    } catch (_) {
      _message('تعذر حذف الاشتراك');
    }
  }

  Future<void> _deleteGoal(String id) async {
    try {
      await ref.read(financeControllerProvider.notifier).deleteGoal(id);
    } catch (_) {
      _message('تعذر حذف الهدف');
    }
  }

  Future<void> _completeGoal(Goal goal) async {
    try {
      await ref.read(financeControllerProvider.notifier).completeGoal(goal.id);
    } catch (_) {
      _message('تعذر إكمال الهدف');
    }
  }
  Future<void> _addBill(FinanceSnapshot snapshot) async {
    if (snapshot.accounts.isEmpty) { _message('أضف حساباً أولاً'); return; }
    await _billSheet(title: 'إضافة فاتورة', accountId: snapshot.accounts.first.id, onSave: ({required name, required amount, required dueDate, required reminderEnabled, required reminderAt, required accountId, bool paid = false}) => ref.read(financeControllerProvider.notifier).addBill(name: name, amount: amount, dueDate: dueDate, accountId: accountId, reminderEnabled: reminderEnabled, reminderAt: reminderAt));
  }

  Future<void> _editBill(FinanceSnapshot snapshot, Bill bill) async {
    await _billSheet(
      title: 'تعديل الفاتورة',
      accountId: bill.accountId,
      initialName: bill.name,
      initialAmount: bill.amount,
      initialDueDate: bill.dueDate,
      initialReminderEnabled: bill.reminderEnabled,
      initialReminderAt: bill.reminderAt,
      initialPaid: bill.paid,
      onSave: ({required name, required amount, required dueDate, required reminderEnabled, required reminderAt, required accountId, bool paid = false}) =>
          ref.read(financeControllerProvider.notifier).updateBill(Bill(id: bill.id, name: name, amount: amount, dueDate: dueDate, categoryId: bill.categoryId, accountId: accountId, recurrence: bill.recurrence, paid: paid, reminderEnabled: reminderEnabled, reminderAt: reminderAt, note: bill.note)),
      showPaidToggle: true,
    );
  }

  Future<void> _billSheet({
    required String title,
    required String accountId,
    required Future<void> Function({required String name, required double amount, required DateTime dueDate, required bool reminderEnabled, required DateTime? reminderAt, required String accountId, bool paid}) onSave,
    String initialName = '',
    double? initialAmount,
    DateTime? initialDueDate,
    bool initialReminderEnabled = false,
    DateTime? initialReminderAt,
    bool initialPaid = false,
    bool showPaidToggle = false,
  }) async {
    final name = TextEditingController(text: initialName);
    final amount = TextEditingController(text: initialAmount == null ? '' : initialAmount.toStringAsFixed(2));
    var dueDate = initialDueDate ?? DateTime.now().add(const Duration(days: 7));
    var reminderEnabled = initialReminderEnabled;
    var reminderAt = initialReminderAt;
    var paid = initialPaid;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
              const SizedBox(height: 10),
              TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ')),
              const SizedBox(height: 10),
              ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.event_outlined), title: Text('موعد التسديد: ${formatDate(dueDate)}'), onTap: () async { final picked = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 3650)), lastDate: DateTime.now().add(const Duration(days: 3650)), initialDate: dueDate); if (picked != null) setSheetState(() => dueDate = picked); }),
              if (showPaidToggle) SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('تم التسديد'), value: paid, onChanged: (value) => setSheetState(() => paid = value)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('تفعيل التذكير'), value: reminderEnabled, onChanged: (value) => setSheetState(() => reminderEnabled = value)),
              if (reminderEnabled) ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.alarm_outlined), title: Text(reminderAt == null ? 'اختيار وقت التذكير' : TimeOfDay.fromDateTime(reminderAt!).format(context)), onTap: () async { final picked = await showTimePicker(context: context, initialTime: reminderAt == null ? const TimeOfDay(hour: 9, minute: 0) : TimeOfDay.fromDateTime(reminderAt!)); if (picked != null) setSheetState(() => reminderAt = DateTime(dueDate.year, dueDate.month, dueDate.day, picked.hour, picked.minute)); }),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final parsedAmount = double.tryParse(amount.text);
                  if (parsedAmount == null || parsedAmount <= 0) { _message('أدخل مبلغاً أكبر من صفر'); return; }
                  if (reminderEnabled && reminderAt == null) { _message('اختر وقت التذكير'); return; }
                  try {
                    await onSave(name: name.text, amount: parsedAmount, dueDate: dueDate, reminderEnabled: reminderEnabled, reminderAt: reminderAt, accountId: accountId, paid: paid);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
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
  Future<void> _addSubscription(FinanceSnapshot snapshot) async { if (snapshot.accounts.isEmpty) { _message('أضف حساباً أولاً'); return; } final name = TextEditingController(); final amount = TextEditingController(); await showDialog<void>(context: context, builder: (dialog) => AlertDialog(title: const Text('إضافة اشتراك'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')), TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ الشهري'))]), actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addSubscription(name: name.text, amount: double.parse(amount.text), nextPayment: DateTime.now().add(const Duration(days: 30)), accountId: snapshot.accounts.first.id); if (dialog.mounted) Navigator.pop(dialog); } catch (_) { _message('تعذر حفظ الاشتراك'); } }, child: const Text('حفظ'))])); }
  Future<void> _addGoal() async { final name = TextEditingController(); final amount = TextEditingController(); await showDialog<void>(context: context, builder: (dialog) => AlertDialog(title: const Text('إضافة هدف'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')), TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ المستهدف'))]), actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addGoal(name: name.text, target: double.parse(amount.text), deadline: DateTime.now().add(const Duration(days: 365))); if (dialog.mounted) Navigator.pop(dialog); } catch (_) { _message('تعذر حفظ الهدف'); } }, child: const Text('حفظ'))])); }

  Future<void> _addBudget() async {
    final category = TextEditingController();
    final amount = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('إضافة ميزانية'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: category, decoration: const InputDecoration(labelText: 'التصنيف')),
          TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الميزانية الشهرية')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              if (category.text.trim().isEmpty) { _message('أدخل اسم التصنيف'); return; }
              try {
                await ref.read(financeControllerProvider.notifier).addBudget(categoryId: category.text.trim(), amount: double.parse(amount.text));
                if (dialog.mounted) Navigator.pop(dialog);
              } catch (_) {
                _message('تعذر حفظ الميزانية');
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _editBudget(Budget budget) async {
    final category = TextEditingController(text: budget.categoryId);
    final amount = TextEditingController(text: budget.amount.toStringAsFixed(0));
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('تعديل الميزانية'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: category, decoration: const InputDecoration(labelText: 'التصنيف')),
          TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الميزانية الشهرية')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              if (category.text.trim().isEmpty) { _message('أدخل اسم التصنيف'); return; }
              try {
                await ref.read(financeControllerProvider.notifier).updateBudget(Budget(id: budget.id, categoryId: category.text.trim(), amount: double.parse(amount.text), month: budget.month));
                if (dialog.mounted) Navigator.pop(dialog);
              } catch (_) {
                _message('تعذر تعديل الميزانية');
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _message(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
}
