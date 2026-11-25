import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/shared_rent.dart';
import 'rent_controller.dart';
import 'rent_ui.dart';
import 'shared_rent_controller.dart';

/// المستأجر يقبل دعوة (V2) — يُدخل الرمز، يرى الشروط كاملة ووعد
/// الخصوصية بالاتجاه المعاكس، ثم يقبل. «المعلومات غير صحيحة» ترجع
/// الدعوة للمؤجّر بطلب تصحيح بدل رفض نهائي.
class RentInviteScreen extends ConsumerStatefulWidget {
  const RentInviteScreen({super.key, this.initialCode});
  final String? initialCode;
  @override
  ConsumerState<RentInviteScreen> createState() => _RentInviteScreenState();
}

class _RentInviteScreenState extends ConsumerState<RentInviteScreen> {
  late final code = TextEditingController(text: widget.initialCode ?? '');
  RentInvitePreview? preview;
  bool busy = false;

  AppLocalizations get l => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    if ((widget.initialCode ?? '').isNotEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => _lookup());
  }

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final available = ref.watch(sharedRentAvailableProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: _close),
        title: Text(l.rentBrand, style: AppTheme.sectionStyle.copyWith(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: !available
            ? Padding(padding: const EdgeInsets.all(28), child: Center(child: Text(l.rentInviteNeedsLogin, textAlign: TextAlign.center, style: AppTheme.bodyStyle.copyWith(color: rentSecondaryText(b)))))
            : preview == null
                ? _codeEntry(b)
                : _preview(b, preview!),
      ),
    );
  }

  Widget _codeEntry(Brightness b) => ListView(padding: const EdgeInsets.fromLTRB(22, 20, 22, 20), children: [
    RentIconTile(icon: Icons.vpn_key_outlined, color: rentBrass(b), background: AppTheme.proBgOn(b), size: 56, radius: 16, iconSize: 28),
    const SizedBox(height: 16),
    Text(l.rentEnterInviteCode, style: AppTheme.titleStyle.copyWith(fontSize: 24)),
    const SizedBox(height: 6),
    Text(l.rentInviteCodeHint, style: AppTheme.bodyStyle.copyWith(fontSize: 14, height: 1.7, color: rentSecondaryText(b))),
    const SizedBox(height: 18),
    TextField(
      controller: code,
      autofocus: true,
      textCapitalization: TextCapitalization.characters,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      style: AppTheme.eyebrowMonoStyle.copyWith(fontSize: 24, letterSpacing: 6),
      decoration: const InputDecoration(hintText: 'XXXXXX'),
      onSubmitted: (_) => _lookup(),
    ),
    const SizedBox(height: 18),
    RentPrimaryButton(label: l.rentViewInvite, busy: busy, onPressed: _lookup),
  ]);

  Widget _preview(Brightness b, RentInvitePreview invite) {
    final landlord = invite.landlordName.trim().isEmpty ? l.rentTheLandlord : invite.landlordName.trim();
    final first = landlord.split(RegExp(r'\s+')).first;
    final sameYear = invite.startDate.year == invite.endDate.year;
    final term = sameYear ? '${rentMonthShort(invite.startDate)} – ${rentMonthShort(invite.endDate)} ${invite.endDate.year}' : '${rentMonthYear(invite.startDate)} – ${rentMonthYear(invite.endDate)}';
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(22, 14, 22, 10), children: [
          Row(children: [
            Container(width: 48, height: 48, alignment: Alignment.center, decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(b), shape: BoxShape.circle), child: Text(String.fromCharCode(landlord.runes.first), style: AppTheme.sectionStyle.copyWith(color: AppTheme.heroOnSurfaceOn(b)))),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(landlord, style: AppTheme.sectionStyle.copyWith(fontSize: 19, fontWeight: FontWeight.w700)),
                Text(l.rentInvitesYou, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: rentSecondaryText(b))),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          RentHero(children: [
            RentHeroLabel([invite.propertyName, if (invite.unit.isNotEmpty) invite.unit].join(' · ')),
            const SizedBox(height: 8),
            RentHeroAmount(rentAmount(invite.monthlyRent), suffix: l.rentPerMonthSuffix(rentCurrency)),
            const RentHeroDivider(),
            RentHeroRow(l.rentDueDate, l.rentDueDayOfMonth('${invite.dueDay}')),
            RentHeroRow(l.rentContractTerm, term),
            if (invite.deposit > 0) RentHeroRow(l.rentDeposit, '${rentAmount(invite.deposit)} $rentCurrency'),
          ]),
          const SizedBox(height: 16),
          Text(l.rentOnAccept, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          _promise(b, Icons.sync_alt_rounded, l.rentPromiseExpense(rentExpenseCategoryName)),
          _promise(b, Icons.notifications_none_rounded, l.rentPromiseReminders(first)),
          _promise(b, Icons.visibility_off_outlined, l.rentPromisePrivacy(first)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
        child: Column(children: [
          if (invite.createdAt != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text([l.rentSentOn(rentDayMonth(invite.createdAt!.toLocal())), if (invite.expiresAt != null) l.rentExpires(rentDaysUntil(daysFromToday(invite.expiresAt!.toLocal(), DateTime.now())))].join(' · '), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
            ),
          RentPrimaryButton(label: l.rentAcceptAndLink, busy: busy, onPressed: _accept),
          TextButton(onPressed: busy ? null : _flag, child: Text(l.rentInfoWrong, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      ),
    ]);
  }

  Widget _promise(Brightness b, IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 3), child: Icon(icon, size: 20, color: rentBrass(b))),
      const SizedBox(width: 12),
      Expanded(child: Text(text, style: AppTheme.bodyStyle.copyWith(fontSize: 14, height: 1.7, color: rentSecondaryText(b)))),
    ]),
  );

  /// الشاشة ممكن تنفتح مباشرة من رمز QR (رابط خارجي) بلا صفحة سابقة
  /// بالمكدّس — حينها نرجع للإيجارات بدل pop على مكدّس فاضي.
  void _close() => context.canPop() ? context.pop() : context.go('/rent');

  Future<void> _lookup() async {
    final value = code.text.trim();
    if (value.length < 4) {
      showRentError(context, FormatException(l.rentEnterFullCode));
      return;
    }
    setState(() => busy = true);
    try {
      final result = await ref.read(sharedRentControllerProvider.notifier).previewInvite(value);
      if (!mounted) return;
      if (result == null) {
        showRentError(context, FormatException(l.rentInvalidCode));
      } else {
        setState(() => preview = result);
      }
    } catch (error) {
      if (mounted) showRentError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _accept() async {
    setState(() => busy = true);
    try {
      final contract = await ref.read(sharedRentControllerProvider.notifier).acceptInvite(code.text);
      if (!mounted) return;
      if (contract != null) {
        context.canPop() ? context.pushReplacement('/rent/${contract.id}') : context.go('/rent/${contract.id}');
      } else {
        _close();
      }
    } catch (error) {
      if (mounted) showRentError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _flag() async {
    final note = TextEditingController();
    final send = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.rentWhatToCorrect),
        content: TextField(controller: note, autofocus: true, maxLines: 3, decoration: InputDecoration(hintText: l.rentCorrectionHint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.rentSendToLandlord)),
        ],
      ),
    );
    if (send != true || !mounted) return;
    try {
      await ref.read(sharedRentControllerProvider.notifier).flagInvite(code.text, note.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.rentReturnedForCorrection)));
      _close();
    } catch (error) {
      if (mounted) showRentError(context, error);
    }
  }
}
