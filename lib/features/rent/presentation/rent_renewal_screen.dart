import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/rent_models.dart';
import '../domain/shared_rent.dart';
import 'rent_controller.dart';
import 'rent_ui.dart';
import 'shared_rent_controller.dart';

/// تجديد العقد (V7) — مقارنة جنباً إلى جنب لا نموذج جديد: فقط ما يتغيّر
/// بخط عريض، الأثر السنوي محسوب للمستأجر، والعرض المضاد زرّ أساسي حتى
/// يجري التفاوض داخل السجل بدل الهاتف.
///
/// [requestId] = `new` → المؤجّر يكتب اقتراحاً جديداً.
class RentRenewalScreen extends ConsumerStatefulWidget {
  const RentRenewalScreen({super.key, required this.contractId, required this.requestId, this.answeringRequestId});
  final String contractId;
  final String requestId;

  /// طلب «رغبة بالتجديد» من المستأجر يُغلق تلقائياً بإرسال هذا الاقتراح.
  final String? answeringRequestId;
  @override
  ConsumerState<RentRenewalScreen> createState() => _RentRenewalScreenState();
}

class _RentRenewalScreenState extends ConsumerState<RentRenewalScreen> {
  final rent = TextEditingController();
  final deposit = TextEditingController();
  final note = TextEditingController();
  int months = 12;
  DateTime? respondBy;
  bool busy = false;
  bool _prefilled = false;

  AppLocalizations get l => AppLocalizations.of(context);

  @override
  void dispose() {
    rent.dispose();
    deposit.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final contract = ref.watch(rentControllerProvider).valueOrNull?.where((item) => item.id == widget.contractId).firstOrNull;
    final state = ref.watch(sharedRentControllerProvider).valueOrNull;
    final shared = state?.contract(contract?.sharedContractId);
    if (contract == null || shared == null || state == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l.rentNotLinked)));
    }
    if (widget.requestId == 'new') return _proposeForm(context, b, contract, shared);
    final request = state.requests(shared.id).where((item) => item.id == widget.requestId).firstOrNull;
    if (request == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l.rentOfferNotFound)));
    }
    return _offer(context, b, contract, shared, state, request);
  }

  // ── عرض الاقتراح ────────────────────────────────────────────────

  Widget _offer(BuildContext context, Brightness b, RentContract contract, SharedRentContract shared, SharedRentState state, RentRequest request) {
    final tenantSide = shared.tenantUserId == state.uid;
    final proposed = request.renewalRent ?? contract.monthlyRent;
    final monthsProposed = request.renewalMonths ?? 12;
    final change = contract.monthlyRent <= 0 ? 0.0 : (proposed - contract.monthlyRent) / contract.monthlyRent;
    final yearly = (proposed - contract.monthlyRent) * 12;
    final landlord = shared.landlordName.trim().split(RegExp(r'\s+')).first;
    final open = request.status == RentRequestStatus.open || request.status == RentRequestStatus.countered;
    final changeColor = yearly > 0 ? AppTheme.negativeOn(b) : AppTheme.positiveOn(b);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
                children: [
                  Text(
                    tenantSide ? l.rentRenewalOfferFrom(landlord) : l.rentYourRenewalOffer,
                    style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: rentBrass(b)),
                  ),
                  const SizedBox(height: 6),
                  Text(l.rentRenewTitle(contract.propertyName), style: AppTheme.titleStyle.copyWith(fontSize: 26)),
                  const SizedBox(height: 14),
                  RentCard(
                    radius: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Column(
                      children: [
                        _diffRow(b, '', l.rentCurrent, l.rentProposed, header: true),
                        _diffRow(b, l.rentRentRow, rentAmount(contract.monthlyRent), rentAmount(proposed), note: change.abs() < 0.001 ? null : '${change > 0 ? '+' : '−'}${(change.abs() * 100).round()}%', noteColor: changeColor),
                        _diffRow(b, l.rentStarts, '—', request.renewalStart == null ? '—' : '${rentShortDate(request.renewalStart!)} ${request.renewalStart!.year}'),
                        _diffRow(b, l.rentDuration, rentMonthsLabel(contract.durationMonths), rentMonthsLabel(monthsProposed)),
                        _diffRow(b, l.rentDeposit, rentAmount(contract.deposit), rentAmount(request.renewalDeposit ?? contract.deposit), last: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (yearly.abs() > 0.001)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(color: rentSoftFill(b), borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l.rentYearlyDifference,
                              style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: rentSecondaryText(b)),
                            ),
                          ),
                          Text(
                            '${yearly > 0 ? '+' : '−'}${rentAmount(yearly.abs())} $rentCurrency',
                            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, color: changeColor),
                          ),
                        ],
                      ),
                    ),
                  if (request.description.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.format_quote_rounded, size: 18, color: rentMutedText(b)),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(request.description, style: AppTheme.bodyStyle.copyWith(fontSize: 14, height: 1.7, color: rentSecondaryText(b))),
                        ),
                      ],
                    ),
                  ],
                  if (request.counterRent != null) ...[
                    const SizedBox(height: 14),
                    RentYourTurnCard(
                      padding: const EdgeInsets.all(14),
                      child: Text(tenantSide ? l.rentYouProposedCounter('${rentAmount(request.counterRent!)} $rentCurrency', landlord) : '${l.rentTenantProposes('${rentAmount(request.counterRent!)} $rentCurrency')}${request.reply.isEmpty ? '' : ' — «${request.reply}»'}', style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
                    ),
                  ],
                  if (request.respondBy != null && open) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(Icons.hourglass_top_rounded, size: 18, color: rentBrass(b)),
                        const SizedBox(width: 9),
                        Text(
                          l.rentReplyBy(rentDayMonth(request.respondBy!)),
                          style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: rentSecondaryText(b)),
                        ),
                      ],
                    ),
                  ],
                  if (!open) ...[const SizedBox(height: 14), RentInfoNote.text(request.status == RentRequestStatus.accepted ? Icons.task_alt_rounded : Icons.info_outline_rounded, request.status == RentRequestStatus.accepted ? l.rentRenewalAcceptedNote : l.rentOfferClosed)],
                ],
              ),
            ),
            if (open)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
                child: tenantSide
                    ? Column(
                        children: [
                          RentPrimaryButton(label: l.rentAcceptRenewal, busy: busy, onPressed: () => _run(() => ref.read(sharedRentControllerProvider.notifier).acceptRenewal(request), pop: true)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: RentOutlineButton(label: l.rentProposeOtherAmount, strong: true, onPressed: busy ? null : () => _counter(request)),
                              ),
                              const SizedBox(width: 9),
                              SizedBox(
                                width: 100,
                                child: RentOutlineButton(label: l.rentDecline, onPressed: busy ? null : () => _run(() => ref.read(sharedRentControllerProvider.notifier).respond(request, RentRequestStatus.rejected), pop: true)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l.rentAcceptCreatesPayments(rentPaymentsLabel(monthsProposed)),
                            style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w400, color: rentMutedText(b)),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          if (request.counterRent != null) ...[RentPrimaryButton(label: l.rentAdoptAndResend(rentAmount(request.counterRent!)), busy: busy, onPressed: () => _adoptCounter(contract, request)), const SizedBox(height: 10)],
                          RentOutlineButton(
                            label: l.rentWithdrawOffer,
                            onPressed: busy ? null : () => _run(() => ref.read(sharedRentControllerProvider.notifier).respond(request, RentRequestStatus.rejected, reply: l.rentWithdrawnReply), pop: true),
                          ),
                        ],
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _diffRow(Brightness b, String label, String current, String proposed, {bool header = false, bool last = false, String? note, Color? noteColor}) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: last ? null : Border(bottom: BorderSide(color: rentSoftFill(b))),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 12,
          child: Text(
            label,
            style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: rentSecondaryText(b)),
          ),
        ),
        Expanded(
          flex: 10,
          child: Text(
            current,
            style: header ? AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: rentMutedText(b)) : AppTheme.bodyStyle.copyWith(fontSize: 14, color: rentMutedText(b)),
          ),
        ),
        Expanded(
          flex: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                proposed,
                style: header ? AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: rentBrass(b)) : AppTheme.bodyStyle.copyWith(fontSize: proposed != current ? 16 : 14, fontWeight: proposed != current ? FontWeight.w700 : FontWeight.w600),
              ),
              if (note != null)
                Text(
                  note,
                  style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: noteColor),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  // ── اقتراح جديد (المؤجّر) ───────────────────────────────────────

  Widget _proposeForm(BuildContext context, Brightness b, RentContract contract, SharedRentContract shared) {
    if (!_prefilled) {
      _prefilled = true;
      rent.text = contract.monthlyRent.toStringAsFixed(2);
      deposit.text = contract.deposit.toStringAsFixed(2);
      respondBy = contract.endDate.subtract(const Duration(days: 45)).isAfter(DateTime.now()) ? contract.endDate.subtract(const Duration(days: 45)) : DateTime.now().add(const Duration(days: 14));
    }
    final start = DateTime(contract.endDate.year, contract.endDate.month + 1);
    return Scaffold(
      appBar: AppBar(title: Text(l.rentProposeRenewal, style: AppTheme.titleStyle.copyWith(fontSize: 22))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
                children: [
                  Text(l.rentRenewalIntro('${rentDayMonth(contract.endDate)} ${contract.endDate.year}', '${rentDayMonth(start)} ${start.year}'), style: AppTheme.bodyStyle.copyWith(fontSize: 14, height: 1.7, color: rentSecondaryText(b))),
                  const SizedBox(height: 16),
                  RentFieldLabel(l.rentProposedMonthly),
                  RentAmountField(controller: rent),
                  const SizedBox(height: 14),
                  RentFieldLabel(l.rentDuration),
                  RentChoicePills<int>(values: const [6, 12, 24], selected: months, label: rentMonthsLabel, onSelected: (value) => setState(() => months = value)),
                  const SizedBox(height: 14),
                  RentFieldLabel(l.rentDeposit),
                  TextField(
                    controller: deposit,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(suffixText: rentCurrency),
                  ),
                  const SizedBox(height: 14),
                  RentFieldLabel(l.rentReplyDeadline),
                  RentPickerField(
                    text: respondBy == null ? l.rentPickDate : '${rentDayMonth(respondBy!)} ${respondBy!.year}',
                    leading: Icons.hourglass_top_rounded,
                    onTap: () async {
                      final picked = await pickRentDate(context, respondBy ?? DateTime.now().add(const Duration(days: 14)), first: DateTime.now());
                      if (picked != null) setState(() => respondBy = picked);
                    },
                  ),
                  const SizedBox(height: 14),
                  RentFieldLabel(l.rentMessageToTenant, optional: true),
                  TextField(
                    controller: note,
                    maxLines: 2,
                    decoration: InputDecoration(hintText: l.rentRenewalNoteHint),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
              child: RentPrimaryButton(label: l.rentSendOffer, busy: busy, onPressed: () => _propose(contract, start)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _propose(RentContract contract, DateTime start, {double? rentOverride}) async {
    final value = rentOverride ?? double.tryParse(rent.text.trim().replaceAll(',', ''));
    if (value == null || value <= 0) {
      showRentError(context, FormatException(l.rentEnterProposedRent));
      return;
    }
    final depositValue = double.tryParse(deposit.text.trim().replaceAll(',', '')) ?? contract.deposit;
    await _run(() async {
      final controller = ref.read(sharedRentControllerProvider.notifier);
      await controller.createRequest(local: contract, kind: RentRequestKind.renewal, description: note.text.trim(), payload: {'rent': value, 'start': start.toIso8601String().substring(0, 10), 'months': months, 'deposit': depositValue, if (respondBy != null) 'respond_by': respondBy!.toIso8601String().substring(0, 10)});
      final answering = ref.read(sharedRentControllerProvider).valueOrNull?.requests(contract.sharedContractId).where((item) => item.id == widget.answeringRequestId).firstOrNull;
      if (answering != null && answering.isOpen) {
        await controller.respond(answering, RentRequestStatus.done, reply: l.rentOfferSentReply('${rentAmount(value)} $rentCurrency'));
      }
    }, pop: true);
  }

  Future<void> _adoptCounter(RentContract contract, RentRequest request) async {
    months = request.renewalMonths ?? 12;
    deposit.text = (request.renewalDeposit ?? contract.deposit).toStringAsFixed(2);
    note.text = request.description;
    respondBy = request.respondBy;
    await _run(() => ref.read(sharedRentControllerProvider.notifier).respond(request, RentRequestStatus.rejected, reply: l.rentReplacedReply, payload: {...request.payload, 'replaced': true}));
    if (!mounted) return;
    await _propose(contract, request.renewalStart ?? DateTime(contract.endDate.year, contract.endDate.month + 1), rentOverride: request.counterRent);
  }

  Future<void> _counter(RentRequest request) async {
    final amount = TextEditingController();
    final message = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.rentProposeOtherAmount),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.rentMonthly, suffixText: rentCurrency),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: message,
              decoration: InputDecoration(labelText: l.rentShortMessageOptional),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.rentSend)),
        ],
      ),
    );
    final value = double.tryParse(amount.text.trim());
    if (ok != true || value == null || value <= 0) return;
    await _run(() => ref.read(sharedRentControllerProvider.notifier).respond(request, RentRequestStatus.countered, reply: message.text.trim(), payload: {...request.payload, 'counter_rent': value}));
  }

  Future<void> _run(Future<void> Function() action, {bool pop = false}) async {
    setState(() => busy = true);
    try {
      await action();
      if (pop && mounted) context.pop();
    } catch (error) {
      if (mounted) showRentError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
