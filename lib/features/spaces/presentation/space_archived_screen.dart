import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';

/// مساحات مؤرشفة — رحلات وأعمال انتهت، محفوظة للبحث بلا إشغال القائمة
/// الرئيسية.
class SpaceArchivedScreen extends ConsumerWidget {
  const SpaceArchivedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final archived = (ref.watch(spaceControllerProvider).valueOrNull ?? const []).where((item) => item.archived).toList();
    return Scaffold(
      appBar: AppBar(leading: IconButton(icon: Icon(spaceBackArrow(context)), onPressed: () => context.pop()), title: Text(l.spaceArchivedTitle, style: AppTheme.titleStyle.copyWith(fontSize: 20))),
      body: archived.isEmpty
          ? Padding(padding: const EdgeInsets.all(30), child: Center(child: Text(l.spaceNoArchived, style: AppTheme.labelStyle.copyWith(color: spaceMutedText(b)))))
          : ListView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 30),
              children: [
                for (final space in archived) ...[
                  SpaceCard(
                    padding: const EdgeInsets.all(15),
                    onTap: () => context.push('/spaces/${space.id}/summary'),
                    child: Row(children: [
                      SpaceIconTile(icon: spaceKindIcon(space.kind), color: spaceMutedText(b), background: spaceSoftFill(b)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(space.name, style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
                          Text('${l.spaceMembersCount(space.activeMembers.length)} · ${spaceAmount(space.totalSpent)} $spaceCurrency', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
                        ]),
                      ),
                      Icon(spaceChevron(context), size: 18, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
                    ]),
                  ),
                  const SizedBox(height: 9),
                ],
              ],
            ),
    );
  }
}
