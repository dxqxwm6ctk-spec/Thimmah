import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/rent_models.dart';
import '../domain/shared_rent.dart';
import 'rent_ui.dart';
import 'shared_rent_controller.dart';

/// رابط الدعوة داخل رمز QR — مخطّط `thimmah://` مسجّل بالتطبيق، والمضيف
/// `app` ثابت حتى يبقى المسار نفسه `/rent/invite` مهما كانت طريقة تمرير
/// الرابط لـgo_router.
String rentInviteLink(String code) => 'thimmah://app/rent/invite?code=$code';

/// مشاركة مع المستأجر (V1) — يوضح أولاً ما سيراه المستأجر بالضبط، ثم
/// يرسل رمز دعوة صالحاً 7 أيام. المستأجر يدخله من الإيجارات ← «لديّ
/// رمز دعوة» (مسجّل دخول) ويرى الشروط كاملة قبل القبول (V2).
Future<void> showRentShareSheet(BuildContext context, WidgetRef ref, RentContract contract) async {
  if (!ref.read(sharedRentAvailableProvider)) {
    showRentError(context, FormatException(AppLocalizations.of(context).rentShareNeedsLogin));
    return;
  }
  await showRentSheet<void>(context, builder: (_) => _ShareSheet(contract: contract));
}

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({required this.contract});
  final RentContract contract;
  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  bool shareReceipts = true;
  bool shareContractFile = true;
  bool busy = false;
  SharedRentContract? invite;

  AppLocalizations get l => AppLocalizations.of(context);
  String get tenant => widget.contract.counterpartyName.trim().isEmpty ? l.rentTheTenant : widget.contract.counterpartyName.trim().split(RegExp(r'\s+')).first;

  @override
  void initState() {
    super.initState();
    final existing = ref.read(sharedRentControllerProvider).valueOrNull?.contract(widget.contract.sharedContractId);
    // دعوة معلّقة صالحة موجودة أصلاً — نعيد استعمال رمزها بدل توليد جديد.
    if (existing != null && existing.status == SharedRentStatus.pending && existing.inviteCode != null && (existing.inviteExpiresAt?.isAfter(DateTime.now()) ?? true) && existing.correctionNote == null) {
      invite = existing;
      shareReceipts = existing.shareReceipts;
      shareContractFile = existing.shareContractFile;
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final contract = widget.contract;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      RentSheetHeader(title: l.rentShareWithTenant, subtitle: [contract.propertyName, if (contract.counterpartyName.isNotEmpty) contract.counterpartyName].join(' · ')),
      const SizedBox(height: 15),
      RentFieldLabel(l.rentWhatTheyWillSee(tenant)),
      RentCard(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
        child: Column(children: [
          RentSwitchRow(
            icon: Icons.calendar_month_outlined,
            title: l.rentSeeTermsStatus,
            value: true,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.lock_outline_rounded, size: 15, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
              const SizedBox(width: 4),
              Text(l.rentEssential, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
              const SizedBox(width: 8),
            ]),
          ),
          RentSwitchRow(icon: Icons.receipt_long_outlined, title: l.rentReceipts, value: shareReceipts, onChanged: invite == null ? (value) => setState(() => shareReceipts = value) : null),
          RentSwitchRow(icon: Icons.description_outlined, title: l.rentContractFile, subtitle: contract.contractFilePath == null ? l.rentNoFileYet : null, value: shareContractFile && contract.contractFilePath != null, onChanged: invite == null && contract.contractFilePath != null ? (value) => setState(() => shareContractFile = value) : null),
          RentSwitchRow(icon: Icons.sticky_note_2_outlined, title: l.rentPrivateNotes, subtitle: l.rentStaysWithYou, value: false, divider: false),
        ]),
      ),
      const SizedBox(height: 15),
      RentFieldLabel(l.rentSendInviteVia),
      Row(children: [
        Expanded(child: _channel(b, Icons.forum_outlined, AppTheme.positiveOn(b), l.rentWhatsApp, _send)),
        const SizedBox(width: 9),
        Expanded(child: _channel(b, Icons.sms_outlined, AppTheme.neutralOn(b), l.rentMessage, _send)),
        const SizedBox(width: 9),
        Expanded(child: _channel(b, Icons.qr_code_2_rounded, AppTheme.textPrimaryOn(b), l.rentQrCode, _showQr)),
      ]),
      const SizedBox(height: 15),
      Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: rentSoftFill(b), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Icon(Icons.vpn_key_outlined, size: 18, color: rentMutedText(b)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              invite?.inviteCode ?? l.rentCodeCreatedOnSend,
              style: invite == null ? AppTheme.labelStyle.copyWith(color: rentMutedText(b)) : AppTheme.eyebrowMonoStyle.copyWith(fontSize: 15, letterSpacing: 3, color: rentSecondaryText(b)),
            ),
          ),
          if (invite != null) TextButton(onPressed: _copy, child: Text(l.rentCopy)),
        ]),
      ),
      const SizedBox(height: 12),
      Text(l.rentSharePrivacyNote(tenant), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.6, color: rentMutedText(b))),
      const SizedBox(height: 15),
      RentPrimaryButton(label: l.rentSendInvite, busy: busy, onPressed: _send),
    ]);
  }

  Widget _channel(Brightness b, IconData icon, Color color, String label, VoidCallback onTap) => Material(
    color: AppTheme.cardBgOn(b),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: rentPillBorder(b))),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: busy ? null : onTap,
      child: SizedBox(
        height: 64,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 21, color: color),
          const SizedBox(height: 5),
          Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimaryOn(b))),
        ]),
      ),
    ),
  );

  Future<SharedRentContract?> _ensureInvite() async {
    if (invite != null) return invite;
    setState(() => busy = true);
    try {
      final created = await ref.read(sharedRentControllerProvider.notifier).shareContract(widget.contract, shareReceipts: shareReceipts, shareContractFile: shareContractFile);
      if (mounted) setState(() => invite = created);
      return created;
    } catch (error) {
      if (mounted) showRentError(context, error);
      return null;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String _message(SharedRentContract shared) {
    final contract = widget.contract;
    return l.rentInviteMessage(contract.propertyName, '${rentAmount(contract.monthlyRent)} $rentCurrency', '${shared.inviteCode}');
  }

  Future<void> _send() async {
    final shared = await _ensureInvite();
    if (shared?.inviteCode == null) return;
    await Share.share(_message(shared!), subject: l.rentInviteSubject);
  }

  /// رمز QR يمسحه المستأجر بكاميرا هاتفه — يفتح ذمّة على شاشة القبول
  /// مباشرة والرمز معبّأ (رابط thimmah://، مسجّل بـAndroidManifest/Info.plist).
  Future<void> _showQr() async {
    final shared = await _ensureInvite();
    final code = shared?.inviteCode;
    if (code == null || !mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final b = Theme.of(dialogContext).brightness;
        return AlertDialog(
          title: Text(l.rentScanToLink, textAlign: TextAlign.center, style: AppTheme.sectionStyle.copyWith(fontWeight: FontWeight.w700)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: QrImageView(data: rentInviteLink(code), size: 220, backgroundColor: Colors.white),
            ),
            const SizedBox(height: 14),
            Text(code, style: AppTheme.eyebrowMonoStyle.copyWith(fontSize: 18, letterSpacing: 4, color: AppTheme.textPrimaryOn(b))),
            const SizedBox(height: 8),
            Text(l.rentScanHint(tenant), textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, height: 1.6, color: rentMutedText(b))),
          ]),
          actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l.rentDone))],
        );
      },
    );
  }

  Future<void> _copy() async {
    final shared = await _ensureInvite();
    final code = shared?.inviteCode;
    if (code == null) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.rentCodeCopied)));
  }
}
