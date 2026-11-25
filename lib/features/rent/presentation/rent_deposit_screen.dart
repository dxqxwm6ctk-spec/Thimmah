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

/// تسوية التأمين (V8) — أكثر لحظة خلافية بالإيجار، مفصّلة بنوداً: كل
/// خصم يحتاج دليلاً أو بنداً بالعقد، والمستأجر يعترض على بند واحد بدل
/// التسوية كلها. [requestId] = `new` → المؤجّر يجهّز التسوية.
class RentDepositScreen extends ConsumerStatefulWidget {
  const RentDepositScreen({super.key, required this.contractId, required this.requestId});
  final String contractId;
  final String requestId;
  @override
  ConsumerState<RentDepositScreen> createState() => _RentDepositScreenState();
}

class _RentDepositScreenState extends ConsumerState<RentDepositScreen> {
  final deductions = <DepositDeduction>[];
  bool busy = false;

  AppLocalizations get l => AppLocalizations.of(context);

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final contract = ref.watch(rentControllerProvider).valueOrNull?.where((item) => item.id == widget.contractId).firstOrNull;
    final state = ref.watch(sharedRentControllerProvider).valueOrNull;
    final shared = state?.contract(contract?.sharedContractId);
    if (contract == null || shared == null || state == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.rentNotLinked)));
    final request = widget.requestId == 'new' ? null : state.requests(shared.id).where((item) => item.id == widget.requestId).firstOrNull;
    final items = request?.deductions ?? deductions;
    final total = items.fold(0.0, (sum, item) => sum + item.amount);
    final refund = (shared.deposit - total).clamp(0.0, double.infinity);
    final tenantSide = shared.tenantUserId == state.uid;
    final open = request != null && (request.status == RentRequestStatus.open || request.status == RentRequestStatus.disputed);
    final landlord = shared.landlordName.trim().split(RegExp(r'\s+')).first;

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.rentDepositSettlement, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
          Text('${contract.propertyName} · ${contract.endDate.isBefore(DateTime.now()) ? l.rentContractEnded : l.rentContractEnds} ${rentShortDate(contract.endDate)}', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
        ]),
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(22, 4, 22, 20), children: [
              RentHero(children: [
                RentHeroLabel(tenantSide ? l.rentRefundToYou : l.rentRefundToTenant),
                const SizedBox(height: 6),
                RentHeroAmount(rentAmount(refund), color: AppTheme.healthBadgeGreen),
                const RentHeroDivider(),
                Text(l.rentOutOfDeposit('${rentAmount(shared.deposit)} $rentCurrency'), style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: AppTheme.heroMutedOn(b))),
              ]),
              const SizedBox(height: 14),
              Text(l.rentDeductions, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              RentCard(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
                child: Column(children: [
                  if (items.isEmpty)
                    Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(l.rentNoDeductions, style: AppTheme.labelStyle.copyWith(color: rentMutedText(b)))),
                  for (final (index, item) in items.indexed) _deductionRow(b, item, index, request),
                  if (items.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(children: [
                        Expanded(child: Text(l.rentDeductionsTotal, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600))),
                        Text(rentAmount(total), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
                      ]),
                    ),
                ]),
              ),
              if (request == null) ...[
                const SizedBox(height: 10),
                TextButton.icon(onPressed: () => _addDeduction(context), icon: const Icon(Icons.add_rounded), label: Text(l.rentAddDeduction)),
              ],
              if (request != null) ...[
                const SizedBox(height: 14),
                RentInfoNote.text(Icons.history_rounded, l.rentDeductionsAddedBy(tenantSide ? landlord : l.rentYou, request.createdAt == null ? '' : '${rentDayMonth(request.createdAt!.toLocal())} ${request.createdAt!.year}')),
              ],
              if (request?.status == RentRequestStatus.disputed && request?.disputedIndex != null) ...[
                const SizedBox(height: 14),
                RentYourTurnCard(
                  padding: const EdgeInsets.all(14),
                  child: Text('${l.rentObjectionTo(items.elementAtOrNull(request!.disputedIndex!)?.title ?? '')}${request.reply.isEmpty ? '' : ': «${request.reply}»'}', style: AppTheme.bodyStyle.copyWith(fontSize: 14, height: 1.6)),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                request?.status == RentRequestStatus.accepted
                    ? l.rentSettlementDone
                    : tenantSide
                        ? l.rentSettlementTenantNote
                        : l.rentSettlementLandlordNote,
                style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.7, color: rentMutedText(b)),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
            child: request == null
                ? RentPrimaryButton(label: l.rentSendSettlement, busy: busy, onPressed: () => _run(() => ref.read(sharedRentControllerProvider.notifier).createRequest(local: contract, kind: RentRequestKind.deposit, payload: {'deductions': deductions.map((item) => item.toJson()).toList()}), pop: true))
                : !open
                    ? const SizedBox.shrink()
                    : tenantSide
                        ? Column(children: [
                            RentPrimaryButton(label: l.rentApproveAndReceive(rentAmount(refund)), busy: busy, onPressed: () => _run(() => ref.read(sharedRentControllerProvider.notifier).approveDeposit(request), pop: true)),
                            if (items.isNotEmpty) ...[const SizedBox(height: 10), RentOutlineButton(label: l.rentObjectToItem, strong: true, onPressed: busy ? null : () => _dispute(context, request, items))],
                          ])
                        : request.status == RentRequestStatus.disputed && request.disputedIndex != null
                            ? RentPrimaryButton(label: l.rentDropAndResend, busy: busy, onPressed: () => _dropDisputed(contract, request, items))
                            : const SizedBox.shrink(),
          ),
        ]),
      ),
    );
  }

  Widget _deductionRow(Brightness b, DepositDeduction item, int index, RentRequest? request) {
    final disputed = request?.status == RentRequestStatus.disputed && request?.disputedIndex == index;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: rentSoftFill(b)))),
      child: Row(children: [
        RentIconTile(icon: disputed ? Icons.flag_outlined : Icons.receipt_long_outlined, color: disputed ? AppTheme.negativeOn(b) : (b == Brightness.dark ? AppTheme.darkIconInactive : const Color(0xFF8A8175)), background: disputed ? AppTheme.negativeBgOn(b) : rentSoftFill(b), radius: 9, iconSize: 19),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.title, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w500)),
            if (item.evidence.isNotEmpty) Text(item.evidence, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: rentMutedText(b))),
          ]),
        ),
        Text(rentAmount(-item.amount), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.negativeOn(b))),
        if (request == null) IconButton(visualDensity: VisualDensity.compact, icon: Icon(Icons.close_rounded, size: 18, color: rentMutedText(b)), onPressed: () => setState(() => deductions.removeAt(index))),
      ]),
    );
  }

  Future<void> _addDeduction(BuildContext context) async {
    final title = TextEditingController();
    final amount = TextEditingController();
    final evidence = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.rentDepositDeduction),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: title, autofocus: true, decoration: InputDecoration(labelText: l.rentItem, hintText: l.rentItemHint)),
          const SizedBox(height: 10),
          TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l.rentAmountLabel, suffixText: rentCurrency)),
          const SizedBox(height: 10),
          TextField(controller: evidence, decoration: InputDecoration(labelText: l.rentEvidence, hintText: l.rentEvidenceHint)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.rentAddAction)),
        ],
      ),
    );
    final value = double.tryParse(amount.text.trim());
    if (ok != true) return;
    if (title.text.trim().isEmpty || value == null || value <= 0) {
      if (context.mounted) showRentError(context, FormatException(l.rentEnterItemAndAmount));
      return;
    }
    if (evidence.text.trim().isEmpty) {
      if (context.mounted) showRentError(context, FormatException(l.rentDeductionNeedsEvidence));
      return;
    }
    setState(() => deductions.add(DepositDeduction(title: title.text.trim(), amount: value, evidence: evidence.text.trim())));
  }

  Future<void> _dispute(BuildContext context, RentRequest request, List<DepositDeduction> items) async {
    var selected = 0;
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l.rentObjectToItem),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final (index, item) in items.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(selected == index ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded),
                title: Text('${item.title} · ${rentAmount(item.amount)}'),
                onTap: () => setDialogState(() => selected = index),
              ),
            TextField(controller: reason, decoration: InputDecoration(labelText: l.rentReason)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)),
            TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.rentSendObjection)),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await _run(() => ref.read(sharedRentControllerProvider.notifier).respond(request, RentRequestStatus.disputed, reply: reason.text.trim(), payload: {...request.payload, 'disputed_index': selected}));
  }

  Future<void> _dropDisputed(RentContract contract, RentRequest request, List<DepositDeduction> items) async {
    final remaining = [for (final (index, item) in items.indexed) if (index != request.disputedIndex) item];
    await _run(() async {
      final controller = ref.read(sharedRentControllerProvider.notifier);
      await controller.respond(request, RentRequestStatus.rejected, reply: l.rentReplacedSettlementReply, payload: {...request.payload, 'replaced': true});
      await controller.createRequest(local: contract, kind: RentRequestKind.deposit, payload: {'deductions': remaining.map((item) => item.toJson()).toList()});
    }, pop: true);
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
