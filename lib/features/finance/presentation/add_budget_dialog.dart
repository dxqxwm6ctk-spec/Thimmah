import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../l10n/app_localizations.dart';
import 'finance_controller.dart';

class AddBudgetDialog extends ConsumerStatefulWidget {
  const AddBudgetDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => const AddBudgetDialog(),
    );
  }

  @override
  ConsumerState<AddBudgetDialog> createState() => _AddBudgetDialogState();
}

class _AddBudgetDialogState extends ConsumerState<AddBudgetDialog> {
  final _amountController = TextEditingController();
  String? _selectedCategoryId;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final financeState = ref.watch(financeControllerProvider);

    return AlertDialog(
      title: Text(l10n.addBudget, style: AppTheme.sectionStyle.copyWith(fontSize: 20)),
      content: financeState.when(
        loading: () => const SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
        error: (error, _) => Text(userFacingError(error)),
        data: (snapshot) {
          if (snapshot.categories.isEmpty) {
            return Text(l10n.noCategoriesYet, style: AppTheme.bodyStyle);
          }

          _selectedCategoryId ??= snapshot.categories.first.id;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.categories, style: AppTheme.labelStyle),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategoryId,
                items: snapshot.categories
                    .map((cat) => DropdownMenuItem(
                          value: cat.id,
                          child: Text(cat.name),
                        ))
                    .toList(),
                onChanged: (val) => setState(() => _selectedCategoryId = val),
                decoration: const InputDecoration(isDense: true),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.amount,
                  hintText: '0.00',
                  suffixText: 'د.أ',
                  isDense: true,
                ),
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _isSubmitting || _selectedCategoryId == null
              ? null
              : () async {
                  final amount = double.tryParse(_amountController.text.trim());

                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.enterAmountAboveZero)),
                    );
                    return;
                  }

                  setState(() => _isSubmitting = true);
                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    await ref.read(financeControllerProvider.notifier).addBudget(
                          categoryId: _selectedCategoryId!,
                          amount: amount,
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
