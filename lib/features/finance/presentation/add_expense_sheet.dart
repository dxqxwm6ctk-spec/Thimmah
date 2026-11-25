import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/finance_models.dart';
import 'finance_controller.dart';

class AddExpenseSheet extends ConsumerStatefulWidget {
  const AddExpenseSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExpenseSheet(),
    );
  }

  @override
  ConsumerState<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends ConsumerState<AddExpenseSheet> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedAccountId;
  String? _selectedCategoryId;
  final DateTime _selectedDate = DateTime.now();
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
    final financeState = ref.watch(financeControllerProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.screenBgOn(brightness),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusModal)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: financeState.when(
        loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
        error: (error, _) => SizedBox(height: 200, child: Center(child: Text(userFacingError(error)))),
        data: (snapshot) {
          if (snapshot.accounts.isEmpty) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.noAccountsYet, style: AppTheme.bodyStyle),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.pop(),
                  child: Text(l10n.okay),
                ),
              ],
            );
          }

          _selectedAccountId ??= snapshot.accounts.first.id;
          if (snapshot.categories.isNotEmpty && _selectedCategoryId == null) {
            _selectedCategoryId = snapshot.categories.first.id;
          }

          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // مقبض السحب لأسفل
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.sheetHandle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // العنوان
                Text(
                  l10n.addExpenseSheetTitle,
                  style: AppTheme.titleStyle.copyWith(fontSize: 22),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // حقل المبلغ الكبير
                TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  autofocus: true,
                  textAlign: TextAlign.center,
                  style: AppTheme.figureStyle.copyWith(
                    color: AppTheme.negativeOn(brightness),
                    fontSize: 36,
                  ),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    hintStyle: AppTheme.figureStyle.copyWith(
                      color: AppTheme.textMutedOn(brightness),
                      fontSize: 36,
                    ),
                    suffixText: 'د.أ',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
                const SizedBox(height: 16),

                // اختيار الحساب
                Text(l10n.accountsTab, style: AppTheme.labelStyle),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedAccountId,
                  items: snapshot.accounts
                      .map((acc) => DropdownMenuItem(
                            value: acc.id,
                            child: Text(acc.name),
                          ))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedAccountId = val),
                  decoration: const InputDecoration(isDense: true),
                ),
                const SizedBox(height: 14),

                // اختيار التصنيف (إن وجد)
                if (snapshot.categories.isNotEmpty) ...[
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
                  const SizedBox(height: 14),
                ],

                // الملاحظة / الوصف
                Text(l10n.noteOptional, style: AppTheme.labelStyle),
                const SizedBox(height: 6),
                TextField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    hintText: l10n.note,
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 20),

                // زر الحفظ
                FilledButton.icon(
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          final parsedAmount = double.tryParse(_amountController.text.trim());
                          if (parsedAmount == null || parsedAmount <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.enterAmountAboveZero)),
                            );
                            return;
                          }

                          final targetAccount = _selectedAccountId ?? snapshot.accounts.first.id;
                          final router = GoRouter.of(context);
                          final messenger = ScaffoldMessenger.of(context);

                          setState(() => _isSubmitting = true);
                          try {
                            await ref.read(financeControllerProvider.notifier).addTransaction(
                                  type: FinanceTransactionType.expense,
                                  amount: parsedAmount,
                                  accountId: targetAccount,
                                  categoryId: _selectedCategoryId ?? '',
                                  note: _noteController.text.trim(),
                                  date: _selectedDate,
                                );
                            if (mounted) {
                              router.pop();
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
                    backgroundColor: AppTheme.negativeOn(brightness),
                  ),
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  label: Text(l10n.addExpense),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
