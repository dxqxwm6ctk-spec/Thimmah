import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/rent_models.dart';
import '../domain/shared_rent.dart';
import 'rent_contract_screen.dart' show showRentRemoteImage;
import 'rent_controller.dart';
import 'rent_payment_sheet.dart' show RentDashedIcon;
import 'rent_ui.dart';
import 'shared_rent_controller.dart';

/// الطلبات (V5) — منظّمة لا دردشة: التأجيل يعرض القديم ← الجديد وعند
/// القبول يحرّك الاستحقاق والتذكيرات فعلاً؛ الصيانة بصور وحالة من
/// ثلاث خطوات؛ وسطر ردّ واحد لكل طلب يكفي.
class RentRequestsScreen extends ConsumerStatefulWidget {
  const RentRequestsScreen({super.key, required this.contractId});
  final String contractId;
  @override
  ConsumerState<RentRequestsScreen> createState() => _RentRequestsScreenState();
}

class _RentRequestsScreenState extends ConsumerState<RentRequestsScreen> {
  bool showOpen = true;

  AppLocalizations get l => AppLocalizations.of(context);

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final contract = ref.watch(rentControllerProvider).valueOrNull?.where((item) => item.id == widget.contractId).firstOrNull;
    final state = ref.watch(sharedRentControllerProvider).valueOrNull;
    final shared = state?.contract(contract?.sharedContractId);
    if (contract == null || shared == null || state == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.rentNotLinked)));
    final all = state.requests(shared.id);
    final open = all.where((item) => item.isOpen).toList();
    final closed = all.where((item) => !item.isOpen).toList();
    final visible = showOpen ? open : closed;
    final other = _firstName(contract.counterpartyName);
    final canCreate = !contract.isLandlord && shared.allowRequests && shared.status == SharedRentStatus.active;

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.rentRequests, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
          Text(l.rentWithName(contract.propertyName, other), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
        ]),
      ),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: () => showRentSheet<void>(context, builder: (_) => _NewRequestSheet(contract: contract)),
              backgroundColor: AppTheme.brassOn(b),
              foregroundColor: b == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.rentNewRequest, style: const TextStyle(fontWeight: FontWeight.w600)),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => ref.read(sharedRentControllerProvider.notifier).load(),
        child: ListView(padding: const EdgeInsets.fromLTRB(22, 4, 22, 100), children: [
          RentChoicePills<bool>(values: const [true, false], selected: showOpen, label: (value) => value ? l.rentOpenCount('${open.length}') : l.rentClosed, onSelected: (value) => setState(() => showOpen = value)),
          const SizedBox(height: 13),
          if (visible.isEmpty)
            Padding(padding: const EdgeInsets.all(30), child: Center(child: Text(showOpen ? l.rentNoOpenRequests : l.rentNoClosedRequests, style: AppTheme.labelStyle.copyWith(color: rentMutedText(b))))),
          for (final request in visible) ...[_requestCard(context, b, contract, shared, state, request), const SizedBox(height: 13)],
        ]),
      ),
    );
  }

  Widget _requestCard(BuildContext context, Brightness b, RentContract contract, SharedRentContract shared, SharedRentState state, RentRequest request) {
    final mine = request.createdBy == state.uid;
    final from = mine ? l.rentFromYou : l.rentFromName(_firstName(request.createdBy == shared.landlordUserId ? shared.landlordName : (shared.tenantName.isEmpty ? contract.counterpartyName : shared.tenantName)));
    final when = request.createdAt == null ? '' : _dayLabel(request.createdAt!.toLocal());
    final awaitingMe = request.isOpen && !mine;
    final content = switch (request.kind) {
      RentRequestKind.postpone => _postponeBody(context, b, contract, request, from, when, awaitingMe),
      RentRequestKind.renewal || RentRequestKind.deposit => _offerBody(b, request, from, when),
      _ => _maintenanceBody(context, b, contract, shared, state, request, from, when),
    };
    return awaitingMe && request.kind == RentRequestKind.postpone ? RentYourTurnCard(child: content) : RentCard(radius: 18, padding: const EdgeInsets.all(16), child: content);
  }

  Widget _postponeBody(BuildContext context, Brightness b, RentContract contract, RentRequest request, String from, String when, bool awaitingMe) {
    final period = request.postponePeriod;
    final fromDate = request.postponeFrom;
    final toDate = request.postponeTo;
    final shift = fromDate == null || toDate == null ? 0 : toDate.difference(fromDate).inDays;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        RentIconTile(icon: Icons.event_repeat_rounded, color: rentBrass(b), background: AppTheme.proBgOn(b), size: 40, iconSize: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.rentPostponeTitle(period == null ? '' : rentMonthName(period)), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
            Text('$from · $when', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
          ]),
        ),
        _statusTag(b, request, awaitingMe),
      ]),
      if (fromDate != null && toDate != null) ...[
        const SizedBox(height: 12),
        RentCard(
          radius: 12,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(children: [
            Text(rentShortDate(fromDate), style: AppTheme.labelStyle.copyWith(color: rentMutedText(b))),
            const Spacer(),
            Icon(Directionality.of(context) == TextDirection.rtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded, size: 17, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
            const Spacer(),
            Text.rich(TextSpan(children: [
              TextSpan(text: rentShortDate(toDate), style: const TextStyle(fontWeight: FontWeight.w600)),
              TextSpan(text: ' (${l.rentPlusDays(shift)})', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: rentMutedText(b))),
            ]), style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
          ]),
        ),
      ],
      if (request.description.isNotEmpty) ...[const SizedBox(height: 12), Text('«${request.description}»', style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, height: 1.6, color: rentSecondaryText(b)))],
      if (request.reply.isNotEmpty) ...[const SizedBox(height: 12), _replyBubble(b, request.reply)],
      if (awaitingMe) ...[
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: RentPrimaryButton(label: l.rentAccept, height: 44, onPressed: () => _respond(context, request, RentRequestStatus.accepted, onAccepted: () async {
            if (period != null && toDate != null) await ref.read(rentControllerProvider.notifier).postponePayment(contract.id, period, toDate);
          }))),
          const SizedBox(width: 9),
          Expanded(child: RentOutlineButton(label: l.rentDecline, height: 44, onPressed: () => _respond(context, request, RentRequestStatus.rejected, askReply: true))),
        ]),
        const SizedBox(height: 10),
        Text(l.rentPostponeAcceptNote, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w400, color: rentMutedText(b))),
      ],
    ]);
  }

  Widget _offerBody(Brightness b, RentRequest request, String from, String when) => Row(children: [
    RentIconTile(icon: request.kind == RentRequestKind.renewal ? Icons.autorenew_rounded : Icons.savings_outlined, color: AppTheme.positiveOn(b), background: AppTheme.positiveBgOn(b), size: 40, iconSize: 20),
    const SizedBox(width: 12),
    Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(request.kind == RentRequestKind.renewal ? l.rentRenewalLine('${rentAmount(request.renewalRent ?? 0)} $rentCurrency') : l.rentDepositLine(rentAmount(request.deductionsTotal)), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
        Text('$from · $when', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
        if (request.reply.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: _replyBubble(b, request.reply)),
      ]),
    ),
    _statusTag(b, request, false),
  ]);

  Widget _maintenanceBody(BuildContext context, Brightness b, RentContract contract, SharedRentContract shared, SharedRentState state, RentRequest request, String from, String when) {
    final isMaintenance = request.kind == RentRequestKind.maintenance;
    final wantsRenewal = request.payload['topic'] == 'renewal';
    final landlordSide = shared.landlordUserId == state.uid;
    final title = request.description.split('\n').first;
    final step = switch (request.status) {
      RentRequestStatus.done || RentRequestStatus.accepted => 2,
      RentRequestStatus.inProgress => 1,
      _ => 0,
    };
    final replier = _firstName(landlordSide ? l.rentYou : shared.landlordName);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        wantsRenewal
            ? RentIconTile(icon: Icons.autorenew_rounded, color: AppTheme.positiveOn(b), background: AppTheme.positiveBgOn(b), size: 40, iconSize: 20)
            : RentIconTile(icon: isMaintenance ? Icons.plumbing_rounded : Icons.more_horiz_rounded, color: AppTheme.neutralOn(b), background: AppTheme.neutralBgOn(b), size: 40, iconSize: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(title.isEmpty ? (isMaintenance ? l.rentMaintenanceRequest : l.rentRequest) : title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600))),
              if (request.priority == RentRequestPriority.urgent) ...[const SizedBox(width: 6), Container(width: 7, height: 7, decoration: BoxDecoration(color: AppTheme.negativeOn(b), shape: BoxShape.circle))],
            ]),
            Text('${isMaintenance ? l.rentKindMaintenance : (wantsRenewal ? l.rentKindRenewalWish : l.rentKindOther)} · $from · $when', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
          ]),
        ),
      ]),
      if (request.photoPaths.isNotEmpty) ...[
        const SizedBox(height: 12),
        Wrap(spacing: 7, runSpacing: 7, children: [for (final path in request.photoPaths) _RemoteThumb(path: path)]),
      ],
      if (request.status != RentRequestStatus.rejected) ...[
        const SizedBox(height: 12),
        Row(children: [
          _stepDot(b, l.rentStepSent, 0, step),
          Expanded(child: Container(height: 2, margin: const EdgeInsets.symmetric(horizontal: 6), color: step >= 1 ? AppTheme.positiveOn(b) : rentPillBorder(b))),
          _stepDot(b, l.rentStepInProgress, 1, step),
          Expanded(child: Container(height: 2, margin: const EdgeInsets.symmetric(horizontal: 6), color: step >= 2 ? AppTheme.positiveOn(b) : rentPillBorder(b))),
          _stepDot(b, l.rentDone, 2, step),
        ]),
      ] else ...[
        const SizedBox(height: 10),
        _statusTag(b, request, false),
      ],
      if (request.reply.isNotEmpty) ...[const SizedBox(height: 12), _replyBubble(b, '$replier: ${request.reply}')],
      // رغبة المستأجر بالتجديد: الردّ الطبيعي اقتراح تجديد رسمي (V7)،
      // وإرساله يغلق هذا الطلب تلقائياً.
      if (landlordSide && request.isOpen && wantsRenewal) ...[
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: RentPrimaryButton(label: l.rentSendRenewalOffer, icon: Icons.autorenew_rounded, height: 42, onPressed: () => context.push('/rent/${contract.id}/renewal/new?answering=${request.id}'))),
          const SizedBox(width: 9),
          SizedBox(width: 64, child: RentOutlineButton(label: l.rentDecline, height: 42, onPressed: () => _respond(context, request, RentRequestStatus.rejected, askReply: true))),
        ]),
      ] else if (landlordSide && request.isOpen) ...[
        const SizedBox(height: 12),
        Row(children: [
          if (request.status == RentRequestStatus.open) ...[
            Expanded(child: RentOutlineButton(label: l.rentStepInProgress, height: 42, onPressed: () => _respond(context, request, RentRequestStatus.inProgress, askReply: true, optionalReply: true))),
            const SizedBox(width: 9),
          ],
          Expanded(child: RentPrimaryButton(label: l.rentDone, height: 42, onPressed: () => _respond(context, request, RentRequestStatus.done))),
          const SizedBox(width: 9),
          SizedBox(width: 64, child: RentOutlineButton(label: l.rentDecline, height: 42, onPressed: () => _respond(context, request, RentRequestStatus.rejected, askReply: true))),
        ]),
      ],
    ]);
  }

  Widget _stepDot(Brightness b, String label, int index, int current) {
    final active = index == current;
    final done = index < current || (index == current && index == 2);
    final color = done ? AppTheme.positiveOn(b) : (active ? AppTheme.brassOn(b) : (b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.mutedFigureOnLight));
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 5),
      Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? rentBrass(b) : rentSecondaryText(b))),
    ]);
  }

  Widget _statusTag(Brightness b, RentRequest request, bool awaitingMe) {
    final (text, color) = switch (request.status) {
      _ when awaitingMe => (l.rentAwaitingYourReply, rentBrass(b)),
      RentRequestStatus.open => (l.rentAwaitingReply, rentMutedText(b)),
      RentRequestStatus.inProgress => (l.rentStepInProgress, rentBrass(b)),
      RentRequestStatus.countered => (l.rentCounterOffer, rentBrass(b)),
      RentRequestStatus.disputed => (l.rentObjection, AppTheme.negativeOn(b)),
      RentRequestStatus.accepted => (l.rentAccepted, AppTheme.positiveOn(b)),
      RentRequestStatus.done => (l.rentDone, AppTheme.positiveOn(b)),
      RentRequestStatus.rejected => (l.rentDeclined, AppTheme.negativeOn(b)),
    };
    return Text(text, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: color));
  }

  Widget _replyBubble(Brightness b, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(color: rentSoftFill(b), borderRadius: BorderRadius.circular(10)),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.chat_bubble_outline_rounded, size: 17, color: rentSecondaryText(b)),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.5, color: rentSecondaryText(b)))),
    ]),
  );

  Future<void> _respond(BuildContext context, RentRequest request, RentRequestStatus status, {bool askReply = false, bool optionalReply = false, Future<void> Function()? onAccepted}) async {
    String? reply;
    if (askReply) {
      final controller = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(optionalReply ? l.rentShortReplyOptional : l.rentDeclineReason),
          content: TextField(controller: controller, autofocus: true, maxLines: 2, decoration: InputDecoration(hintText: l.rentReplyHint)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)),
            TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.rentSend)),
          ],
        ),
      );
      if (ok != true) return;
      reply = controller.text.trim();
    }
    try {
      await ref.read(sharedRentControllerProvider.notifier).respond(request, status, reply: reply == null || reply.isEmpty ? null : reply);
      if (status == RentRequestStatus.accepted) await onAccepted?.call();
    } catch (error) {
      if (context.mounted) showRentError(context, error);
    }
  }
}

class _RemoteThumb extends ConsumerWidget {
  const _RemoteThumb({required this.path});
  final String path;
  static final _cache = <String, Future<String>>{};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = _cache.putIfAbsent(path, () => ref.read(sharedRentControllerProvider.notifier).fileUrl(path));
    return GestureDetector(
      onTap: () => showRentRemoteImage(context, ref, path),
      child: FutureBuilder<String>(
        future: url,
        builder: (context, snapshot) => ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: snapshot.hasData ? Image.network(snapshot.data!, width: 62, height: 62, fit: BoxFit.cover, errorBuilder: (_, _, _) => const RentStripedThumb()) : const RentStripedThumb(),
        ),
      ),
    );
  }
}

enum _NewRequestKind { maintenance, postpone, renewal, other }

/// طلب جديد من المستأجر (V6).
class _NewRequestSheet extends ConsumerStatefulWidget {
  const _NewRequestSheet({required this.contract});
  final RentContract contract;
  @override
  ConsumerState<_NewRequestSheet> createState() => _NewRequestSheetState();
}

class _NewRequestSheetState extends ConsumerState<_NewRequestSheet> {
  _NewRequestKind kind = _NewRequestKind.maintenance;
  final description = TextEditingController();
  final photos = <File>[];
  RentRequestPriority priority = RentRequestPriority.normal;
  RentPayment? payment;
  DateTime? newDate;
  bool sending = false;

  AppLocalizations get l => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    payment = widget.contract.nextUnpaid();
    newDate = payment?.dueDate.add(const Duration(days: 5));
  }

  @override
  void dispose() {
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final landlord = widget.contract.counterpartyName.trim().split(RegExp(r'\s+')).first;
    final unpaid = widget.contract.sortedPayments.where((item) => !item.isSettledLocally).take(6).toList();
    Widget kindTile(_NewRequestKind value, IconData icon, Color color, String label) {
      final selected = kind == value;
      return Material(
        color: AppTheme.cardBgOn(b),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: selected ? AppTheme.textPrimaryOn(b) : rentPillBorder(b), width: selected ? 1.5 : 1)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => kind = value),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 10),
              Flexible(child: Text(label, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: selected ? FontWeight.w600 : FontWeight.w500))),
            ]),
          ),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      RentSheetHeader(title: l.rentNewRequest, subtitle: l.rentToName(landlord, widget.contract.propertyName)),
      const SizedBox(height: 15),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 9,
        crossAxisSpacing: 9,
        childAspectRatio: 3.2,
        children: [
          kindTile(_NewRequestKind.maintenance, Icons.build_outlined, AppTheme.neutralOn(b), l.rentKindMaintenance),
          kindTile(_NewRequestKind.postpone, Icons.event_repeat_rounded, rentBrass(b), l.rentKindPostpone),
          kindTile(_NewRequestKind.renewal, Icons.autorenew_rounded, AppTheme.positiveOn(b), l.rentKindRenewal),
          kindTile(_NewRequestKind.other, Icons.more_horiz_rounded, rentMutedText(b), l.rentKindOther),
        ],
      ),
      const SizedBox(height: 15),
      if (kind == _NewRequestKind.postpone) ...[
        if (unpaid.isEmpty)
          RentInfoNote.text(Icons.info_outline_rounded, l.rentNothingToPostpone)
        else ...[
          RentFieldLabel(l.rentPaymentField),
          RentChoicePills<RentPayment>(values: unpaid, selected: payment, label: (item) => rentMonthName(item.period), onSelected: (item) => setState(() {
            payment = item;
            newDate = item.dueDate.add(const Duration(days: 5));
          })),
          const SizedBox(height: 13),
          RentFieldLabel(l.rentNewDate),
          RentPickerField(
            text: newDate == null ? l.rentPickDate : '${rentShortDate(payment!.dueDate)}  ${Directionality.of(context) == TextDirection.rtl ? '←' : '→'}  ${rentShortDate(newDate!)}',
            leading: Icons.event_outlined,
            onTap: () async {
              if (payment == null) return;
              final picked = await pickRentDate(context, newDate ?? payment!.dueDate, first: payment!.dueDate.add(const Duration(days: 1)), last: payment!.dueDate.add(const Duration(days: 60)));
              if (picked != null) setState(() => newDate = picked);
            },
          ),
        ],
        const SizedBox(height: 15),
      ],
      RentFieldLabel(kind == _NewRequestKind.postpone ? l.rentReason : l.rentDescription),
      TextField(controller: description, maxLines: 3, minLines: 3, decoration: InputDecoration(hintText: switch (kind) {
        _NewRequestKind.maintenance => l.rentHintMaintenance,
        _NewRequestKind.postpone => l.rentHintPostpone,
        _NewRequestKind.renewal => l.rentHintRenewal,
        _NewRequestKind.other => l.rentHintOther,
      })),
      if (kind == _NewRequestKind.maintenance || kind == _NewRequestKind.other) ...[
        const SizedBox(height: 15),
        RentFieldLabel(l.rentPhotos),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final photo in photos)
            Stack(children: [
              ClipRRect(borderRadius: BorderRadius.circular(11), child: Image.file(photo, width: 66, height: 66, fit: BoxFit.cover)),
              PositionedDirectional(top: 2, end: 2, child: GestureDetector(onTap: () => setState(() => photos.remove(photo)), child: const CircleAvatar(radius: 10, backgroundColor: Colors.black54, child: Icon(Icons.close_rounded, size: 13, color: Colors.white)))),
            ]),
          if (photos.length < 4) RentDashedIcon(onTap: _addPhoto, size: 66),
        ]),
      ],
      if (kind == _NewRequestKind.maintenance) ...[
        const SizedBox(height: 15),
        RentFieldLabel(l.rentPriority),
        RentSegmented<RentRequestPriority>(
          values: RentRequestPriority.values,
          selected: priority,
          onSelected: (value) => setState(() => priority = value),
          builder: (value, selected) => Row(mainAxisSize: MainAxisSize.min, children: [
            if (value == RentRequestPriority.urgent) ...[Container(width: 7, height: 7, decoration: BoxDecoration(color: AppTheme.negativeOn(b), shape: BoxShape.circle)), const SizedBox(width: 6)],
            Text(value == RentRequestPriority.urgent ? l.rentUrgent : l.rentNormal, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? null : rentMutedText(b))),
          ]),
        ),
      ],
      const SizedBox(height: 16),
      RentPrimaryButton(label: l.rentSendRequest, busy: sending, onPressed: _send),
    ]);
  }

  Future<void> _addPhoto() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75, maxWidth: 1600);
    if (image != null) setState(() => photos.add(File(image.path)));
  }

  Future<void> _send() async {
    final text = description.text.trim();
    if (kind != _NewRequestKind.postpone && text.isEmpty) {
      showRentError(context, FormatException(l.rentDescribeRequest));
      return;
    }
    if (kind == _NewRequestKind.postpone && (payment == null || newDate == null)) {
      showRentError(context, FormatException(l.rentPickPaymentAndDate));
      return;
    }
    setState(() => sending = true);
    try {
      final controller = ref.read(sharedRentControllerProvider.notifier);
      switch (kind) {
        case _NewRequestKind.maintenance:
          await controller.createRequest(local: widget.contract, kind: RentRequestKind.maintenance, description: text, priority: priority, photos: photos);
        case _NewRequestKind.postpone:
          await controller.createRequest(local: widget.contract, kind: RentRequestKind.postpone, description: text, payload: {
            'period': payment!.period.toIso8601String(),
            'from': payment!.dueDate.toIso8601String(),
            'to': newDate!.toIso8601String(),
          });
        // التجديد يقترحه المؤجّر رسمياً (V7)؛ طلب المستأجر هون مجرد
        // رغبة يرسلها كطلب عام، والمؤجّر يرد باقتراح تجديد فعلي.
        case _NewRequestKind.renewal:
          await controller.createRequest(local: widget.contract, kind: RentRequestKind.other, description: text, payload: const {'topic': 'renewal'});
        case _NewRequestKind.other:
          await controller.createRequest(local: widget.contract, kind: RentRequestKind.other, description: text, photos: photos);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showRentError(context, error);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }
}

String _firstName(String name) => name.trim().isEmpty ? '' : name.trim().split(RegExp(r'\s+')).first;

String _dayLabel(DateTime date) {
  final days = daysFromToday(date, DateTime.now());
  if (days == 0) return rentL10n.rentToday;
  if (days == -1) return rentL10n.rentYesterday;
  return rentDayMonth(date);
}
