import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/rent_models.dart';
import '../domain/shared_rent.dart';
import 'rent_controller.dart';
import 'rent_payment_sheet.dart';
import 'rent_share_sheet.dart';
import 'rent_ui.dart';
import 'shared_rent_controller.dart';

/// صفحة العقد والدفعات — نفس الهيكل للمؤجّر (T6) والمستأجر (T10)؛ يتغيّر
/// الفعل، ورقاقة الدور، واتجاه المال فقط. العقد المرتبط يضيف بطاقة
/// "بانتظار تأكيدك" والنشاط المشترك والطلبات (V3).
class RentContractScreen extends ConsumerStatefulWidget {
  const RentContractScreen({super.key, required this.contractId});
  final String contractId;
  @override
  ConsumerState<RentContractScreen> createState() => _RentContractScreenState();
}

class _RentContractScreenState extends ConsumerState<RentContractScreen> {
  bool showAll = false;

  AppLocalizations get l => AppLocalizations.of(context);

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final contract = ref.watch(rentControllerProvider).valueOrNull?.where((item) => item.id == widget.contractId).firstOrNull;
    if (contract == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.rentNotFound)));
    final sharedState = ref.watch(sharedRentControllerProvider).valueOrNull;
    final shared = sharedState?.contract(contract.sharedContractId);
    final sharingAvailable = ref.watch(sharedRentAvailableProvider);
    final now = DateTime.now();
    final next = contract.nextUnpaid();
    final linked = shared != null && shared.status == SharedRentStatus.active;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (contract.isLandlord && sharingAvailable && !contract.ended)
            IconButton(
              tooltip: linked ? l.rentSharing : l.rentShareWithTenant,
              icon: Icon(linked ? Icons.group_rounded : Icons.group_add_outlined),
              onPressed: () => linked ? context.push('/rent/${contract.id}/sharing') : showRentShareSheet(context, ref, contract),
            ),
          if (!contract.isLandlord && linked) IconButton(tooltip: l.rentSharing, icon: const Icon(Icons.group_rounded), onPressed: () => context.push('/rent/${contract.id}/sharing')),
          IconButton(tooltip: l.rentReminders, icon: const Icon(Icons.notifications_none_rounded), onPressed: () => context.push('/rent/${contract.id}/reminders')),
          PopupMenuButton<String>(
            onSelected: (value) => _menu(context, contract, value, shared),
            itemBuilder: (context) => [
              if (!linked || contract.isLandlord) PopupMenuItem(value: 'edit', child: Text(l.rentEditContract)),
              if (contract.isLandlord && linked && !contract.ended) PopupMenuItem(value: 'renewal', child: Text(l.rentProposeRenewal)),
              if (contract.isLandlord && linked && !contract.ended) PopupMenuItem(value: 'deposit', child: Text(l.rentDepositSettlement)),
              if (!linked && !contract.ended) PopupMenuItem(value: 'end', child: Text(l.rentEndContract)),
              PopupMenuItem(value: 'delete', child: Text(l.rentDeleteContract)),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(sharedRentControllerProvider.notifier).load(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 40),
          children: [
            _header(b, contract, shared),
            const SizedBox(height: 14),
            if (shared != null && contract.isLandlord && shared.status == SharedRentStatus.pending) ...[_pendingInvite(context, b, contract, shared), const SizedBox(height: 13)],
            if (linked && contract.isLandlord)
              for (final item in sharedState!.pendingConfirmations(shared.id)) ...[_confirmCard(context, b, contract, shared, item), const SizedBox(height: 13)],
            if (linked && !contract.isLandlord)
              for (final request in sharedState!.awaitingMyResponse(shared.id).where((item) => item.kind == RentRequestKind.renewal || item.kind == RentRequestKind.deposit)) ...[_offerCard(context, b, contract, request), const SizedBox(height: 13)],
            if (contract.ended) ...[
              RentInfoNote.text(Icons.task_alt_rounded, contract.depositSettled ? l.rentEndedSettled : l.rentEndedNote),
              const SizedBox(height: 13),
            ] else if (next != null) ...[
              _nextHero(b, contract, next, now),
              const SizedBox(height: 13),
              RentPrimaryButton(
                label: contract.isLandlord ? l.rentRecordPayment : l.rentIPaid,
                icon: Icons.check_rounded,
                height: 50,
                onPressed: () => _pay(context, contract, next, shared),
              ),
              const SizedBox(height: 13),
            ],
            if (!contract.isLandlord) ...[
              RentInfoNote.text(Icons.sync_alt_rounded, l.rentTenantExpenseNote(rentExpenseCategoryName)),
              const SizedBox(height: 13),
              _tenantTiles(b, contract, now),
            ] else
              _termsStrip(b, contract),
            const SizedBox(height: 16),
            RentSectionHeader(l.rentPayments, trailing: l.rentPaidOf('${contract.paidCount}', '${contract.payments.length}')),
            const SizedBox(height: 10),
            _payments(context, b, contract, shared, now),
            if (linked) ...[
              const SizedBox(height: 16),
              RentSectionHeader(l.rentSharedActivity, trailing: l.rentVisibleToBoth),
              const SizedBox(height: 10),
              _activity(b, contract, shared, sharedState!),
              const SizedBox(height: 13),
              _requestsRow(context, b, contract, sharedState.requests(shared.id)),
            ],
            if (contract.contractFilePath != null || (shared?.contractFilePath != null && shared!.shareContractFile)) ...[
              const SizedBox(height: 13),
              _contractFileRow(context, b, contract, shared),
            ],
            if (contract.isLandlord && contract.privateNotes.isNotEmpty) ...[
              const SizedBox(height: 13),
              RentInfoNote.text(Icons.sticky_note_2_outlined, contract.privateNotes),
            ],
          ],
        ),
      ),
    );
  }

  Widget _header(Brightness b, RentContract contract, SharedRentContract? shared) {
    final linked = shared != null && shared.status == SharedRentStatus.active;
    final subtitle = contract.isLandlord
        ? [l.rentTenantLabel(contract.counterpartyName.isEmpty ? '—' : contract.counterpartyName), if (contract.unit.isNotEmpty) l.rentUnitLabel(contract.unit)].join(' · ')
        : l.rentLandlordLabel(contract.counterpartyName.isEmpty ? '—' : contract.counterpartyName);
    return Row(children: [
      _propertyAvatar(b, contract),
      const SizedBox(width: 13),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
            Text(contract.propertyName, style: AppTheme.titleStyle.copyWith(fontSize: 20)),
            if (!contract.isLandlord) _roleChip(b),
          ]),
          const SizedBox(height: 4),
          if (linked && contract.isLandlord)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: AppTheme.positiveBgOn(b), borderRadius: BorderRadius.circular(99)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.link_rounded, size: 14, color: AppTheme.positiveOn(b)),
                const SizedBox(width: 5),
                Text(l.rentLinkedWith(_firstName(shared.tenantName.isEmpty ? contract.counterpartyName : shared.tenantName)), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.positiveOn(b))),
              ]),
            )
          else
            Text(subtitle, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
        ]),
      ),
    ]);
  }

  Widget _propertyAvatar(Brightness b, RentContract contract) {
    final photo = contract.photoPath;
    if (photo != null && File(photo).existsSync()) {
      return ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.file(File(photo), width: 52, height: 52, fit: BoxFit.cover));
    }
    return contract.isLandlord
        ? RentIconTile(icon: propertyIcon(contract.propertyType), color: rentBrass(b), background: AppTheme.proBgOn(b), size: 52, radius: 15, iconSize: 26)
        : RentIconTile(icon: Icons.house_rounded, color: AppTheme.negativeOn(b), background: AppTheme.negativeBgOn(b), size: 52, radius: 15, iconSize: 26);
  }

  Widget _roleChip(Brightness b) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(color: AppTheme.negativeBgOn(b), borderRadius: BorderRadius.circular(5)),
    child: Text(l.rentRoleTenant, style: AppTheme.labelStyle.copyWith(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.negativeOn(b))),
  );

  Widget _nextHero(Brightness b, RentContract contract, RentPayment next, DateTime now) {
    final status = next.statusAt(now);
    final days = daysFromToday(next.dueDate, now);
    final chip = switch (status) {
      RentPaymentStatus.late => RentBrassChip(rentDaysLate(-days), color: AppTheme.darkCardSalmon),
      RentPaymentStatus.awaitingConfirmation => RentBrassChip(l.rentStatusAwaiting),
      _ => RentBrassChip(rentDaysUntil(days)),
    };
    return RentHero(radius: 20, padding: const EdgeInsets.all(20), children: [
      RentHeroLabel('${contract.isLandlord ? l.rentNextPayment : l.rentYourNextRent} · ${rentDayMonth(next.dueDate)}'),
      const SizedBox(height: 5),
      RentHeroAmount(rentAmount(next.amount), size: 38, trailing: chip),
    ]);
  }

  Widget _termsStrip(Brightness b, RentContract contract) {
    Widget cell(String label, String value) => Expanded(
      child: Column(children: [
        Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: rentMutedText(b))),
        const SizedBox(height: 4),
        Text(value, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
      ]),
    );
    final divider = Container(width: 1, height: 34, color: rentSoftFill(b));
    return RentCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Row(children: [
        cell(l.rentDuration, rentMonthsLabel(contract.durationMonths)),
        divider,
        cell(l.rentDeposit, contract.deposit > 0 ? rentAmount(contract.deposit) : '—'),
        divider,
        cell(l.rentEnds, rentShortDate(contract.endDate)),
      ]),
    );
  }

  Widget _tenantTiles(Brightness b, RentContract contract, DateTime now) {
    final paidThisYear = contract.payments.where((item) => item.isSettledLocally && item.paidAt!.year == now.year).fold(0.0, (sum, item) => sum + (item.paidAmount ?? item.amount));
    final daysLeft = daysFromToday(contract.endDate, now);
    return Row(children: [
      Expanded(
        child: RentCard(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.rentPaidInYear('${now.year}'), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
            const SizedBox(height: 6),
            Text(rentAmount(paidThisYear), style: rentFigure(18, color: AppTheme.negativeOn(b))),
          ]),
        ),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: RentCard(
          padding: const EdgeInsets.all(14),
          borderColor: AppTheme.proBorderOn(b),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.rentContractEnds, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
            const SizedBox(height: 6),
            Text(daysLeft < 0 ? l.rentEnded : rentDaysUntil(daysLeft), style: rentFigure(18, color: rentBrass(b))),
          ]),
        ),
      ),
    ]);
  }

  Widget _payments(BuildContext context, Brightness b, RentContract contract, SharedRentContract? shared, DateTime now) {
    final sorted = contract.sortedPayments;
    var rows = sorted;
    if (!showAll && sorted.length > 3) {
      // آخر مدفوعة + أول غير مسجّلتين — "أين أنا الآن" بلمحة.
      final firstOpen = sorted.indexWhere((item) => !item.isSettledLocally);
      final anchor = firstOpen < 0 ? sorted.length - 1 : firstOpen;
      final startIndex = (anchor - 1).clamp(0, sorted.length - 3);
      rows = sorted.sublist(startIndex, startIndex + 3);
    }
    return RentCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
      child: Column(children: [
        for (final (index, payment) in rows.indexed) _paymentRow(context, b, contract, shared, payment, now, divider: index < rows.length - 1 || sorted.length > 3),
        if (sorted.length > 3)
          InkWell(
            onTap: () => setState(() => showAll = !showAll),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(child: Text(showAll ? l.rentShowLess : l.rentShowFullHistory, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: rentBrass(b)))),
            ),
          ),
      ]),
    );
  }

  Widget _paymentRow(BuildContext context, Brightness b, RentContract contract, SharedRentContract? shared, RentPayment payment, DateTime now, {required bool divider}) {
    final status = payment.statusAt(now);
    final color = rentStatusColor(status, b);
    final upcoming = status == RentPaymentStatus.upcoming;
    return InkWell(
      onTap: () => payment.isSettledLocally ? context.push('/rent/${contract.id}/receipt/${payment.id}') : _pay(context, contract, payment, shared),
      onLongPress: payment.isSettledLocally && (shared == null || contract.isLandlord) ? () => _confirmRevert(context, contract, payment) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: rentSoftFill(b))) : null),
        child: Row(children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: rentStatusBg(status, b), shape: BoxShape.circle),
            child: Icon(rentStatusIcon(status), size: 16, color: upcoming ? (b == Brightness.dark ? AppTheme.darkIconInactive : const Color(0xFF8A8175)) : color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(payment.period.year == now.year ? rentMonthName(payment.period) : rentMonthYear(payment.period), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w500, color: upcoming ? rentSecondaryText(b) : null)),
              const SizedBox(height: 1),
              Text(rentStatusLine(payment, now), style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w400, color: upcoming ? rentMutedText(b) : color)),
            ]),
          ),
          Text(rentAmount(payment.paidAmount ?? payment.amount), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: upcoming ? rentMutedText(b) : null, fontFeatures: const [FontFeature.tabularFigures()])),
          const SizedBox(width: 4),
          Icon(rentChevron(context), size: 17, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
        ]),
      ),
    );
  }

  // ── العقد المشترك ────────────────────────────────────────────────

  Widget _pendingInvite(BuildContext context, Brightness b, RentContract contract, SharedRentContract shared) {
    final flagged = shared.correctionNote != null;
    final expired = shared.inviteCode == null || (shared.inviteExpiresAt?.isBefore(DateTime.now()) ?? false);
    return RentYourTurnCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(flagged ? l.rentFlaggedBy(_firstName(contract.counterpartyName)) : (expired ? l.rentInviteExpired : l.rentAwaitingAcceptance), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: rentBrass(b))),
        const SizedBox(height: 8),
        Text(flagged ? '«${shared.correctionNote}»' : (expired ? l.rentSendNewInviteHint : l.rentInviteCodeLabel('${shared.inviteCode}')), style: AppTheme.bodyStyle.copyWith(fontSize: 14, height: 1.6)),
        const SizedBox(height: 12),
        Row(children: [
          if (flagged) ...[Expanded(child: RentOutlineButton(label: l.rentEditContract, onPressed: () => context.push('/rent/${contract.id}/edit'))), const SizedBox(width: 9)],
          Expanded(child: RentPrimaryButton(label: flagged || expired ? l.rentSendNewInvite : l.rentResend, height: 46, onPressed: () => showRentShareSheet(context, ref, contract))),
        ]),
      ]),
    );
  }

  /// "بانتظار تأكيدك" (V3) — دفعة أبلغ بها المستأجر تصير دخلاً فقط بعد
  /// تأكيد المؤجّر.
  Widget _confirmCard(BuildContext context, Brightness b, RentContract contract, SharedRentContract shared, SharedRentPayment item) {
    final name = shared.tenantName.isEmpty ? contract.counterpartyName : shared.tenantName;
    final meta = [if (item.method != null) paymentMethodLabel(RentPaymentMethod.values.where((m) => m.name == item.method).firstOrNull ?? RentPaymentMethod.bankTransfer), if (item.reference.isNotEmpty) l.rentReference(item.reference)].join(' · ');
    return RentYourTurnCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(l.rentAwaitingYourConfirmation, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: rentBrass(b)))),
          Text(_relativeTime(item.createdAt), style: AppTheme.labelStyle.copyWith(fontSize: 11, color: rentMutedText(b))),
        ]),
        const SizedBox(height: 13),
        Row(children: [
          _initialsAvatar(b, name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.rentActReported(_firstName(name), rentMonthName(item.period)), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
              if (meta.isNotEmpty) Text(meta, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
            ]),
          ),
          Text(rentAmount(item.amount), style: rentFigure(17, color: AppTheme.positiveOn(b))),
        ]),
        if (item.proofPath != null) ...[
          const SizedBox(height: 13),
          RentCard(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            radius: 12,
            onTap: () => showRentRemoteImage(context, ref, item.proofPath!),
            child: Row(children: [
              const RentStripedThumb(size: 40, radius: 5),
              const SizedBox(width: 11),
              Expanded(child: Text(l.rentProofAttached, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: rentSecondaryText(b)))),
              Text(l.rentView, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: rentBrass(b))),
            ]),
          ),
        ],
        const SizedBox(height: 13),
        Row(children: [
          Expanded(child: RentPrimaryButton(label: l.rentConfirmReceipt, icon: Icons.check_rounded, height: 46, onPressed: () => _run(context, () => ref.read(sharedRentControllerProvider.notifier).confirmPayment(contract, item)))),
          const SizedBox(width: 9),
          SizedBox(width: 110, child: RentOutlineButton(label: l.rentNotReceived, height: 46, onPressed: () => _run(context, () => ref.read(sharedRentControllerProvider.notifier).rejectPayment(item)))),
        ]),
      ]),
    );
  }

  Widget _offerCard(BuildContext context, Brightness b, RentContract contract, RentRequest request) {
    final renewal = request.kind == RentRequestKind.renewal;
    return RentYourTurnCard(
      onTap: () => context.push(renewal ? '/rent/${contract.id}/renewal/${request.id}' : '/rent/${contract.id}/deposit/${request.id}'),
      child: Row(children: [
        RentIconTile(icon: renewal ? Icons.autorenew_rounded : Icons.savings_outlined, color: rentBrass(b), background: AppTheme.proBgOn(b), size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(renewal ? l.rentRenewalOfferFrom(_firstName(contract.counterpartyName)) : l.rentDepositReady, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
            Text(renewal ? l.rentPerMonth('${rentAmount(request.renewalRent ?? 0)} $rentCurrency') : l.rentReviewDeductions, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
          ]),
        ),
        Text(l.rentView, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: rentBrass(b))),
      ]),
    );
  }

  Widget _activity(Brightness b, RentContract contract, SharedRentContract shared, SharedRentState state) {
    final me = state.uid;
    final landlordName = shared.landlordUserId == me ? l.rentYou : _firstName(shared.landlordName);
    final tenantName = shared.tenantUserId == me ? l.rentYou : _firstName(shared.tenantName.isEmpty ? contract.counterpartyName : shared.tenantName);
    String who(String uid) => uid == shared.landlordUserId ? landlordName : tenantName;
    final events = <({DateTime at, String text, Color color})>[
      if (shared.linkedAt != null) (at: shared.linkedAt!, text: l.rentActLinked(tenantName), color: AppTheme.neutralOn(b)),
      for (final item in state.payments(shared.id)) ...[
        if (item.status != SharedRentPaymentStatus.confirmed || item.reportedBy != shared.landlordUserId)
          (at: item.createdAt ?? DateTime.now(), text: item.proofPath != null ? l.rentActProofSent(who(item.reportedBy), rentMonthName(item.period)) : l.rentActReported(who(item.reportedBy), rentMonthName(item.period)), color: AppTheme.brassOn(b)),
        if (item.status == SharedRentPaymentStatus.confirmed)
          (at: item.confirmedAt ?? item.createdAt ?? DateTime.now(), text: shared.shareReceipts ? l.rentActReceiptSent(rentMonthName(item.period)) : l.rentActConfirmed(landlordName, rentMonthName(item.period)), color: AppTheme.positiveOn(b)),
        if (item.status == SharedRentPaymentStatus.rejected)
          (at: item.updatedAtOrCreated, text: l.rentActRejected(landlordName, rentMonthName(item.period)), color: AppTheme.negativeOn(b)),
      ],
      for (final request in state.requests(shared.id)) ...[
        (at: request.createdAt ?? DateTime.now(), text: _requestVerb(request, who(request.createdBy)), color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.mutedFigureOnLight),
        if (request.respondedAt != null && !request.isOpen)
          (at: request.respondedAt!, text: _requestOutcome(request), color: request.status == RentRequestStatus.rejected ? AppTheme.negativeOn(b) : AppTheme.positiveOn(b)),
      ],
    ]..sort((a, c) => c.at.compareTo(a.at));
    if (events.isEmpty) return RentInfoNote.text(Icons.history_rounded, l.rentNoActivity);
    final shown = events.take(5).toList();
    return RentCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(children: [
        for (final (index, event) in shown.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(border: index < shown.length - 1 ? Border(bottom: BorderSide(color: rentSoftFill(b))) : null),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 8, height: 8, margin: const EdgeInsets.only(top: 7), decoration: BoxDecoration(color: event.color, shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(event.text, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
                  Text(_eventTime(event.at), style: AppTheme.labelStyle.copyWith(fontSize: 11, color: rentMutedText(b))),
                ]),
              ),
            ]),
          ),
      ]),
    );
  }

  Widget _requestsRow(BuildContext context, Brightness b, RentContract contract, List<RentRequest> requests) {
    final open = requests.where((item) => item.isOpen && item.kind != RentRequestKind.renewal && item.kind != RentRequestKind.deposit).length;
    return RentCard(
      radius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      onTap: () => context.push('/rent/${contract.id}/requests'),
      child: Row(children: [
        Icon(Icons.build_outlined, size: 20, color: rentSecondaryText(b)),
        const SizedBox(width: 12),
        Expanded(child: Text(open > 0 ? l.rentOpenRequests : l.rentRequests, style: AppTheme.bodyStyle.copyWith(fontSize: 14))),
        if (open > 0)
          Container(
            constraints: const BoxConstraints(minWidth: 22),
            height: 22,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(color: AppTheme.brassOn(b), borderRadius: BorderRadius.circular(99)),
            child: Text('$open', style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.whiteSurface)),
          ),
        const SizedBox(width: 6),
        Icon(rentChevron(context), size: 18, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
      ]),
    );
  }

  Widget _contractFileRow(BuildContext context, Brightness b, RentContract contract, SharedRentContract? shared) {
    final local = contract.contractFilePath;
    final name = local != null ? local.split(Platform.pathSeparator).last : l.rentContractFile;
    final isPdf = (local ?? shared?.contractFilePath ?? '').toLowerCase().endsWith('.pdf');
    return RentCard(
      radius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      onTap: () async {
        if (local != null && File(local).existsSync()) {
          await Share.shareXFiles([XFile(local)], text: l.rentContractShareText(contract.propertyName));
        } else if (shared?.contractFilePath != null) {
          await showRentRemoteImage(context, ref, shared!.contractFilePath!, isPdf: isPdf);
        }
      },
      child: Row(children: [
        Icon(isPdf ? Icons.picture_as_pdf_outlined : Icons.description_outlined, size: 19, color: AppTheme.negativeOn(b)),
        const SizedBox(width: 11),
        Expanded(child: Text(name, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: AppTheme.textPrimaryOn(b)))),
        Text(l.rentOpen, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: rentBrass(b))),
      ]),
    );
  }

  // ── إجراءات ─────────────────────────────────────────────────────

  Future<void> _pay(BuildContext context, RentContract contract, RentPayment payment, SharedRentContract? shared) async {
    final linked = shared != null && shared.status == SharedRentStatus.active;
    if (payment.isSettledLocally) return;
    if (!contract.isLandlord && linked && shared.allowPaymentReports) {
      await showRentReportSheet(context, ref, contract, payment);
    } else {
      await showRentMarkPaidSheet(context, ref, contract, payment);
    }
  }

  Future<void> _confirmRevert(BuildContext context, RentContract contract, RentPayment payment) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.rentRevertTitle),
        content: Text(l.rentRevertBody(rentMonthName(payment.period))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.rentRevertAction)),
        ],
      ),
    );
    if (ok == true && context.mounted) await _run(context, () => ref.read(rentControllerProvider.notifier).revertPayment(contract.id, payment.id));
  }

  Future<void> _menu(BuildContext context, RentContract contract, String value, SharedRentContract? shared) async {
    switch (value) {
      case 'edit':
        context.push('/rent/${contract.id}/edit');
      case 'renewal':
        context.push('/rent/${contract.id}/renewal/new');
      case 'deposit':
        context.push('/rent/${contract.id}/deposit/new');
      case 'end':
        await _run(context, () => ref.read(rentControllerProvider.notifier).settleDeposit(contract.id, 0));
      case 'delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l.rentDeleteTitle),
            content: Text(l.rentDeleteBody),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)),
              TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.rentDelete, style: TextStyle(color: AppTheme.negativeOn(Theme.of(dialogContext).brightness)))),
            ],
          ),
        );
        if (ok != true || !context.mounted) return;
        if (shared != null) {
          await _run(context, () => ref.read(sharedRentControllerProvider.notifier).stopSharing(contract));
        }
        await ref.read(rentControllerProvider.notifier).deleteContract(contract.id);
        if (context.mounted) context.pop();
    }
  }

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (context.mounted) showRentError(context, error);
    }
  }
}

extension on SharedRentPayment {
  DateTime get updatedAtOrCreated => confirmedAt ?? createdAt ?? DateTime.now();
}

String _requestVerb(RentRequest request, String name) => switch (request.kind) {
  RentRequestKind.maintenance => rentL10n.rentActMaintenance(name),
  RentRequestKind.postpone => rentL10n.rentActPostpone(name, request.postponePeriod == null ? '' : rentMonthName(request.postponePeriod!)),
  RentRequestKind.renewal => rentL10n.rentActRenewal(name),
  RentRequestKind.deposit => rentL10n.rentActDeposit(name),
  RentRequestKind.other => rentL10n.rentActOther(name),
};

String _requestOutcome(RentRequest request) => switch (request.status) {
  RentRequestStatus.accepted => request.kind == RentRequestKind.renewal ? rentL10n.rentOutRenewalAccepted : (request.kind == RentRequestKind.deposit ? rentL10n.rentOutDepositSettled : rentL10n.rentOutAccepted),
  RentRequestStatus.rejected => rentL10n.rentOutRejected,
  RentRequestStatus.done => rentL10n.rentOutDone,
  _ => rentL10n.rentOutUpdated,
};

String _firstName(String name) => name.trim().split(RegExp(r'\s+')).first;

Widget _initialsAvatar(Brightness b, String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((item) => item.isNotEmpty).toList();
  final initials = parts.take(2).map((item) => String.fromCharCode(item.runes.first)).join(' ');
  return Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: AppTheme.positiveBgOn(b), shape: BoxShape.circle),
    child: Text(initials.isEmpty ? '?' : initials, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: AppTheme.positiveOn(b))),
  );
}

String _relativeTime(DateTime? at) {
  if (at == null) return '';
  final diff = DateTime.now().difference(at.toLocal());
  if (diff.inMinutes < 1) return rentL10n.rentJustNow;
  if (diff.inMinutes < 60) return rentL10n.rentMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return rentL10n.rentHoursAgo(diff.inHours);
  return rentDayMonth(at.toLocal());
}

String _eventTime(DateTime at) {
  final local = at.toLocal();
  final now = DateTime.now();
  if (local.year == now.year && local.month == now.month && local.day == now.day) {
    return rentL10n.rentTodayAt('${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}');
  }
  return rentDayMonth(local);
}

/// يعرض مرفقاً من حاوية العقد (إثبات، صورة صيانة، ملف عقد) برابط موقّع.
Future<void> showRentRemoteImage(BuildContext context, WidgetRef ref, String path, {bool isPdf = false}) async {
  try {
    final url = await ref.read(sharedRentControllerProvider.notifier).fileUrl(path);
    if (!context.mounted) return;
    if (isPdf) {
      await Share.share(url);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: InteractiveViewer(child: Image.network(url, fit: BoxFit.contain, errorBuilder: (_, _, _) => Padding(padding: const EdgeInsets.all(40), child: Text(rentL10n.rentImageLoadFailed)))),
      ),
    );
  } catch (error) {
    if (context.mounted) showRentError(context, error);
  }
}
