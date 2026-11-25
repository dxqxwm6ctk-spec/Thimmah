import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/shared_space.dart';
import 'space_ui.dart';
import 'shared_space_controller.dart';

/// قبول دعوة مساحة — رمز، معاينة، قبول.
class SpaceInviteScreen extends ConsumerStatefulWidget {
  const SpaceInviteScreen({super.key});
  @override
  ConsumerState<SpaceInviteScreen> createState() => _SpaceInviteScreenState();
}

class _SpaceInviteScreenState extends ConsumerState<SpaceInviteScreen> {
  final code = TextEditingController();
  SpaceInvitePreview? preview;
  bool busy = false;

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final available = ref.watch(sharedSpaceAvailableProvider);
    return Scaffold(
      appBar: AppBar(leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.canPop() ? context.pop() : context.go('/spaces')), title: Text(l.rentBrand, style: AppTheme.sectionStyle.copyWith(fontWeight: FontWeight.w700)), centerTitle: true),
      body: SafeArea(
        child: !available
            ? Padding(padding: const EdgeInsets.all(28), child: Center(child: Text(l.spaceSignInToAcceptInvite, textAlign: TextAlign.center, style: AppTheme.bodyStyle.copyWith(color: spaceSecondaryText(b)))))
            : preview == null
                ? _codeEntry(l, b)
                : _preview(l, b, preview!),
      ),
    );
  }

  Widget _codeEntry(AppLocalizations l, Brightness b) => ListView(padding: const EdgeInsets.fromLTRB(22, 20, 22, 20), children: [
    SpaceIconTile(icon: Icons.vpn_key_outlined, color: spaceBrass(b), background: AppTheme.proBgOn(b), size: 56, radius: 16, iconSize: 28),
    const SizedBox(height: 16),
    Text(l.rentEnterInviteCode, style: AppTheme.titleStyle.copyWith(fontSize: 24)),
    const SizedBox(height: 6),
    Text(l.spaceInviteCodeHint, style: AppTheme.bodyStyle.copyWith(fontSize: 14, height: 1.7, color: spaceSecondaryText(b))),
    const SizedBox(height: 18),
    TextField(controller: code, autofocus: true, textCapitalization: TextCapitalization.characters, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: AppTheme.eyebrowMonoStyle.copyWith(fontSize: 24, letterSpacing: 6), decoration: const InputDecoration(hintText: 'XXXXXX'), onSubmitted: (_) => _lookup()),
    const SizedBox(height: 18),
    SpacePrimaryButton(label: l.spacePreviewInvite, busy: busy, onPressed: _lookup),
  ]);

  Widget _preview(AppLocalizations l, Brightness b, SpaceInvitePreview invite) => Column(children: [
    Expanded(
      child: ListView(padding: const EdgeInsets.fromLTRB(22, 14, 22, 10), children: [
        Row(children: [
          Container(width: 48, height: 48, alignment: Alignment.center, decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(b), shape: BoxShape.circle), child: Icon(Icons.groups_rounded, color: AppTheme.heroOnSurfaceOn(b))),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(invite.name, style: AppTheme.sectionStyle.copyWith(fontSize: 19, fontWeight: FontWeight.w700)),
              Text('${invite.creatorName.isEmpty ? l.spaceOneOfTheMembers : spaceFirstName(invite.creatorName)} ${l.spaceInvitesYou} · ${l.spaceMembersCount(invite.memberCount)}', style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: spaceSecondaryText(b))),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        SpaceInfoNote.text(Icons.sync_alt_rounded, l.spaceInvitePrivacyNote),
      ]),
    ),
    Padding(padding: const EdgeInsets.fromLTRB(22, 10, 22, 16), child: SpacePrimaryButton(label: l.spaceAcceptAndJoin, busy: busy, onPressed: _accept)),
  ]);

  Future<void> _lookup() async {
    final l = AppLocalizations.of(context);
    if (code.text.trim().length < 4) {
      showSpaceError(context, FormatException(l.rentEnterFullCode));
      return;
    }
    setState(() => busy = true);
    try {
      final result = await ref.read(sharedSpaceControllerProvider.notifier).previewInvite(code.text);
      if (!mounted) return;
      if (result == null) {
        showSpaceError(context, FormatException(l.rentInvalidCode));
      } else {
        setState(() => preview = result);
      }
    } catch (error) {
      if (mounted) showSpaceError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _accept() async {
    setState(() => busy = true);
    try {
      final space = await ref.read(sharedSpaceControllerProvider.notifier).acceptInvite(code.text);
      if (!mounted) return;
      if (space != null) {
        context.canPop() ? context.pushReplacement('/spaces/${space.id}') : context.go('/spaces/${space.id}');
      } else {
        context.canPop() ? context.pop() : context.go('/spaces');
      }
    } catch (error) {
      if (mounted) showSpaceError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
