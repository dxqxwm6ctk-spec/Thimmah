import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/space_models.dart';
import 'space_ui.dart';
import 'shared_space_controller.dart';

/// مشاركة مساحة محلية لأول مرة — ينشئها على الخادم ويرسل رمز دعوة.
Future<void> showSpaceShareSheet(BuildContext context, WidgetRef ref, Space space) async {
  if (!ref.read(sharedSpaceAvailableProvider)) {
    showSpaceError(context, const FormatException('المشاركة تتطلّب تسجيل الدخول'));
    return;
  }
  await showSpaceSheet<void>(context, builder: (_) => _ShareSheet(space: space));
}

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({required this.space});
  final Space space;
  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  String? inviteCode;
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final space = widget.space;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SpaceSheetHeader(title: 'مشاركة «${space.name}»', subtitle: '${space.activeMembers.length} أعضاء محليون سينتقلون للمساحة المشتركة'),
      const SizedBox(height: 15),
      SpaceInfoNote.text(Icons.info_outline_rounded, 'الأعضاء المحليون (بدون حساب فعلي) يبقون كضيوف — يدعوهم الأعضاء الحقيقيون لاحقاً بنفس رمز المساحة.'),
      const SizedBox(height: 15),
      Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: spaceSoftFill(b), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Icon(Icons.vpn_key_outlined, size: 18, color: spaceMutedText(b)),
          const SizedBox(width: 10),
          Expanded(child: Text(inviteCode ?? 'يُنشأ الرمز عند الإرسال', style: inviteCode == null ? AppTheme.labelStyle.copyWith(color: spaceMutedText(b)) : AppTheme.eyebrowMonoStyle.copyWith(fontSize: 15, letterSpacing: 3, color: spaceSecondaryText(b)))),
          if (inviteCode != null) TextButton(onPressed: _copy, child: const Text('نسخ')),
        ]),
      ),
      const SizedBox(height: 15),
      SpacePrimaryButton(label: 'إرسال الدعوة', busy: busy, onPressed: _send),
    ]);
  }

  Future<String?> _ensureInvite() async {
    if (inviteCode != null) return inviteCode;
    setState(() => busy = true);
    try {
      final shared = await ref.read(sharedSpaceControllerProvider.notifier).shareSpace(widget.space);
      if (mounted) setState(() => inviteCode = shared.inviteCode);
      return shared.inviteCode;
    } catch (error) {
      if (mounted) showSpaceError(context, error);
      return null;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _send() async {
    final code = await _ensureInvite();
    if (code == null) return;
    await Share.share('أدعوك لمساحة «${widget.space.name}» في ذمّة.\nافتح ذمّة ← المال ← المساحات ← «لديّ رمز دعوة» وأدخل الرمز:\n$code');
  }

  Future<void> _copy() async {
    final code = await _ensureInvite();
    if (code == null) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نُسخ رمز الدعوة')));
  }
}
