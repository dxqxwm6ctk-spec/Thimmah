import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_ui.dart';
import 'shared_space_controller.dart';

/// مشاركة مساحة محلية لأول مرة — ينشئها على الخادم ويرسل رمز دعوة.
Future<void> showSpaceShareSheet(BuildContext context, WidgetRef ref, Space space) async {
  if (!ref.read(sharedSpaceAvailableProvider)) {
    showSpaceError(context, FormatException(AppLocalizations.of(context).spaceSharingRequiresSignIn));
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
    final l = AppLocalizations.of(context);
    final space = widget.space;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SpaceSheetHeader(title: l.spaceShareSpaceTitle(space.name), subtitle: l.spaceLocalMembersWillMove(space.activeMembers.length)),
      const SizedBox(height: 15),
      SpaceInfoNote.text(Icons.info_outline_rounded, l.spaceLocalMembersGuestNote),
      const SizedBox(height: 15),
      Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: spaceSoftFill(b), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Icon(Icons.vpn_key_outlined, size: 18, color: spaceMutedText(b)),
          const SizedBox(width: 10),
          Expanded(child: Text(inviteCode ?? l.spaceCodeCreatedOnSend, style: inviteCode == null ? AppTheme.labelStyle.copyWith(color: spaceMutedText(b)) : AppTheme.eyebrowMonoStyle.copyWith(fontSize: 15, letterSpacing: 3, color: spaceSecondaryText(b)))),
          if (inviteCode != null) TextButton(onPressed: _copy, child: Text(l.spaceCopy)),
        ]),
      ),
      const SizedBox(height: 15),
      SpacePrimaryButton(label: l.spaceSendInvite, busy: busy, onPressed: _send),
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
    if (code == null || !mounted) return;
    await Share.share(AppLocalizations.of(context).spaceInviteShareMessage(widget.space.name, code));
  }

  Future<void> _copy() async {
    final code = await _ensureInvite();
    if (code == null) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).spaceInviteCodeCopied)));
  }
}
