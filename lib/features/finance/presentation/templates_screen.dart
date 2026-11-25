import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../l10n/app_localizations.dart';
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
  AppLocalizations get l10n => AppLocalizations.of(context);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeControllerProvider);
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.templates)),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(userFacingError(error))),
        data: (snapshot) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            if (snapshot.accounts.isNotEmpty) ...[_addTemplateButton(brightness, snapshot), const SizedBox(height: 12)],
            if (snapshot.templates.isEmpty)
              Padding(padding: EdgeInsets.all(24), child: Center(child: Text(l10n.noTemplatesYet)))
            else
              ...snapshot.templates.map((template) => Card(
                child: ListTile(
                  leading: Icon(template.type == FinanceTransactionType.expense ? Icons.arrow_upward : Icons.arrow_downward, color: template.type == FinanceTransactionType.expense ? AppTheme.negativeOn(brightness) : AppTheme.positiveOn(brightness)),
                  title: Text(template.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: Text(template.note.isEmpty ? formatMoney(template.amount) : '${formatMoney(template.amount)} • ${template.note}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                  trailing: IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(template.id), tooltip: l10n.deleteTemplate),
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
            Text(l10n.addTemplate, style: AppTheme.bodyStyle.copyWith(color: AppTheme.brassOn(brightness), fontWeight: FontWeight.w600)),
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
          title: Text(l10n.addTemplate),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: InputDecoration(labelText: l10n.templateName)),
              const SizedBox(height: 10),
              TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.amount)),
              const SizedBox(height: 10),
              TextField(controller: note, decoration: InputDecoration(labelText: l10n.noteOptional)),
              const SizedBox(height: 12),
              SegmentedButton<FinanceTransactionType>(
                segments: [
                  ButtonSegment(value: FinanceTransactionType.expense, label: Text(l10n.typeExpense)),
                  ButtonSegment(value: FinanceTransactionType.income, label: Text(l10n.typeIncome)),
                ],
                selected: {type},
                onSelectionChanged: (value) => setDialogState(() => type = value.first),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: Text(l10n.cancel)),
            FilledButton(
              onPressed: () async {
                final parsedAmount = double.tryParse(amount.text);
                if (parsedAmount == null || parsedAmount <= 0) { _message(l10n.enterAmountAboveZero); return; }
                try {
                  await ref.read(financeControllerProvider.notifier).addTemplate(name: name.text, amount: parsedAmount, type: type, categoryId: type == FinanceTransactionType.expense ? 'other' : 'income', accountId: accountId, note: note.text);
                  if (dialog.mounted) Navigator.pop(dialog);
                } catch (error) {
                  _message(userFacingError(error));
                }
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  void _message(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
}
