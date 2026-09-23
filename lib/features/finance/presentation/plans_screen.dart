import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(financeControllerProvider);
    return AppPage(title: l10n.plans, subtitle: l10n.plansSubtitle, actions: [IconButton(onPressed: () => context.push('/calendar'), icon: const Icon(Icons.calendar_month_outlined), tooltip: l10n.financialCalendar)], child: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (error, _) => Center(child: Text(userFacingError(error))), data: (snapshot) => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
      SegmentedButton<int>(segments: [ButtonSegment(value: 0, label: Text(l10n.billsTab)), ButtonSegment(value: 1, label: Text(l10n.subscriptionsTab)), ButtonSegment(value: 2, label: Text(l10n.budgetsTab)), ButtonSegment(value: 3, label: Text(l10n.goalsTab))], selected: {tab}, onSelectionChanged: (value) => setState(() => tab = value.first)),
      const SizedBox(height: 16),
      if (tab == 0) ...[
        _addButton(l10n.addBill, () => _addBill(snapshot)),
        const SizedBox(height: 12),
        _searchField(l10n.searchByBillName, (value) => setState(() => billQuery = value)),
        const SizedBox(height: 8),
        SegmentedButton<BillStatus>(segments: [ButtonSegment(value: BillStatus.all, label: Text(l10n.billStatusAll)), ButtonSegment(value: BillStatus.unpaid, label: Text(l10n.billStatusUnpaid)), ButtonSegment(value: BillStatus.overdue, label: Text(l10n.billStatusOverdue)), ButtonSegment(value: BillStatus.paid, label: Text(l10n.billStatusPaid))], selected: {billStatus}, onSelectionChanged: (value) => setState(() => billStatus = value.first)),
        const SizedBox(height: 12),
        ..._filteredBills(snapshot).map((bill) => ListTile(onTap: () => _editBill(snapshot, bill), leading: Icon(bill.reminderEnabled ? Icons.notifications_active_outlined : Icons.receipt_long_outlined), title: Text(bill.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)), subtitle: Text(l10n.billDueDateLabel(formatDate(bill.dueDate)), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(Theme.of(context).brightness))), trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text(formatMoney(bill.amount), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _deleteBill(bill.id), tooltip: l10n.deleteBillTooltip)]))),
        if (_filteredBills(snapshot).isEmpty) _emptyState(l10n.noMatchingBills, l10n.tryChangingSearchOrFilter),
      ],
      if (tab == 1) ...[
        _addButton(l10n.addSubscription, () => _addSubscription(snapshot)),
        const SizedBox(height: 12),
        if (_filteredSubscriptions(snapshot).isNotEmpty) ...[_subscriptionsBurdenCard(snapshot), const SizedBox(height: 14)],
        _searchField(l10n.searchBySubscriptionName, (value) => setState(() => subscriptionQuery = value)),
        const SizedBox(height: 8),
        SegmentedButton<SubscriptionStatus>(segments: [ButtonSegment(value: SubscriptionStatus.all, label: Text(l10n.subscriptionStatusAll)), ButtonSegment(value: SubscriptionStatus.active, label: Text(l10n.subscriptionStatusActive)), ButtonSegment(value: SubscriptionStatus.inactive, label: Text(l10n.subscriptionStatusInactive))], selected: {subscriptionStatus}, onSelectionChanged: (value) => setState(() => subscriptionStatus = value.first)),
        const SizedBox(height: 12),
        ..._filteredSubscriptions(snapshot).map(_subscriptionTile),
        if (_filteredSubscriptions(snapshot).isEmpty) _emptyState(l10n.noMatchingSubscriptions, l10n.tryChangingSearchOrFilter),
      ],
      if (tab == 2) ...[
        _addButton(l10n.addBudget, () => _addBudget()),
        const SizedBox(height: 8),
        if (snapshot.budgets.isEmpty) _emptyState(l10n.noBudgetsYet, l10n.addBudgetHint),
        ...snapshot.budgets.map((budget) => _budgetCard(snapshot, budget)),
      ],
      if (tab == 3) ...[_addButton(l10n.addGoal, () => _addGoal()), ...snapshot.goals.map((goal) => _goalCard(goal))],
    ])));
  }

  List<Bill> _filteredBills(FinanceSnapshot snapshot) => filterBills(snapshot.bills, query: billQuery, status: billStatus);
  List<Subscription> _filteredSubscriptions(FinanceSnapshot snapshot) => filterSubscriptions(snapshot.subscriptions, query: subscriptionQuery, status: subscriptionStatus);

  /// بطاقة عبء الاشتراكات: مجموع الشهري والسنوي بسطح الحبر (hero) —
  /// نفس اتفاقية البطاقة الرئيسية بالشاشات الأخرى.
  Widget _subscriptionsBurdenCard(FinanceSnapshot snapshot) {
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    final activeSubs = snapshot.subscriptions.where((item) => item.active);
    final monthly = activeSubs.fold<double>(0, (sum, item) => sum + item.monthlyCost);
    final yearly = activeSubs.fold<double>(0, (sum, item) => sum + item.yearlyCost);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.monthlyBurden, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
            const SizedBox(height: 6),
            Text(formatMoney(monthly), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 24)),
          ]),
        ),
        Container(width: 1, height: 36, color: AppTheme.heroMutedOn(brightness).withValues(alpha: .3)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.yearlyBurden, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
            const SizedBox(height: 6),
            Text(formatMoney(yearly), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 24)),
          ]),
        ),
      ]),
    );
  }

  /// اشتراك موقوف بيظهر بلون مكتوم (أيقونة/اسم/مبلغ) — إشارة بصرية إنه
  /// غير نشط حالياً بلا ما تخفيه عن القائمة.
  Widget _subscriptionTile(Subscription item) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final muted = brightness == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive;
    final color = item.active ? null : muted;
    return ListTile(
      leading: Icon(Icons.autorenew_rounded, color: color),
      title: Text(item.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, color: color)),
      subtitle: Text(l10n.nextPaymentLabel(formatDate(item.nextPayment)), style: AppTheme.labelStyle.copyWith(color: item.active ? AppTheme.textMutedOn(brightness) : muted)),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(formatMoney(item.monthlyCost), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: color)),
        IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _deleteSubscription(item.id), tooltip: l10n.deleteSubscriptionTooltip),
      ]),
    );
  }

  Widget _searchField(String hint, ValueChanged<String> onChanged) => TextField(
    decoration: InputDecoration(hintText: hint, prefixIcon: const Icon(Icons.search), isDense: true),
    onChanged: onChanged,
  );
  Widget _addButton(String text, VoidCallback onTap) => FilledButton.icon(onPressed: onTap, icon: const Icon(Icons.add), label: Text(text));
  Widget _emptyState(String title, String subtitle) {
    final brightness = Theme.of(context).brightness;
    return Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(children: [
      Icon(Icons.pie_chart_outline, size: 42, color: AppTheme.iconInactive),
      const SizedBox(height: 8),
      Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(subtitle, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
    ]),
  );
  }
  Widget _budgetCard(FinanceSnapshot snapshot, Budget budget) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final spent = snapshot.spentFor(budget);
    final percent = snapshot.percentUsedFor(budget);
    final over = snapshot.isOverBudget(budget);
    final color = over ? AppTheme.negativeOn(brightness) : (percent > .8 ? AppTheme.brassOn(brightness) : AppTheme.positiveOn(brightness));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(budget.categoryId, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold))),
                IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _editBudget(budget), tooltip: l10n.editBudgetTooltip),
                IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _deleteBudget(budget.id), tooltip: l10n.deleteBudgetTooltip),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.spentOfBudget(formatMoney(spent), formatMoney(budget.amount)), style: AppTheme.bodyStyle.copyWith(color: color, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: percent.clamp(0, 1), minHeight: 8, borderRadius: BorderRadius.circular(6), color: over ? AppTheme.negativeOn(brightness) : AppTheme.brassOn(brightness), backgroundColor: color.withValues(alpha: .12)),
            const SizedBox(height: 6),
            Text(over ? l10n.overBudgetBy(formatMoney(spent - budget.amount)) : l10n.budgetRemaining(formatMoney(snapshot.remainingFor(budget))), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: over ? AppTheme.negativeOn(brightness) : AppTheme.textMutedOn(brightness))),
          ],
        ),
      ),
    );
  }
  Widget _goalCard(Goal goal) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final isComplete = goal.progress >= 1;
    // الهدف المكتمل هو المكان الوحيد اللي صف قائمة بياخد فيه معاملة
    // سطح الحبر (hero) — علامة مميّزة إنه أُنجز، مو صف عادي بالقائمة.
    if (isComplete) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge), boxShadow: AppTheme.cardShadowOn(brightness)),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppTheme.positiveOn(brightness), shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, color: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(goal.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: AppTheme.heroOnSurfaceOn(brightness))),
              const SizedBox(height: 2),
              Text(formatMoney(goal.targetAmount), style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
            ]),
          ),
          TextButton.icon(
            icon: Icon(Icons.delete_outline_rounded, color: AppTheme.heroMutedOn(brightness)),
            onPressed: () => _deleteGoal(goal.id),
            label: Text(l10n.deleteGoalAction, style: TextStyle(color: AppTheme.heroMutedOn(brightness))),
          ),
        ]),
      );
    }
    return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(goal.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
              Text('${(goal.progress * 100).round()}%', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: goal.progress, minHeight: 8, borderRadius: BorderRadius.circular(6), color: AppTheme.brassOn(brightness), backgroundColor: AppTheme.brassOn(brightness).withValues(alpha: .12)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text(l10n.goalRemaining(formatMoney(goal.remaining)), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))),
              if (goal.remaining > 0)
                FilledButton.icon(
                  icon: const Icon(Icons.check_circle_outline),
                  onPressed: () => _completeGoal(goal),
                  label: Text(l10n.completeGoalAction),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _deleteGoal(goal.id),
              label: Text(l10n.deleteGoalAction),
            ),
          ),
        ],
      ),
    ),
  );
  }
  Future<void> _deleteBudget(String id) async {
    final failureMessage = AppLocalizations.of(context).budgetDeleteFailed;
    try {
      await ref.read(financeControllerProvider.notifier).deleteBudget(id);
    } catch (_) {
      _message(failureMessage);
    }
  }

  Future<void> _deleteBill(String id) async {
    final failureMessage = AppLocalizations.of(context).billDeleteFailed;
    try {
      await ref.read(financeControllerProvider.notifier).deleteBill(id);
    } catch (_) {
      _message(failureMessage);
    }
  }

  Future<void> _deleteSubscription(String id) async {
    final failureMessage = AppLocalizations.of(context).subscriptionDeleteFailed;
    try {
      await ref.read(financeControllerProvider.notifier).deleteSubscription(id);
    } catch (_) {
      _message(failureMessage);
    }
  }

  Future<void> _deleteGoal(String id) async {
    final failureMessage = AppLocalizations.of(context).goalDeleteFailed;
    try {
      await ref.read(financeControllerProvider.notifier).deleteGoal(id);
    } catch (_) {
      _message(failureMessage);
    }
  }

  Future<void> _completeGoal(Goal goal) async {
    final failureMessage = AppLocalizations.of(context).goalCompleteFailed;
    try {
      await ref.read(financeControllerProvider.notifier).completeGoal(goal.id);
    } catch (_) {
      _message(failureMessage);
    }
  }
  Future<void> _addBill(FinanceSnapshot snapshot) async {
    final l10n = AppLocalizations.of(context);
    if (snapshot.accounts.isEmpty) { _message(l10n.addAccountFirst); return; }
    await _billSheet(title: l10n.addBillTitle, accountId: snapshot.accounts.first.id, onSave: ({required name, required amount, required dueDate, required reminderEnabled, required reminderAt, required accountId, bool paid = false}) => ref.read(financeControllerProvider.notifier).addBill(name: name, amount: amount, dueDate: dueDate, accountId: accountId, reminderEnabled: reminderEnabled, reminderAt: reminderAt));
  }

  Future<void> _editBill(FinanceSnapshot snapshot, Bill bill) async {
    await _billSheet(
      title: AppLocalizations.of(context).editBillTitle,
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
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(title, style: AppTheme.sectionStyle.copyWith(fontSize: 20)),
              const SizedBox(height: 12),
              TextField(controller: name, decoration: InputDecoration(labelText: l10n.nameLabel)),
              const SizedBox(height: 10),
              TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.amount)),
              const SizedBox(height: 10),
              ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.event_outlined), title: Text(l10n.billDueDateLabel(formatDate(dueDate))), onTap: () async { final picked = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 3650)), lastDate: DateTime.now().add(const Duration(days: 3650)), initialDate: dueDate); if (picked != null) setSheetState(() => dueDate = picked); }),
              if (showPaidToggle) SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.billPaidToggle), value: paid, onChanged: (value) => setSheetState(() => paid = value)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.enableReminderToggle), value: reminderEnabled, onChanged: (value) => setSheetState(() => reminderEnabled = value)),
              if (reminderEnabled) ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.alarm_outlined), title: Text(reminderAt == null ? l10n.chooseReminderTime : TimeOfDay.fromDateTime(reminderAt!).format(context)), onTap: () async { final picked = await showTimePicker(context: context, initialTime: reminderAt == null ? const TimeOfDay(hour: 9, minute: 0) : TimeOfDay.fromDateTime(reminderAt!)); if (picked != null) setSheetState(() => reminderAt = DateTime(dueDate.year, dueDate.month, dueDate.day, picked.hour, picked.minute)); }),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final parsedAmount = double.tryParse(amount.text);
                  if (parsedAmount == null || parsedAmount <= 0) { _message(l10n.enterAmountGreaterThanZero); return; }
                  if (reminderEnabled && reminderAt == null) { _message(l10n.chooseReminderTimeValidation); return; }
                  try {
                    await onSave(name: name.text, amount: parsedAmount, dueDate: dueDate, reminderEnabled: reminderEnabled, reminderAt: reminderAt, accountId: accountId, paid: paid);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  } catch (error) {
                    _message(userFacingError(error));
                  }
                },
                child: Text(l10n.save),
              ),
            ]),
          ),
        ),
      ),
    );
  }
  Future<void> _addSubscription(FinanceSnapshot snapshot) async {
    final l10n = AppLocalizations.of(context);
    if (snapshot.accounts.isEmpty) { _message(l10n.addAccountFirst); return; }
    final name = TextEditingController();
    final amount = TextEditingController();
    await showDialog<void>(context: context, builder: (dialog) => AlertDialog(title: Text(l10n.addSubscription), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: InputDecoration(labelText: l10n.nameLabel)), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.monthlyAmount))]), actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: Text(l10n.cancel)), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addSubscription(name: name.text, amount: double.parse(amount.text), nextPayment: DateTime.now().add(const Duration(days: 30)), accountId: snapshot.accounts.first.id); if (dialog.mounted) Navigator.pop(dialog); } catch (_) { _message(l10n.subscriptionSaveFailed); } }, child: Text(l10n.save))]));
  }
  Future<void> _addGoal() async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final amount = TextEditingController();
    await showDialog<void>(context: context, builder: (dialog) => AlertDialog(title: Text(l10n.addGoal), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: InputDecoration(labelText: l10n.nameLabel)), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.targetAmount))]), actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: Text(l10n.cancel)), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addGoal(name: name.text, target: double.parse(amount.text), deadline: DateTime.now().add(const Duration(days: 365))); if (dialog.mounted) Navigator.pop(dialog); } catch (_) { _message(l10n.goalSaveFailed); } }, child: Text(l10n.save))]));
  }

  Future<void> _addBudget() async {
    final l10n = AppLocalizations.of(context);
    final category = TextEditingController();
    final amount = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.addBudget),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: category, decoration: InputDecoration(labelText: l10n.categoryLabel)),
          TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.monthlyAmount)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () async {
              if (category.text.trim().isEmpty) { _message(l10n.enterCategoryName); return; }
              try {
                await ref.read(financeControllerProvider.notifier).addBudget(categoryId: category.text.trim(), amount: double.parse(amount.text));
                if (dialog.mounted) Navigator.pop(dialog);
              } catch (_) {
                _message(l10n.budgetSaveFailed);
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _editBudget(Budget budget) async {
    final l10n = AppLocalizations.of(context);
    final category = TextEditingController(text: budget.categoryId);
    final amount = TextEditingController(text: budget.amount.toStringAsFixed(0));
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.editBudgetTitle),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: category, decoration: InputDecoration(labelText: l10n.categoryLabel)),
          TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.monthlyAmount)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () async {
              if (category.text.trim().isEmpty) { _message(l10n.enterCategoryName); return; }
              try {
                await ref.read(financeControllerProvider.notifier).updateBudget(Budget(id: budget.id, categoryId: category.text.trim(), amount: double.parse(amount.text), month: budget.month));
                if (dialog.mounted) Navigator.pop(dialog);
              } catch (_) {
                _message(l10n.budgetUpdateFailed);
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _message(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
}
