import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_share_sheet.dart';
import 'space_ui.dart';
import 'shared_space_controller.dart';

/// إعدادات المساحة — الأعضاء، المشاركة، إعادة تسمية، حذف/مغادرة.
class SpaceSettingsScreen extends ConsumerWidget {
  const SpaceSettingsScreen({super.key, required this.spaceId});
  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceNotFound)));
    final sharingAvailable = ref.watch(sharedSpaceAvailableProvider);

    return Scaffold(
      appBar: AppBar(leading: IconButton(icon: Icon(spaceBackArrow(context)), onPressed: () => context.pop()), title: Text(l.spaceSettingsTitle, style: AppTheme.titleStyle.copyWith(fontSize: 20))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 30),
        children: [
          Text(l.spaceMembersCountHeading(space.activeMembers.length), style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          SpaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
            child: Column(children: [
              for (final (index, member) in space.activeMembers.indexed)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(border: index < space.activeMembers.length - 1 ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
                  child: Row(children: [
                    SpaceAvatar(member, size: 34, showGuestBadge: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(space.members.isNotEmpty && space.members.first.id == member.id ? l.rentYou : member.name, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w500)),
                        if (member.isAdmin) Text(l.spaceAdminTag, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))) else if (member.isGuest) Text(l.spaceGuest, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
                      ]),
                    ),
                    if (!(space.members.isNotEmpty && space.members.first.id == member.id))
                      IconButton(visualDensity: VisualDensity.compact, icon: Icon(Icons.close_rounded, size: 19, color: spaceMutedText(b)), onPressed: () => _removeMember(context, ref, space, member)),
                  ]),
                ),
              InkWell(
                onTap: () => _addMemberDialog(context, ref, space),
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 13), child: Row(children: [Icon(Icons.add_rounded, size: 20, color: spaceBrass(b)), const SizedBox(width: 12), Text(l.spaceAddMember, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: spaceBrass(b)))])),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          if (sharingAvailable) ...[
            SpaceCard(
              radius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              onTap: () => space.isShared ? _shareLinkSheet(context, ref, space) : showSpaceShareSheet(context, ref, space),
              child: Row(children: [
                Icon(space.isShared ? Icons.group_rounded : Icons.group_add_outlined, size: 20, color: spaceMutedText(b)),
                const SizedBox(width: 12),
                Expanded(child: Text(space.isShared ? l.spaceSharingAndInvite : l.spaceShareWithOthers, style: AppTheme.bodyStyle.copyWith(fontSize: 14))),
                Icon(spaceChevron(context), size: 18, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
              ]),
            ),
            const SizedBox(height: 13),
          ],
          SpaceCard(
            radius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
            onTap: () => context.push('/spaces/$spaceId/edit'),
            child: Row(children: [Icon(Icons.edit_outlined, size: 20, color: spaceMutedText(b)), const SizedBox(width: 12), Expanded(child: Text(l.spaceEditTitle, style: AppTheme.bodyStyle.copyWith(fontSize: 14))), Icon(spaceChevron(context), size: 18, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive)]),
          ),
          const SizedBox(height: 16),
          Material(
            color: AppTheme.dangerBgOn(b),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: AppTheme.dangerBorderOn(b))),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _confirmDelete(context, ref, space),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                child: Row(children: [
                  Icon(space.isShared ? Icons.logout_rounded : Icons.delete_outline_rounded, size: 20, color: AppTheme.negativeOn(b)),
                  const SizedBox(width: 13),
                  Expanded(child: Text(space.isShared ? l.spaceLeaveSpace : l.spaceDeleteSpace, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, color: AppTheme.negativeOn(b)))),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addMemberDialog(BuildContext context, WidgetRef ref, Space space) async {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController();
    var isGuest = true;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.spaceAddMember),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: controller, autofocus: true, decoration: InputDecoration(hintText: l.spaceName)),
            CheckboxListTile(contentPadding: EdgeInsets.zero, value: isGuest, onChanged: (value) => setState(() => isGuest = value ?? true), title: Text(l.spaceGuestNoAccount), controlAffinity: ListTileControlAffinity.leading),
          ]),
          actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)), TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.spaceAdd))],
        ),
      ),
    );
    if (result == true && controller.text.trim().isNotEmpty) await ref.read(spaceControllerProvider.notifier).addMember(space.id, controller.text.trim(), isGuest: isGuest);
  }

  Future<void> _removeMember(BuildContext context, WidgetRef ref, Space space, SpaceMember member) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(title: Text(l.spaceRemoveMemberTitle(spaceFirstName(member.name))), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)), TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.spaceRemove))]),
    );
    if (ok == true) await ref.read(spaceControllerProvider.notifier).removeMember(space.id, member.id);
  }

  Future<void> _shareLinkSheet(BuildContext context, WidgetRef ref, Space space) async {
    try {
      final l = AppLocalizations.of(context);
      final shared = await ref.read(sharedSpaceControllerProvider.notifier).refreshInvite(space.sharedSpaceId!);
      if (!context.mounted || shared.inviteCode == null) return;
      await Share.share(l.spaceInviteShareMessage(space.name, shared.inviteCode!));
    } catch (error) {
      if (context.mounted) showSpaceError(context, error);
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Space space) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(space.isShared ? l.spaceLeaveSpaceQuestion : l.spaceDeleteSpaceQuestion),
        content: Text(space.isShared ? l.spaceLeaveSpaceNote : l.spaceDeleteSpaceNote),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.rentCancel)), TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(space.isShared ? l.spaceLeaveShort : l.rentDelete, style: TextStyle(color: AppTheme.negativeOn(Theme.of(dialogContext).brightness))))],
      ),
    );
    if (ok != true || !context.mounted) return;
    if (space.isShared) await ref.read(sharedSpaceControllerProvider.notifier).leaveSpace(space);
    await ref.read(spaceControllerProvider.notifier).deleteSpace(space.id);
    if (context.mounted) context.go('/spaces');
  }
}
