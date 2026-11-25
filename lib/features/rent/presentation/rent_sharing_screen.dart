import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/shared_rent.dart';
import 'rent_controller.dart';
import 'rent_ui.dart';
import 'shared_rent_controller.dart';

/// المشاركة والخصوصية (V9) — الخصوصية كقائمتين واضحتين قبل أي مفتاح.
/// إيقاف المشاركة لا يحذف تاريخ أي طرف: كلٌّ يحتفظ بنسخته مما حدث.
class RentSharingScreen extends ConsumerWidget {
  const RentSharingScreen({super.key, required this.contractId});
  final String contractId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final contract = ref.watch(rentControllerProvider).valueOrNull?.where((item) => item.id == contractId).firstOrNull;
    final state = ref.watch(sharedRentControllerProvider).valueOrNull;
    final shared = state?.contract(contract?.sharedContractId);
    if (contract == null || shared == null || state == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.rentNotLinked)));
    final landlordSide = shared.landlordUserId == state.uid;
    final otherName = landlordSide ? (shared.tenantName.isEmpty ? contract.counterpartyName : shared.tenantName) : shared.landlordName;
    final first = otherName.trim().isEmpty ? (landlordSide ? l.rentTheTenant : l.rentTheLandlord) : otherName.trim().split(RegExp(r'\s+')).first;
    final controller = ref.read(sharedRentControllerProvider.notifier);
    final active = shared.status == SharedRentStatus.active;

    Future<void> toggle({bool? reports, bool? requests, bool? autoReceipt}) async {
      try {
        await controller.updatePermissions(shared.id, allowPaymentReports: reports, allowRequests: requests, autoSendReceipt: autoReceipt);
      } catch (error) {
        if (context.mounted) showRentError(context, error);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.rentSharing, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
          Text(contract.propertyName, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
        ]),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(22, 4, 22, 40), children: [
        RentCard(
          padding: const EdgeInsets.all(15),
          child: Row(children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppTheme.positiveBgOn(b), shape: BoxShape.circle),
              child: Text(_initials(otherName), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, color: AppTheme.positiveOn(b))),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(otherName.isEmpty ? '—' : otherName, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
                Text('${landlordSide ? l.rentRoleTenant : l.rentRoleLandlord}${shared.linkedAt == null ? '' : ' · ${l.rentLinkedSince(rentDayMonth(shared.linkedAt!.toLocal()))}'}', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: active ? AppTheme.positiveBgOn(b) : rentSoftFill(b), borderRadius: BorderRadius.circular(6)),
              child: Text(active ? l.rentActive : l.rentStopped, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: active ? AppTheme.positiveOn(b) : rentMutedText(b))),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _list(b, l.rentTheySee(first), AppTheme.positiveOn(b), Icons.check_rounded, landlordSide ? [l.rentSeesPayments, l.rentSeesReceiptsFile, l.rentSeesRequestsActivity] : [l.rentSeesReports, l.rentSeesYourRequests, l.rentSeesYourResponses])),
          const SizedBox(width: 9),
          Expanded(child: _list(b, l.rentTheyDontSee, AppTheme.negativeOn(b), Icons.close_rounded, landlordSide ? [l.rentHiddenAccounts, l.rentHiddenProperties, l.rentPrivateNotes] : [l.rentHiddenAccounts, l.rentHiddenExpenses, l.rentHiddenContracts])),
        ]),
        if (landlordSide) ...[
          const SizedBox(height: 14),
          Text(l.rentPermissions, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: rentMutedText(b))),
          const SizedBox(height: 8),
          RentCard(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
            child: Column(children: [
              RentSwitchRow(title: l.rentCanReportPayments, value: shared.allowPaymentReports, onChanged: active ? (value) => toggle(reports: value) : null),
              RentSwitchRow(title: l.rentCanSendRequests, value: shared.allowRequests, onChanged: active ? (value) => toggle(requests: value) : null),
              RentSwitchRow(title: l.rentAutoSendReceipt, value: shared.autoSendReceipt, divider: false, onChanged: active ? (value) => toggle(autoReceipt: value) : null),
            ]),
          ),
        ],
        const SizedBox(height: 14),
        Material(
          color: AppTheme.dangerBgOn(b),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: AppTheme.dangerBorderOn(b))),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _stop(context, ref, first),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Row(children: [
                Icon(Icons.link_off_rounded, size: 20, color: AppTheme.negativeOn(b)),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(landlordSide ? l.rentStopSharing : l.rentUnlink, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, color: AppTheme.negativeOn(b))),
                    Text(landlordSide ? l.rentStopSharingNote(first) : l.rentUnlinkNote, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.5, color: b == Brightness.dark ? AppTheme.negativeOn(b) : AppTheme.dangerTextSubtle)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _list(Brightness b, String title, Color color, IconData icon, List<String> items) => RentCard(
    padding: const EdgeInsets.all(14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: color)),
      for (final item in items) ...[
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 3), child: Icon(icon, size: 15, color: color)),
          const SizedBox(width: 7),
          Expanded(child: Text(item, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.6, color: rentSecondaryText(b)))),
        ]),
      ],
    ]),
  );

  Future<void> _stop(BuildContext context, WidgetRef ref, String name) async {
    final contract = ref.read(rentControllerProvider.notifier).byId(contractId);
    if (contract == null) return;
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.rentStopSharingTitle),
        content: Text(l.rentStopSharingBody(name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.rentStop)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(sharedRentControllerProvider.notifier).stopSharing(contract);
      if (context.mounted) context.pop();
    } catch (error) {
      if (context.mounted) showRentError(context, error);
    }
  }
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((item) => item.isNotEmpty).take(2).toList();
  return parts.isEmpty ? '?' : parts.map((item) => String.fromCharCode(item.runes.first)).join(' ');
}
