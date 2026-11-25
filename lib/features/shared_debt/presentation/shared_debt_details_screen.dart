import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/shared_debt.dart';
import '../domain/shared_debt_repository.dart';
import 'shared_debt_controller.dart';

class SharedDebtDetailsScreen extends ConsumerWidget {
  const SharedDebtDetailsScreen({super.key, required this.sharedDebtId});
  final String sharedDebtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final state = ref.watch(sharedDebtControllerProvider);
    final data = state.valueOrNull;
    final debt = data?.debts.where((item) => item.id == sharedDebtId).firstOrNull;

    if (debt == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('هذا الدَّين غير موجود', style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMutedOn(brightness)))),
      );
    }

    final balance = data!.balanceOf(debt);
    final payments = data.paymentsByDebtId[debt.id] ?? const [];

    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        title: Text(debt.description.isEmpty ? 'دَين مشترك' : debt.description),
        actions: [
          if (debt.isPending)
            IconButton(
              tooltip: 'دعوة الطرف الثاني',
              icon: const Icon(Icons.person_add_alt_outlined),
              onPressed: () => _inviteSheet(context, ref, debt),
            ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 40), children: [
        _balanceCard(brightness, debt, balance),
        const SizedBox(height: 18),
        if (debt.isPending) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.proBgOn(brightness),
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(color: AppTheme.proBorderOn(brightness)),
            ),
            child: Text(
              'هذا الدَّين ما زال بانتظار قبول الطرف الثاني. لا يمكن تسجيل دفعات قبل القبول.',
              style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)),
            ),
          ),
          const SizedBox(height: 18),
        ] else if (debt.isActive) ...[
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _paymentSheet(context, ref, debt, balance),
                icon: const Icon(Icons.add),
                label: const Text('تسجيل دفعة'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: balance.isSettled ? null : () => _confirmSettle(context, ref, debt),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('تسوية'),
              ),
            ),
          ]),
          const SizedBox(height: 24),
        ],
        Text('سجل الدفعات', style: AppTheme.sectionStyle),
        const SizedBox(height: 10),
        if (payments.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text('ما في دفعات بعد', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))),
          ),
        ...payments.map((payment) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: payment.isActive ? AppTheme.positiveBgOn(brightness) : AppTheme.cardBorderOn(brightness).withValues(alpha: .3),
                child: Icon(
                  payment.isActive ? Icons.check_rounded : Icons.undo_rounded,
                  color: payment.isActive ? AppTheme.positiveOn(brightness) : AppTheme.textMutedOn(brightness),
                ),
              ),
              title: Text(
                payment.note.isEmpty ? formatMoney(payment.amount) : payment.note,
                style: AppTheme.bodyStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  decoration: payment.isActive ? null : TextDecoration.lineThrough,
                ),
              ),
              subtitle: payment.createdAt == null ? null : Text(formatDate(payment.createdAt!), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
              trailing: Text(
                formatMoney(payment.amount),
                style: TextStyle(fontWeight: FontWeight.bold, color: payment.isActive ? AppTheme.positiveOn(brightness) : AppTheme.textMutedOn(brightness)),
              ),
            )),
      ]),
    );
  }

  Widget _balanceCard(Brightness brightness, SharedDebt debt, SharedDebtBalance balance) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.heroSurfaceOn(brightness),
          borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('الأصل', style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
          const SizedBox(height: 2),
          Text(formatMoney(debt.originalAmount), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness))),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('مدفوع', style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
                Text(formatMoney(balance.paid), style: AppTheme.sectionStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness))),
              ]),
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('المتبقي', style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
                Text(formatMoney(balance.remaining), style: AppTheme.sectionStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness))),
              ]),
            ),
          ]),
        ]),
      );

  Future<void> _paymentSheet(BuildContext context, WidgetRef ref, SharedDebt debt, SharedDebtBalance balance) async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    var saving = false;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 24),
        child: StatefulBuilder(
          builder: (sheetContext, setSheetState) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('تسجيل دفعة', style: AppTheme.sectionStyle.copyWith(fontSize: 20)),
            const SizedBox(height: 4),
            Text('المتبقي: ${formatMoney(balance.remaining)}', style: AppTheme.labelStyle),
            const SizedBox(height: 14),
            TextField(controller: amountController, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'المبلغ')),
            const SizedBox(height: 12),
            TextField(controller: noteController, decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)')),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final amount = double.tryParse(amountController.text);
                      if (amount == null || amount <= 0) {
                        ScaffoldMessenger.of(sheetContext).showSnackBar(const SnackBar(content: Text('المبلغ غير صالح')));
                        return;
                      }
                      setSheetState(() => saving = true);
                      try {
                        await ref.read(sharedDebtControllerProvider.notifier).addPayment(
                              sharedDebtId: debt.id,
                              amount: amount,
                              note: noteController.text,
                            );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      } on SharedDebtOverpaymentException {
                        setSheetState(() => saving = false);
                        if (sheetContext.mounted) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(const SnackBar(content: Text('المبلغ أكبر من المتبقي')));
                        }
                      } catch (_) {
                        setSheetState(() => saving = false);
                        if (sheetContext.mounted) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(const SnackBar(content: Text('تعذر تحميل البيانات')));
                        }
                      }
                    },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator()) : const Text('حفظ الدفعة'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _confirmSettle(BuildContext context, WidgetRef ref, SharedDebt debt) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('تسوية الدَّين؟'),
            content: const Text('هاد بيعلّم الدَّين كمسوّى بالكامل لكلا الطرفين. تقدر تشوف السجل بأي وقت.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
              FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('تسوية')),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    await ref.read(sharedDebtControllerProvider.notifier).settle(debt.id);
  }

  Future<void> _inviteSheet(BuildContext context, WidgetRef ref, SharedDebt debt) async {
    final emailController = TextEditingController();
    var searching = false;
    String? error;
    ({String uid, String displayName})? found;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 24),
        child: StatefulBuilder(
          builder: (sheetContext, setSheetState) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('شارك هذا الدَّين', style: AppTheme.sectionStyle.copyWith(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              'رح تُشارَك بس بيانات هذا الدَّين وسجل دفعاته — باقي بياناتك المالية تضل خاصة.',
              style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(Theme.of(sheetContext).brightness)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: emailController,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error!, style: AppTheme.labelStyle.copyWith(color: AppTheme.negativeOn(Theme.of(sheetContext).brightness))),
            ],
            if (found != null) ...[
              const SizedBox(height: 8),
              Text('وُجد: ${found!.displayName.isEmpty ? found!.uid : found!.displayName}', style: AppTheme.labelStyle),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: searching
                  ? null
                  : () async {
                      setSheetState(() {
                        searching = true;
                        error = null;
                      });
                      try {
                        if (found == null) {
                          final result = await ref.read(sharedDebtControllerProvider.notifier).findUserByEmail(emailController.text);
                          if (result == null) {
                            setSheetState(() {
                              searching = false;
                              error = 'ما في مستخدم بهذا البريد على ذمّة';
                            });
                            return;
                          }
                          setSheetState(() {
                            found = result;
                            searching = false;
                          });
                          return;
                        }
                        await ref.read(sharedDebtControllerProvider.notifier).sendInvitation(
                              sharedDebtId: debt.id,
                              inviteeUserId: found!.uid,
                            );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      } on FormatException catch (formatError) {
                        setSheetState(() {
                          searching = false;
                          error = formatError.message;
                        });
                      } catch (_) {
                        setSheetState(() {
                          searching = false;
                          error = 'تعذر تحميل البيانات';
                        });
                      }
                    },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: searching
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator())
                    : Text(found == null ? 'ابحث' : 'إرسال الدعوة'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
