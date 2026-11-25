import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/presentation/finance_controller.dart';
import '../domain/rent_models.dart';
import 'rent_controller.dart';
import 'rent_ui.dart';
import 'shared_rent_controller.dart';

/// تسجيل دفعة إيجار (T7). سطر الربط هو جوهر الميزة: يقول قبل الحفظ
/// أين سيذهب المال بالضبط — الحساب والفئة — ويمكن تغييره مباشرة.
Future<void> showRentMarkPaidSheet(BuildContext context, WidgetRef ref, RentContract contract, RentPayment payment) async {
  final savedId = await showRentSheet<String>(context, builder: (_) => _MarkPaidSheet(contract: contract, payment: payment));
  if (savedId != null && context.mounted) context.push('/rent/${contract.id}/receipt/$savedId?fresh=1');
}

/// المستأجر يُبلغ المؤجّر بالدفع (V4): تُبلغ ← يؤكّد ← يصلك الإيصال.
Future<void> showRentReportSheet(BuildContext context, WidgetRef ref, RentContract contract, RentPayment payment) async {
  final sent = await showRentSheet<bool>(context, builder: (_) => _ReportSheet(contract: contract, payment: payment));
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).rentReportSent(contract.counterpartyName))));
  }
}

class _MarkPaidSheet extends ConsumerStatefulWidget {
  const _MarkPaidSheet({required this.contract, required this.payment});
  final RentContract contract;
  final RentPayment payment;
  @override
  ConsumerState<_MarkPaidSheet> createState() => _MarkPaidSheetState();
}

class _MarkPaidSheetState extends ConsumerState<_MarkPaidSheet> {
  late final amount = TextEditingController(text: widget.payment.amount.toStringAsFixed(2));
  final reference = TextEditingController();
  DateTime date = DateTime.now();
  RentPaymentMethod method = RentPaymentMethod.bankTransfer;
  String? accountId;
  bool saving = false;

  AppLocalizations get l => AppLocalizations.of(context);

  @override
  void dispose() {
    amount.dispose();
    reference.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final contract = widget.contract;
    final accounts = ref.watch(financeControllerProvider).valueOrNull?.accounts.where((item) => item.active).toList() ?? const <Account>[];
    final account = accounts.where((item) => item.id == (accountId ?? contract.accountId)).firstOrNull ?? accounts.firstOrNull;
    final today = DateTime.now();
    final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      RentSheetHeader(title: contract.isLandlord ? l.rentRecordRentPayment : l.rentRecordPayment, subtitle: '${contract.propertyName} · ${rentMonthName(widget.payment.period)}'),
      const SizedBox(height: 15),
      RentFieldLabel(contract.isLandlord ? l.rentAmountReceived : l.rentAmountPaid),
      RentAmountField(controller: amount, color: contract.isLandlord ? AppTheme.positiveOn(b) : AppTheme.negativeOn(b)),
      const SizedBox(height: 15),
      RentFieldLabel(l.rentPaymentDate),
      RentPickerField(
        text: isToday ? l.rentTodayDate(rentDayMonth(date)) : '${rentDayMonth(date)} ${date.year}',
        leading: Icons.event_outlined,
        trailing: null,
        onTap: () async {
          final picked = await pickRentDate(context, date, last: DateTime.now());
          if (picked != null) setState(() => date = picked);
        },
      ),
      const SizedBox(height: 15),
      RentFieldLabel(l.rentPaymentMethod),
      RentChoicePills<RentPaymentMethod>(values: RentPaymentMethod.values, selected: method, label: paymentMethodLabel, onSelected: (value) => setState(() => method = value)),
      const SizedBox(height: 15),
      RentFieldLabel(l.rentReferenceNumber, optional: true),
      TextField(controller: reference, decoration: InputDecoration(hintText: l.rentReferenceHint)),
      const SizedBox(height: 15),
      RentCard(
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        onTap: accounts.length < 2 ? null : () => _pickAccount(context, accounts),
        child: Row(children: [
          RentIconTile(icon: Icons.sync_alt_rounded, color: contract.isLandlord ? AppTheme.positiveOn(b) : AppTheme.negativeOn(b), background: contract.isLandlord ? AppTheme.positiveBgOn(b) : AppTheme.negativeBgOn(b), size: 36, radius: 10, iconSize: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(contract.isLandlord ? l.rentGoesToIncome : l.rentGoesToExpense, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: AppTheme.textPrimaryOn(b))),
              const SizedBox(height: 2),
              Text(account == null ? l.rentAddAccountFirst : l.rentAccountCategory(account.name, contract.isLandlord ? rentIncomeCategoryName : rentExpenseCategoryName), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w400, color: account == null ? AppTheme.negativeOn(b) : rentMutedText(b))),
            ]),
          ),
          if (accounts.length > 1) Icon(Icons.expand_more_rounded, size: 19, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
        ]),
      ),
      const SizedBox(height: 16),
      RentPrimaryButton(label: l.rentConfirmPayment, busy: saving, onPressed: account == null ? null : () => _save(account.id)),
    ]);
  }

  Future<void> _pickAccount(BuildContext context, List<Account> accounts) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          for (final item in accounts) ListTile(leading: const Icon(Icons.account_balance_wallet_outlined), title: Text(item.name), onTap: () => Navigator.pop(sheetContext, item.id)),
        ]),
      ),
    );
    if (picked != null) setState(() => accountId = picked);
  }

  Future<void> _save(String account) async {
    final value = double.tryParse(amount.text.trim().replaceAll(',', ''));
    if (value == null || value <= 0) {
      showRentError(context, FormatException(l.rentEnterValidAmount));
      return;
    }
    setState(() => saving = true);
    try {
      final saved = await ref.read(rentControllerProvider.notifier).markPaid(contractId: widget.contract.id, paymentId: widget.payment.id, amount: value, paidAt: date, method: method, reference: reference.text, accountId: account);
      // عقد مرتبط: الدفعة تنعكس عند المستأجر كمؤكّدة مع إيصالها.
      final fresh = ref.read(rentControllerProvider.notifier).byId(widget.contract.id);
      if (fresh != null && fresh.isShared && fresh.isLandlord) {
        await ref.read(sharedRentControllerProvider.notifier).pushLandlordPayment(fresh, saved);
      }
      if (mounted) Navigator.of(context).pop(saved.id);
    } catch (error) {
      if (mounted) showRentError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.contract, required this.payment});
  final RentContract contract;
  final RentPayment payment;
  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  late final amount = TextEditingController(text: widget.payment.amount.toStringAsFixed(2));
  final reference = TextEditingController();
  RentPaymentMethod method = RentPaymentMethod.cliq;
  File? proof;
  bool sending = false;

  AppLocalizations get l => AppLocalizations.of(context);

  String get landlord => widget.contract.counterpartyName.trim().split(RegExp(r'\s+')).first;

  @override
  void dispose() {
    amount.dispose();
    reference.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      RentSheetHeader(title: l.rentReportTo(landlord), subtitle: '${widget.contract.propertyName} · ${rentMonthName(widget.payment.period)}'),
      const SizedBox(height: 15),
      _steps(b),
      const SizedBox(height: 15),
      RentFieldLabel(l.rentAmountPaid),
      RentAmountField(controller: amount, color: AppTheme.negativeOn(b)),
      const SizedBox(height: 15),
      RentFieldLabel(l.rentPaymentMethod),
      RentChoicePills<RentPaymentMethod>(values: RentPaymentMethod.values, selected: method, label: paymentMethodLabel, onSelected: (value) => setState(() => method = value)),
      const SizedBox(height: 15),
      RentFieldLabel(l.rentReferenceNumber, optional: true),
      TextField(controller: reference, decoration: InputDecoration(hintText: l.rentReferenceHint)),
      const SizedBox(height: 15),
      RentFieldLabel(l.rentPaymentProof),
      Row(children: [
        if (proof != null) ...[
          Expanded(
            child: RentCard(
              radius: 12,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(5), child: Image.file(proof!, width: 34, height: 44, fit: BoxFit.cover)),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.rentTransferScreenshot, style: AppTheme.labelStyle.copyWith(color: AppTheme.textPrimaryOn(b))),
                    if (reference.text.isNotEmpty) Text(l.rentReference(reference.text), style: AppTheme.labelStyle.copyWith(fontSize: 11, color: rentMutedText(b))),
                  ]),
                ),
                IconButton(visualDensity: VisualDensity.compact, onPressed: () => setState(() => proof = null), icon: Icon(Icons.close_rounded, size: 18, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive)),
              ]),
            ),
          ),
          const SizedBox(width: 9),
        ],
        if (proof == null)
          Expanded(child: RentDashedAttach(icon: Icons.add_a_photo_outlined, label: l.rentAttachScreenshot, hint: l.rentOptional, onTap: _pickProof))
        else
          RentDashedIcon(onTap: _pickProof),
      ]),
      const SizedBox(height: 15),
      RentInfoNote.text(Icons.sync_alt_rounded, l.rentReportNote(landlord)),
      const SizedBox(height: 15),
      RentPrimaryButton(label: l.rentSendTo(landlord), busy: sending, onPressed: _send),
    ]);
  }

  Widget _steps(Brightness b) {
    Widget step(int number, String label, bool active) => Expanded(
      child: Column(children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: active ? AppTheme.textPrimaryOn(b) : null, border: active ? null : Border.all(color: rentPillBorder(b), width: 1.5)),
          child: Text('$number', style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: active ? AppTheme.cardBgOn(b) : rentMutedText(b))),
        ),
        const SizedBox(height: 6),
        Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? AppTheme.textPrimaryOn(b) : rentMutedText(b))),
      ]),
    );
    Widget line() => Expanded(child: Container(height: 2, margin: const EdgeInsets.only(bottom: 22), color: rentPillBorder(b)));
    return Row(children: [step(1, l.rentStepReport, true), line(), step(2, l.rentStepConfirms(landlord), false), line(), step(3, l.rentStepReceipt, false)]);
  }

  Future<void> _pickProof() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.photo_camera_outlined), title: Text(l.rentTakePhoto), onTap: () => Navigator.pop(sheetContext, ImageSource.camera)),
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: Text(l.rentFromGallery), onTap: () => Navigator.pop(sheetContext, ImageSource.gallery)),
        ]),
      ),
    );
    if (source == null) return;
    final image = await ImagePicker().pickImage(source: source, imageQuality: 75, maxWidth: 1600);
    if (image != null) setState(() => proof = File(image.path));
  }

  Future<void> _send() async {
    final value = double.tryParse(amount.text.trim().replaceAll(',', ''));
    if (value == null || value <= 0) {
      showRentError(context, FormatException(l.rentEnterValidAmount));
      return;
    }
    setState(() => sending = true);
    try {
      await ref.read(sharedRentControllerProvider.notifier).reportPayment(local: widget.contract, payment: widget.payment, amount: value, paidAt: DateTime.now(), method: method, reference: reference.text.trim(), proof: proof);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) showRentError(context, error);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }
}

/// مربّع "إضافة صورة" متقطّع صغير بجانب مرفق موجود.
class RentDashedIcon extends StatelessWidget {
  const RentDashedIcon({super.key, required this.onTap, this.icon = Icons.add_a_photo_outlined, this.size = 64});
  final VoidCallback onTap;
  final IconData icon;
  final double size;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: b == Brightness.dark ? AppTheme.darkCardBorder : const Color(0xFFCFC7B8))),
        child: Icon(icon, size: 22, color: rentBrass(b)),
      ),
    );
  }
}
