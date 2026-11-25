import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart' show formatDate;
import 'finance_controller.dart';

class AddBillDialog extends ConsumerStatefulWidget {
  const AddBillDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => const AddBillDialog(),
    );
  }

  @override
  ConsumerState<AddBillDialog> createState() => _AddBillDialogState();
}

class _AddBillDialogState extends ConsumerState<AddBillDialog> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  bool _enableReminder = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.addBill, style: AppTheme.sectionStyle.copyWith(fontSize: 20)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.note,
                hintText: 'فاتورة مياه / كهرباء',
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.amount,
                hintText: '0.00',
                suffixText: 'د.أ',
                isDense: true,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.dueDate, style: AppTheme.labelStyle),
              subtitle: Text(formatDate(_dueDate), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.calendar_today_rounded),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  setState(() => _dueDate = picked);
                }
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.enableReminder, style: AppTheme.bodyStyle),
              value: _enableReminder,
              onChanged: (val) => setState(() => _enableReminder = val),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _isSubmitting
              ? null
              : () async {
                  final name = _nameController.text.trim();
                  final amount = double.tryParse(_amountController.text.trim());
                  final snapshot = ref.read(financeControllerProvider).valueOrNull;

                  if (name.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.invalidName)),
                    );
                    return;
                  }

                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.enterAmountAboveZero)),
                    );
                    return;
                  }

                  final accountId = snapshot?.accounts.firstOrNull?.id ?? '';
                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);

                  setState(() => _isSubmitting = true);
                  try {
                    await ref.read(financeControllerProvider.notifier).addBill(
                          name: name,
                          amount: amount,
                          dueDate: _dueDate,
                          accountId: accountId,
                          reminderEnabled: _enableReminder,
                        );
                    if (mounted) nav.pop();
                  } catch (e) {
                    if (mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(userFacingError(e))),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => _isSubmitting = false);
                  }
                },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
