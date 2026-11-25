import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/account_reconciliation.dart';
import 'finance_controller.dart';

class ReconciliationScreen extends ConsumerStatefulWidget {
  const ReconciliationScreen({super.key, this.accountId});

  final String? accountId;

  @override
  ConsumerState<ReconciliationScreen> createState() => _ReconciliationScreenState();
}

class _ReconciliationScreenState extends ConsumerState<ReconciliationScreen> {
  late String _selectedAccountId;
  late TextEditingController _actualBalanceController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedAccountId = widget.accountId ?? '';
    _actualBalanceController = TextEditingController();
  }

  @override
  void dispose() {
    _actualBalanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final financeState = ref.watch(financeControllerProvider);

    return financeState.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(body: Center(child: Text(userFacingError(error)))),
      data: (snapshot) {
        if (snapshot.accounts.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.reconcileBalanceTitle)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(l10n.noAccountsYet, style: AppTheme.bodyStyle),
              ),
            ),
          );
        }

        if (_selectedAccountId.isEmpty || !snapshot.accounts.any((a) => a.id == _selectedAccountId)) {
          _selectedAccountId = snapshot.accounts.first.id;
        }

        final account = snapshot.accounts.firstWhere((a) => a.id == _selectedAccountId);
        final recordedBalance = snapshot.balanceFor(_selectedAccountId);

        final actualText = _actualBalanceController.text.trim();
        final actualBalance = double.tryParse(actualText) ?? recordedBalance;
        final diff = computeReconciliationDiff(
          finance: snapshot,
          accountId: _selectedAccountId,
          actualBalance: actualBalance,
        );

        return AppPage(
          title: l10n.reconcileBalanceTitle,
          subtitle: account.name,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // اختيار الحساب
              Text(l10n.selectAccount, style: AppTheme.sectionStyle),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedAccountId,
                items: snapshot.accounts
                    .map((acc) => DropdownMenuItem(
                          value: acc.id,
                          child: Text(acc.name),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedAccountId = val;
                      _actualBalanceController.clear();
                    });
                  }
                },
                decoration: const InputDecoration(isDense: true),
              ),
              const SizedBox(height: 24),

              // بطاقة الرصيد المسجل والفعلي (Hero card style)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.heroSurfaceOn(brightness),
                  borderRadius: BorderRadius.circular(AppTheme.radiusHero),
                  boxShadow: AppTheme.cardShadowOn(brightness),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.recordedBalanceLabel,
                      style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatMoney(recordedBalance),
                      style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 32),
                    ),
                    const SizedBox(height: 16),
                    Divider(color: AppTheme.heroMutedOn(brightness).withValues(alpha: .2)),
                    const SizedBox(height: 16),
                    Text(
                      l10n.actualBalanceLabel,
                      style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness)),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _actualBalanceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 24, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        hintText: recordedBalance.toStringAsFixed(2),
                        hintStyle: TextStyle(color: AppTheme.heroMutedOn(brightness)),
                        filled: true,
                        fillColor: AppTheme.heroSurfaceOn(brightness) == AppTheme.paper
                            ? AppTheme.whiteSurface
                            : AppTheme.darkCardBg,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ملخص الفرق وقيد التسوية المتوقع
              if (!diff.isBalanced) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: diff.difference > 0 ? AppTheme.positiveBgOn(brightness) : AppTheme.negativeBgOn(brightness),
                    borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                    border: Border.all(
                      color: diff.difference > 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        diff.difference > 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                        color: diff.difference > 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              diff.difference > 0 ? l10n.reconcileIncomeAdjustment : l10n.reconcileExpenseAdjustment,
                              style: AppTheme.bodyStyle.copyWith(
                                fontWeight: FontWeight.bold,
                                color: diff.difference > 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.reconcileAdjustmentDetails(formatMoney(diff.adjustmentAmount)),
                              style: AppTheme.labelStyle,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // زر الحفظ والتأكيد
              FilledButton.icon(
                onPressed: _isSubmitting || diff.isBalanced
                    ? null
                    : () async {
                        setState(() => _isSubmitting = true);
                        final messenger = ScaffoldMessenger.of(context);
                        final router = GoRouter.of(context);
                        try {
                          await ref.read(financeControllerProvider.notifier).reconcileAccount(
                                accountId: _selectedAccountId,
                                actualBalance: actualBalance,
                              );
                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(l10n.reconciliationSuccessMessage)),
                            );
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
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(l10n.confirmReconciliationButton),
              ),
            ],
          ),
        );
      },
    );
  }
}
