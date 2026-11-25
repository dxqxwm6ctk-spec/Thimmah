import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/person.dart';
import 'people_controller.dart';

class RegisterPaymentDialog extends ConsumerStatefulWidget {
  const RegisterPaymentDialog({super.key, required this.person});

  final Person person;

  static Future<void> show(BuildContext context, Person person) {
    return showDialog<void>(
      context: context,
      builder: (context) => RegisterPaymentDialog(person: person),
    );
  }

  @override
  ConsumerState<RegisterPaymentDialog> createState() => _RegisterPaymentDialogState();
}

class _RegisterPaymentDialogState extends ConsumerState<RegisterPaymentDialog> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;

    return AlertDialog(
      title: Text(
        l10n.registerPayment,
        style: AppTheme.sectionStyle.copyWith(fontSize: 20),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n.personName}: ${widget.person.name}',
              style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              style: AppTheme.figureStyle.copyWith(
                color: AppTheme.positiveOn(brightness),
                fontSize: 28,
              ),
              decoration: InputDecoration(
                hintText: '0.00',
                labelText: l10n.amount,
                suffixText: 'د.أ',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: l10n.note,
                hintText: 'تسديد دفعة',
                isDense: true,
              ),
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
                  final amount = double.tryParse(_amountController.text.trim());
                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.invalidAmount)),
                    );
                    return;
                  }

                  setState(() => _isSubmitting = true);
                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    final noteText = _noteController.text.trim().isEmpty ? l10n.payment : _noteController.text.trim();
                    await ref.read(peopleControllerProvider.notifier).addPayment(
                          personId: widget.person.id,
                          amount: amount,
                          note: noteText,
                        );
                    if (mounted) {
                      nav.pop();
                    }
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
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.positiveOn(brightness),
          ),
          child: Text(l10n.registerPayment),
        ),
      ],
    );
  }
}
