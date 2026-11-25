import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/entitlement/feature_gate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../shared_debt/presentation/shared_debt_controller.dart';
import '../domain/person.dart';
import 'people_controller.dart';

class PersonDetailsScreen extends ConsumerWidget {
  const PersonDetailsScreen({super.key, required this.personId});
  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final person = ref.watch(peopleControllerProvider).valueOrNull?.where((item) => item.id == personId).firstOrNull;
    if (person == null) return Scaffold(body: Center(child: Text(l10n.missingPerson)));
    return Scaffold(
      appBar: AppBar(title: Text(person.name), actions: [
        IconButton(onPressed: () => context.push('/people/$personId/edit'), icon: const Icon(Icons.edit_outlined)),
        IconButton(onPressed: () => _delete(context, ref, person), icon: const Icon(Icons.delete_outline)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 40), children: [
        AppPageHeader(person: person),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: FilledButton.icon(onPressed: () => _transactionSheet(context, ref, person, false), icon: const Icon(Icons.add), label: Text(l10n.addDebt))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton.icon(onPressed: person.isSettled ? null : () => _transactionSheet(context, ref, person, true), icon: const Icon(Icons.payments_outlined), label: Text(l10n.registerPayment))),
        ]),
        const SizedBox(height: 24),
        Text(l10n.transactionHistory, style: AppTheme.sectionStyle),
        const SizedBox(height: 10),
        if (person.transactions.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l10n.emptyTransactions))),
        ...person.transactions.map((transaction) => ListTile(
          onTap: () => _scheduleSheet(context, ref, person, transaction),
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(backgroundColor: transaction.isPositive ? AppTheme.positiveBgOn(brightness) : AppTheme.negativeBgOn(brightness), child: Icon(transaction.kind == TransactionKind.payment ? Icons.check_rounded : Icons.receipt_long_outlined, color: transaction.isPositive ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness))),
          title: Text(transaction.note, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text(_transactionSubtitle(context, transaction), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(formatMoney(transaction.signedAmount, signed: true), style: TextStyle(color: transaction.isPositive ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness), fontWeight: FontWeight.bold)),
            if (transaction.kind == TransactionKind.debt)
              IconButton(
                tooltip: l10n.shareDebtTooltip,
                icon: Icon(Icons.group_add_outlined, size: 20, color: AppTheme.textMutedOn(brightness)),
                onPressed: () => _shareDebt(context, ref, person, transaction),
              ),
          ]),
        )),
      ]),
    );
  }

  Future<void> _shareDebt(BuildContext context, WidgetRef ref, Person person, DebtTransaction transaction) async {
    if (!await requireFeature(context, ref, PremiumFeature.sharedThimmah)) return;
    if (!context.mounted) return;
    try {
      final debt = await ref.read(sharedDebtControllerProvider.notifier).createSharedDebt(
            originalAmount: transaction.amount,
            description: transaction.note,
            ownerPersonId: person.id,
          );
      if (context.mounted) context.push('/shared-debts/${debt.id}');
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).loadFailed)));
      }
    }
  }

  String _transactionSubtitle(BuildContext context, DebtTransaction transaction) {
    final l10n = AppLocalizations.of(context);
    final date = formatDate(transaction.date);
    final due = transaction.dueDate == null ? '' : ' • ${l10n.dueDate}: ${formatDate(transaction.dueDate!)}';
    final reminder = transaction.reminderEnabled ? ' • ${l10n.reminder}' : '';
    return '$date$due$reminder';
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Person person) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: Text(l10n.deletePersonTitle), content: Text(l10n.deletePersonMessage(person.name)), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)), FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete))])) ?? false;
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(peopleControllerProvider.notifier).deletePerson(person.id);
      if (context.mounted) context.go('/people');
    } on FormatException catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _transactionSheet(BuildContext context, WidgetRef ref, Person person, bool isPayment) async {
    final l10n = AppLocalizations.of(context);
    final amountController = TextEditingController();
    final noteController = TextEditingController(text: isPayment ? l10n.payment : l10n.newDebt);
    var direction = person.balance >= 0 ? DebtDirection.owedToMe : DebtDirection.owedByMe;
    DateTime? dueDate;
    DateTime? reminderAt;
    var reminderEnabled = false;
    await showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) => Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(isPayment ? l10n.registerPayment : l10n.addDebt, style: AppTheme.sectionStyle.copyWith(fontSize: 22)),
        const SizedBox(height: 16),
        if (!isPayment) SegmentedButton<DebtDirection>(segments: [ButtonSegment(value: DebtDirection.owedToMe, label: Text(l10n.debtToMe)), ButtonSegment(value: DebtDirection.owedByMe, label: Text(l10n.debtFromMe))], selected: {direction}, onSelectionChanged: (value) => setSheetState(() => direction = value.first)),
        if (!isPayment) const SizedBox(height: 12),
        Text('${l10n.remaining}: ${formatMoney(person.remainingBalance)}'),
        const SizedBox(height: 10),
        TextField(controller: amountController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.amount, suffixText: l10n.currencySuffix)),
        const SizedBox(height: 10),
        TextField(controller: noteController, decoration: InputDecoration(labelText: l10n.note)),
        if (!isPayment) ...[
          const SizedBox(height: 10),
          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.event_outlined), title: Text(dueDate == null ? l10n.chooseDate : '${l10n.dueDate}: ${formatDate(dueDate!)}'), trailing: dueDate == null ? null : IconButton(onPressed: () => setSheetState(() => dueDate = null), icon: const Icon(Icons.clear)), onTap: () async { final picked = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 3650)), initialDate: dueDate ?? DateTime.now()); if (picked != null) setSheetState(() => dueDate = picked); }),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.enableReminder), value: reminderEnabled, onChanged: (value) => setSheetState(() => reminderEnabled = value)),
          if (reminderEnabled) ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.alarm_outlined), title: Text(reminderAt == null ? l10n.chooseTime : '${l10n.reminder}: ${TimeOfDay.fromDateTime(reminderAt!).format(context)}'), onTap: () async { final date = dueDate ?? DateTime.now().add(const Duration(days: 1)); final picked = await showTimePicker(context: context, initialTime: reminderAt == null ? const TimeOfDay(hour: 9, minute: 0) : TimeOfDay.fromDateTime(reminderAt!)); if (picked != null) setSheetState(() => reminderAt = DateTime(date.year, date.month, date.day, picked.hour, picked.minute)); }),
        ],
        const SizedBox(height: 16),
        FilledButton(onPressed: () async { try { final amount = double.tryParse(amountController.text); if (amount == null || amount <= 0) throw FormatException(l10n.invalidAmount); if (reminderEnabled && reminderAt == null) throw FormatException(l10n.chooseTime); final controller = ref.read(peopleControllerProvider.notifier); if (isPayment) { await controller.addPayment(personId: person.id, amount: amount, note: noteController.text); } else { await controller.addDebt(personId: person.id, amount: amount, direction: direction, note: noteController.text, dueDate: dueDate, reminderAt: reminderAt, reminderEnabled: reminderEnabled); } if (sheetContext.mounted) Navigator.pop(sheetContext); if (isPayment && amount >= person.remainingBalance - .01 && context.mounted) await _success(context); } on FormatException catch (error) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message))); } catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.loadingError))); } }, child: Padding(padding: const EdgeInsets.all(14), child: Text(l10n.saveTransaction))),
      ])),
    )));
  }

  Future<void> _scheduleSheet(BuildContext context, WidgetRef ref, Person person, DebtTransaction transaction) async {
    final l10n = AppLocalizations.of(context);
    DateTime? dueDate = transaction.dueDate;
    DateTime? reminderAt = transaction.reminderAt;
    var enabled = transaction.reminderEnabled;
    await showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) => Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(l10n.dueDate, style: AppTheme.sectionStyle.copyWith(fontSize: 20)), ListTile(title: Text(dueDate == null ? l10n.chooseDate : formatDate(dueDate!)), trailing: dueDate == null ? null : IconButton(onPressed: () => setSheetState(() => dueDate = null), icon: const Icon(Icons.clear)), onTap: () async { final picked = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 3650)), initialDate: dueDate ?? DateTime.now()); if (picked != null) setSheetState(() => dueDate = picked); }), SwitchListTile(title: Text(l10n.enableReminder), value: enabled, onChanged: (value) => setSheetState(() => enabled = value)), if (enabled) ListTile(title: Text(reminderAt == null ? l10n.chooseTime : TimeOfDay.fromDateTime(reminderAt!).format(context)), onTap: () async { final base = dueDate ?? DateTime.now().add(const Duration(days: 1)); final picked = await showTimePicker(context: context, initialTime: reminderAt == null ? const TimeOfDay(hour: 9, minute: 0) : TimeOfDay.fromDateTime(reminderAt!)); if (picked != null) setSheetState(() => reminderAt = DateTime(base.year, base.month, base.day, picked.hour, picked.minute)); }), FilledButton(onPressed: () async { try { await ref.read(peopleControllerProvider.notifier).updateTransactionSchedule(personId: person.id, transactionId: transaction.id, dueDate: dueDate, reminderAt: reminderAt, reminderEnabled: enabled); if (sheetContext.mounted) Navigator.pop(sheetContext); } catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.loadingError))); } }, child: Text(l10n.saveTransaction))]))));
  }

  Future<void> _success(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    await showDialog<void>(context: context, builder: (context) => AlertDialog(title: Text(l10n.paymentSettled), content: Icon(Icons.check_circle, color: AppTheme.positiveOn(brightness), size: 72), actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(l10n.okay))]));
  }
}

class AppPageHeader extends StatelessWidget {
  const AppPageHeader({super.key, required this.person});
  final Person person;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final statusColor = person.isSettled ? AppTheme.textMutedOn(brightness) : person.balance >= 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness);
    return Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
      CircleAvatar(radius: 34, backgroundColor: person.color, child: Text(person.initials, style: TextStyle(fontSize: 24, color: AppTheme.textPrimaryOn(brightness), fontWeight: FontWeight.bold))),
      const SizedBox(height: 10),
      Text(person.name, style: AppTheme.sectionStyle.copyWith(fontSize: 22)),
      const SizedBox(height: 4),
      Text(person.isSettled ? l10n.settled : person.balance > 0 ? l10n.debtToMe : l10n.debtFromMe, style: AppTheme.labelStyle.copyWith(color: statusColor)),
      const SizedBox(height: 8),
      Text(formatMoney(person.remainingBalance), style: AppTheme.figureStyle.copyWith(fontSize: 26, color: statusColor)),
      const SizedBox(height: 14),
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_metric(l10n.totalDebt, person.totalDebt), _metric(l10n.totalPaid, person.totalPaid), _metric(l10n.remaining, person.remainingBalance)]),
    ])));
  }
  Widget _metric(String label, double value) => Column(children: [Text(formatMoney(value), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 12)), Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11))]);
}
