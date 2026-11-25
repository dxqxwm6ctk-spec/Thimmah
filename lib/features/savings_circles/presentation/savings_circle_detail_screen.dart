import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/presentation/finance_controller.dart';
import '../domain/savings_circle.dart';
import 'savings_circle_controller.dart';
import 'savings_circles_screen.dart' show circleFrequencyLabel;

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
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('الجمعية غير موجودة')));
    }
    final round = (_round ?? circle.currentRound).clamp(0, circle.rounds - 1);
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        title: Text(circle.name),
        actions: [
          IconButton(tooltip: 'مشاركة مع الأعضاء', icon: const Icon(Icons.ios_share_outlined), onPressed: () => _share(context, circle)),
          PopupMenuButton<String>(
            onSelected: (value) => value == 'edit' ? context.push('/circles/${circle.id}/edit') : _delete(context, circle),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'edit', child: Text('تعديل')),
              PopupMenuItem(value: 'delete', child: Text('حذف الجمعية')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          _Hero(circle: circle),
          const SizedBox(height: 18),
          Text('الأدوار', style: AppTheme.sectionStyle),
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
    );
  }

  Future<void> _share(BuildContext context, SavingsCircle circle) async {
    final text = circleShareText(circle, formatDate: formatDate, formatMoney: formatMoney);
    await Share.share(text, subject: circle.name);
  }

  Future<void> _delete(BuildContext context, SavingsCircle circle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الجمعية؟'),
        content: Text('رح تنحذف «${circle.name}» وكل سجل دفعاتها. العمليات اللي سجّلتها بالمال ما بتنحذف.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: AppTheme.negativeOn(Theme.of(context).brightness)), onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(savingsCircleControllerProvider.notifier).delete(circle.id);
    if (context.mounted) context.pop();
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
        Text('المبلغ لكل دور', style: AppTheme.labelStyle.copyWith(color: mutedOnHero)),
        const SizedBox(height: 4),
        Text(formatMoney(circle.pot), style: AppTheme.figureStyle.copyWith(fontSize: 32, color: onSurface)),
        const SizedBox(height: 16),
        Row(children: [
          stat('الدفعة', '${formatMoney(circle.contribution)} ${circleFrequencyLabel(circle.frequency)}'),
          stat('التقدّم', '${circle.payoutsDone.length} / ${circle.rounds}'),
          stat('دوري', myRound == null ? '—' : '${myRound + 1} · ${formatDate(circle.roundDate(myRound))}'),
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
              Flexible(child: Text('الدور ${round + 1}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: color))),
            ]),
            const SizedBox(height: 4),
            Text(member.isMe ? 'أنا' : member.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimaryOn(brightness))),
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
            Text('الدور ${round + 1} · ${formatDate(circle.roundDate(round))}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
            const SizedBox(height: 4),
            Text(recipient.isMe ? 'دورك تقبض 🎉' : 'يقبض: ${recipient.name}', style: AppTheme.sectionStyle),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  child: LinearProgressIndicator(value: paidCount / circle.members.length, minHeight: 6, color: AppTheme.positiveOn(brightness), backgroundColor: AppTheme.positiveBgOn(brightness)),
                ),
              ),
              const SizedBox(width: 10),
              Text('دفع $paidCount من ${circle.members.length}', style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: () => controller.setAllPaid(circle.id, round, !allPaid), child: Text(allPaid ? 'إلغاء تعليم الكل' : 'علّم الكل دافع')),
            ),
          ]),
        ),
        Divider(height: 1, color: AppTheme.cardBorderOn(brightness)),
        for (final member in circle.members)
          _MemberPaymentTile(circle: circle, round: round, member: member),
        Divider(height: 1, color: AppTheme.cardBorderOn(brightness)),
        Padding(
          padding: const EdgeInsets.all(16),
          child: payoutDone
              ? OutlinedButton.icon(
                  onPressed: () => controller.togglePayout(circle.id, round),
                  icon: Icon(Icons.check_circle_rounded, color: AppTheme.positiveOn(brightness)),
                  label: Text('انسلّم المبلغ لـ${recipient.isMe ? 'ك' : ' ${recipient.name}'} (تراجع)'),
                )
              : FilledButton.icon(
                  onPressed: () async {
                    await controller.togglePayout(circle.id, round);
                    if (recipient.isMe && context.mounted) await _offerRecord(context, ref, circle, round, payout: true);
                  },
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(recipient.isMe ? 'استلمت مبلغ الجمعية' : 'تم تسليم ${formatMoney(circle.pot)} لـ${recipient.name}'),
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
      title: Text(member.isMe ? '${member.name} (أنا)' : member.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(paid ? 'دفع' : 'لسا ما دفع', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: paid ? AppTheme.positiveOn(brightness) : AppTheme.textMutedOn(brightness))),
      secondary: !paid && member.phone != null && !member.isMe
          ? IconButton(
              tooltip: 'تذكير بالدفع',
              icon: Icon(Icons.chat_outlined, color: AppTheme.brassOn(brightness)),
              onPressed: () => _remind(member),
            )
          : null,
      onChanged: (_) async {
        await ref.read(savingsCircleControllerProvider.notifier).togglePaid(circle.id, round, member.id);
        if (!paid && member.isMe && context.mounted) await _offerRecord(context, ref, circle, round, payout: false);
      },
    );
  }

  Future<void> _remind(CircleMember member) async {
    final message = 'مرحبا ${member.name}، تذكير بدفعة جمعية «${circle.name}» (الدور ${round + 1}): ${formatMoney(circle.contribution)}';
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
        title: Text(payout ? 'تسجيل القبض بالمال؟' : 'تسجيل دفعتك بالمال؟'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(payout ? 'دخل بقيمة ${formatMoney(circle.pot)} تحت تصنيف «$savingsCircleCategoryName».' : 'مصروف بقيمة ${formatMoney(circle.contribution)} تحت تصنيف «$savingsCircleCategoryName».'),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: accountId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'الحساب'),
            items: [for (final account in finance.accounts.where((item) => item.active)) DropdownMenuItem(value: account.id, child: Text(account.name))],
            onChanged: (value) => setDialogState(() => accountId = value ?? accountId),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('لا')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('سجّل')),
        ],
      ),
    ),
  );
  if (record != true) return;
  try {
    await ref.read(savingsCircleControllerProvider.notifier).recordInFinance(circle: circle, round: round, payout: payout, accountId: accountId);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('انسجّلت بالمال')));
  } catch (error) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
  }
}
