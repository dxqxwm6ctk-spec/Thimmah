import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/presentation/finance_controller.dart';
import '../data/shared_circle_repository.dart' show CircleVersionConflict;
import '../domain/savings_circle.dart';
import 'savings_circle_controller.dart';
import 'savings_circles_screen.dart' show circleFrequencyLabel;
import '../../../l10n/app_localizations.dart';

class SavingsCircleDetailScreen extends ConsumerStatefulWidget {
  const SavingsCircleDetailScreen({super.key, required this.circleId});
  final String circleId;

  @override
  ConsumerState<SavingsCircleDetailScreen> createState() => _SavingsCircleDetailScreenState();
}

class _SavingsCircleDetailScreenState extends ConsumerState<SavingsCircleDetailScreen> {
  int? _round;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final circle = ref.watch(savingsCircleControllerProvider).where((item) => item.id == widget.circleId).firstOrNull;
    if (circle == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(context.l10n.scNotFound)));
    }
    final round = (_round ?? circle.currentRound).clamp(0, circle.rounds - 1);
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        title: Text(circle.name),
        actions: [
          if (circle.canEdit) IconButton(tooltip: context.l10n.scInviteMembers, icon: const Icon(Icons.person_add_alt_1_outlined), onPressed: () => showCircleInviteSheet(context, ref, circle)),
          IconButton(tooltip: context.l10n.scShareSummary, icon: const Icon(Icons.ios_share_outlined), onPressed: () => _share(context, circle)),
          PopupMenuButton<String>(
            onSelected: (value) => value == 'edit' ? context.push('/circles/${circle.id}/edit') : _delete(context, circle),
            itemBuilder: (context) => [
              if (circle.canEdit) PopupMenuItem(value: 'edit', child: Text(context.l10n.scEdit)),
              PopupMenuItem(value: 'delete', child: Text(circle.isShared && !circle.isOrganizer ? context.l10n.scLeaveCircle : context.l10n.scDeleteCircle)),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(savingsCircleControllerProvider.notifier).syncRemote().catchError((Object error) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
        }),
        child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          if (circle.isShared) ...[
            _SharedBanner(circle: circle),
            const SizedBox(height: 12),
          ],
          _Hero(circle: circle),
          const SizedBox(height: 18),
          Text(context.l10n.scRounds, style: AppTheme.sectionStyle),
          const SizedBox(height: 10),
          SizedBox(
            height: 74,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: circle.rounds,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) => _RoundChip(circle: circle, round: index, selected: index == round, onTap: () => setState(() => _round = index)),
            ),
          ),
          const SizedBox(height: 16),
          _RoundPanel(circle: circle, round: round),
          if (circle.note.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(circle.note, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
          ],
        ],
      ),
      ),
    );
  }

  Future<void> _share(BuildContext context, SavingsCircle circle) async {
    final text = circleShareText(circle, formatDate: formatDate, formatMoney: formatMoney);
    await Share.share(text, subject: circle.name);
  }

  Future<void> _delete(BuildContext context, SavingsCircle circle) async {
    final leaving = circle.isShared && !circle.isOrganizer;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(leaving ? context.l10n.scLeaveConfirmTitle : context.l10n.scDeleteConfirmTitle),
        content: Text(leaving
            ? context.l10n.scLeaveConfirmBody(circle.name)
            : circle.isShared
                ? context.l10n.scDeleteSharedBody(circle.name)
                : context.l10n.scDeleteBody(circle.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.commonCancel)),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: AppTheme.negativeOn(Theme.of(context).brightness)), onPressed: () => Navigator.pop(context, true), child: Text(leaving ? context.l10n.scLeave : context.l10n.scDelete)),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(savingsCircleControllerProvider.notifier).delete(circle.id);
      if (context.mounted) context.pop();
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }
}

/// تنفيذ عملية على الجمعية مع عرض الخطأ (تعارض نسخة، شبكة، صلاحية).
Future<bool> _run(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (error) {
    if (context.mounted) {
      final message = error is FormatException ? error.message : (error is CircleVersionConflict ? error.toString() : userFacingError(error));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
    return false;
  }
}

class _SharedBanner extends StatelessWidget {
  const _SharedBanner({required this.circle});
  final SavingsCircle circle;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final text = circle.isOrganizer
        ? context.l10n.scSharedOrganizer
        : (circle.me == null ? context.l10n.scSharedRemoved : context.l10n.scSharedMember);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: AppTheme.neutralBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
      child: Row(children: [
        Icon(Icons.cloud_done_outlined, size: 18, color: AppTheme.neutralOn(brightness)),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: AppTheme.labelStyle.copyWith(fontSize: 12.5, color: AppTheme.textPrimaryOn(brightness)))),
      ]),
    );
  }
}

/// ورقة الدعوة: بتحوّل الجمعية لمشتركة (أول مرة) وبتعرض رمز الدعوة.
Future<void> showCircleInviteSheet(BuildContext context, WidgetRef ref, SavingsCircle circle) async {
  final block = ref.read(circleShareBlockProvider);
  if (block == CircleShareBlock.cloudOff) {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.cloud_off_rounded),
        title: Text(context.l10n.scCloudOffTitle),
        content: Text(context.l10n.scCloudOffBody),
        actions: [FilledButton(onPressed: () => Navigator.pop(dialogContext), child: Text(context.l10n.scOk))],
      ),
    );
    return;
  }
  if (block == CircleShareBlock.signedOut) {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.scShareTitle),
        content: Text(context.l10n.scShareNeedsLogin),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(context.l10n.scLater)),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.go('/auth');
            },
            child: Text(context.l10n.scSignIn),
          ),
        ],
      ),
    );
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _InviteSheet(circleId: circle.id),
  );
}

class _InviteSheet extends ConsumerStatefulWidget {
  const _InviteSheet({required this.circleId});
  final String circleId;

  @override
  ConsumerState<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<_InviteSheet> {
  String? _code;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _code = null;
      _error = null;
    });
    try {
      final code = await ref.read(savingsCircleControllerProvider.notifier).share(widget.circleId);
      if (mounted) setState(() => _code = code);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final circle = ref.watch(savingsCircleControllerProvider).where((item) => item.id == widget.circleId).firstOrNull;
    final code = _code;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.l10n.scInviteMembers, style: AppTheme.sectionStyle, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(context.l10n.scInviteHowTo, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
          const SizedBox(height: 20),
          if (_error != null) ...[
            Text(userFacingError(_error!), textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.negativeOn(brightness))),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _load, child: Text(context.l10n.scRetry)),
          ] else if (code == null)
            const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
          else ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
              child: SelectableText(code, textAlign: TextAlign.center, style: AppTheme.figureStyle.copyWith(fontSize: 34, letterSpacing: 6, color: AppTheme.brassOn(brightness))),
            ),
            const SizedBox(height: 8),
            Text(context.l10n.scValid7Days, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.send_rounded),
              label: Text(context.l10n.scSendInvite),
              onPressed: () => Share.share(
                context.l10n.scInviteMessage(circle?.name ?? '', code),
                subject: circle?.name,
              ),
            ),
            TextButton(onPressed: _load, child: Text(context.l10n.scNewCode)),
          ],
        ]),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.circle});
  final SavingsCircle circle;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final myRound = circle.myRound;
    final onSurface = AppTheme.heroOnSurfaceOn(brightness);
    final mutedOnHero = AppTheme.heroMutedOn(brightness);
    Widget stat(String label, String value) => Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: mutedOnHero)),
        const SizedBox(height: 3),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: onSurface)),
      ]),
    );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.l10n.scPotPerRound, style: AppTheme.labelStyle.copyWith(color: mutedOnHero)),
        const SizedBox(height: 4),
        Text(formatMoney(circle.pot), style: AppTheme.figureStyle.copyWith(fontSize: 32, color: onSurface)),
        const SizedBox(height: 16),
        Row(children: [
          stat(context.l10n.scStatContribution, '${formatMoney(circle.contribution)} ${circleFrequencyLabel(context.l10n, circle.frequency)}'),
          stat(context.l10n.scStatProgress, '${circle.payoutsDone.length} / ${circle.rounds}'),
          stat(context.l10n.scStatMyTurn, myRound == null ? '—' : '${myRound + 1} · ${formatDate(circle.roundDate(myRound))}'),
        ]),
      ]),
    );
  }
}

class _RoundChip extends StatelessWidget {
  const _RoundChip({required this.circle, required this.round, required this.selected, required this.onTap});
  final SavingsCircle circle;
  final int round;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final done = circle.isRoundComplete(round);
    final member = circle.members[round];
    final brass = AppTheme.brassOn(brightness);
    final color = done ? AppTheme.positiveOn(brightness) : (round == circle.currentRound ? brass : AppTheme.textMutedOn(brightness));
    return Material(
      color: selected ? brass.withValues(alpha: .14) : AppTheme.cardBgOn(brightness),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 104,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: selected ? brass : AppTheme.cardBorderOn(brightness))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Row(children: [
              Icon(done ? Icons.check_circle_rounded : (round == circle.currentRound ? Icons.timelapse_rounded : Icons.circle_outlined), size: 14, color: color),
              const SizedBox(width: 4),
              Flexible(child: Text(context.l10n.scRoundN(round + 1), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: color))),
            ]),
            const SizedBox(height: 4),
            Text(member.isMe ? context.l10n.scMe : member.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimaryOn(brightness))),
            Text(formatDate(circle.roundDate(round)), maxLines: 1, style: AppTheme.labelStyle.copyWith(fontSize: 10.5, color: AppTheme.textMutedOn(brightness))),
          ]),
        ),
      ),
    );
  }
}

class _RoundPanel extends ConsumerWidget {
  const _RoundPanel({required this.circle, required this.round});
  final SavingsCircle circle;
  final int round;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final controller = ref.read(savingsCircleControllerProvider.notifier);
    final recipient = circle.members[round];
    final paidCount = circle.paidCount(round);
    final allPaid = paidCount == circle.members.length;
    final payoutDone = circle.isRoundComplete(round);
    return Material(
      color: AppTheme.cardBgOn(brightness),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard), side: BorderSide(color: AppTheme.cardBorderOn(brightness))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${context.l10n.scRoundN(round + 1)} · ${formatDate(circle.roundDate(round))}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
            const SizedBox(height: 4),
            Text(recipient.isMe ? context.l10n.scYourPayout : context.l10n.scRecipient(recipient.name), style: AppTheme.sectionStyle),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  child: LinearProgressIndicator(value: paidCount / circle.members.length, minHeight: 6, color: AppTheme.positiveOn(brightness), backgroundColor: AppTheme.positiveBgOn(brightness)),
                ),
              ),
              const SizedBox(width: 10),
              Text(context.l10n.scPaidCount(paidCount, circle.members.length), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
            if (circle.canEdit)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(onPressed: () => _run(context, () => controller.setAllPaid(circle.id, round, !allPaid)), child: Text(allPaid ? context.l10n.scUnmarkAll : context.l10n.scMarkAllPaid)),
              )
            else
              const SizedBox(height: 8),
          ]),
        ),
        Divider(height: 1, color: AppTheme.cardBorderOn(brightness)),
        for (final member in circle.members)
          _MemberPaymentTile(circle: circle, round: round, member: member),
        Divider(height: 1, color: AppTheme.cardBorderOn(brightness)),
        Padding(
          padding: const EdgeInsets.all(16),
          child: !circle.canEdit
              ? Row(children: [
                  Icon(payoutDone ? Icons.check_circle_rounded : Icons.hourglass_empty_rounded, size: 18, color: payoutDone ? AppTheme.positiveOn(brightness) : AppTheme.textMutedOn(brightness)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(payoutDone ? context.l10n.scRoundPaidOut : context.l10n.scOrganizerConfirmsPayout, style: AppTheme.labelStyle)),
                ])
              : payoutDone
              ? OutlinedButton.icon(
                  onPressed: () => _run(context, () => controller.togglePayout(circle.id, round)),
                  icon: Icon(Icons.check_circle_rounded, color: AppTheme.positiveOn(brightness)),
                  label: Text(recipient.isMe ? context.l10n.scPaidOutToYouUndo : context.l10n.scPaidOutToUndo(recipient.name)),
                )
              : FilledButton.icon(
                  onPressed: () async {
                    final ok = await _run(context, () => controller.togglePayout(circle.id, round));
                    if (ok && recipient.isMe && context.mounted) await _offerRecord(context, ref, circle, round, payout: true);
                  },
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(recipient.isMe ? context.l10n.scIReceivedPayout : context.l10n.scHandedOver(formatMoney(circle.pot), recipient.name)),
                ),
        ),
      ]),
    );
  }
}

class _MemberPaymentTile extends ConsumerWidget {
  const _MemberPaymentTile({required this.circle, required this.round, required this.member});
  final SavingsCircle circle;
  final int round;
  final CircleMember member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final paid = circle.isPaid(round, member.id);
    return CheckboxListTile(
      value: paid,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: AppTheme.positiveOn(brightness),
      title: Text(member.isMe ? context.l10n.scNameIsMe(member.name) : member.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(paid ? context.l10n.scPaid : context.l10n.scNotPaidYet, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: paid ? AppTheme.positiveOn(brightness) : AppTheme.textMutedOn(brightness))),
      secondary: !paid && member.phone != null && !member.isMe
          ? IconButton(
              tooltip: context.l10n.scRemindToPay,
              icon: Icon(Icons.chat_outlined, color: AppTheme.brassOn(brightness)),
              onPressed: () => _remind(context, member),
            )
          : null,
      // بجمعية مشتركة العضو بيعلّم دفعته هو بس.
      onChanged: !circle.canTogglePayment(member.id)
          ? null
          : (_) async {
              final ok = await _run(context, () => ref.read(savingsCircleControllerProvider.notifier).togglePaid(circle.id, round, member.id));
              if (ok && !paid && member.isMe && context.mounted) await _offerRecord(context, ref, circle, round, payout: false);
            },
    );
  }

  Future<void> _remind(BuildContext context, CircleMember member) async {
    final message = context.l10n.scReminderMessage(member.name, circle.name, round + 1, formatMoney(circle.contribution));
    final phone = member.phone!.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri(scheme: 'sms', path: phone, queryParameters: {'body': message});
    if (!await launchUrl(uri)) {
      await Share.share(message);
    }
  }
}

/// بعد تعليم دفعتي/قبضي: عرض لتسجيلها كعملية بالمال (مصروف/دخل).
Future<void> _offerRecord(BuildContext context, WidgetRef ref, SavingsCircle circle, int round, {required bool payout}) async {
  final finance = ref.read(financeControllerProvider).valueOrNull;
  if (finance == null || finance.accounts.isEmpty) return;
  var accountId = finance.accounts.where((account) => account.active).firstOrNull?.id ?? finance.accounts.first.id;
  final record = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text(payout ? context.l10n.scRecordPayoutTitle : context.l10n.scRecordPaymentTitle),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(payout ? context.l10n.scRecordIncomeBody(formatMoney(circle.pot), savingsCircleCategoryName) : context.l10n.scRecordExpenseBody(formatMoney(circle.contribution), savingsCircleCategoryName)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: accountId,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.l10n.commonAccount),
            items: [for (final account in finance.accounts.where((item) => item.active)) DropdownMenuItem(value: account.id, child: Text(account.name))],
            onChanged: (value) => setDialogState(() => accountId = value ?? accountId),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.scNo)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(context.l10n.pcRecord)),
        ],
      ),
    ),
  );
  if (record != true) return;
  try {
    await ref.read(savingsCircleControllerProvider.notifier).recordInFinance(circle: circle, round: round, payout: payout, accountId: accountId);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.scRecordedInMoney)));
  } catch (error) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
  }
}

/// اختصار للترجمات داخل هالملف.
extension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
