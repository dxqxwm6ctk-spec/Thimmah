import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart' show DashedRoundedBorder;
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';
import 'shared_space_controller.dart';

/// قائمة المساحات (S1) — تُفتح من رقاقة «المساحات» بتبويب المال، نفس
/// نمط الإيجارات: صفحة ثانوية بلا تبويب جديد بالتنقّل السفلي.
class SpacesScreen extends ConsumerWidget {
  const SpacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final spaces = ref.watch(spaceControllerProvider).valueOrNull ?? const <Space>[];
    ref.watch(sharedSpaceControllerProvider);
    final sharingAvailable = ref.watch(sharedSpaceAvailableProvider);
    final active = spaces.where((item) => !item.archived).toList()..sort((a, c) => _urgency(a).compareTo(_urgency(c)));
    final archivedCount = spaces.where((item) => item.archived).length;

    var totalOwedToMe = 0.0, totalOwedByMe = 0.0;
    for (final space in active) {
      final net = space.netBalanceOf(space.members.isEmpty ? '' : space.members.first.id);
      if (net > 0) totalOwedToMe += net;
      if (net < 0) totalOwedByMe += -net;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('المساحات', style: AppTheme.titleStyle.copyWith(fontSize: 22)),
        actions: [
          if (sharingAvailable) IconButton(tooltip: 'لديّ رمز دعوة', onPressed: () => context.push('/spaces/invite'), icon: const Icon(Icons.vpn_key_outlined)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/spaces/new'),
        backgroundColor: AppTheme.brassOn(b),
        foregroundColor: b == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
        shape: const StadiumBorder(),
        child: const Icon(Icons.add_rounded, size: 26),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(sharedSpaceControllerProvider.notifier).load(),
        child: spaces.isEmpty ? _empty(context, b, sharingAvailable) : _list(context, b, active, archivedCount, totalOwedToMe, totalOwedByMe),
      ),
    );
  }

  int _urgency(Space space) {
    final net = space.members.isEmpty ? 0.0 : space.netBalanceOf(space.members.first.id);
    if (net.abs() < 0.01) return 2;
    return net < 0 ? 0 : 1;
  }

  Widget _empty(BuildContext context, Brightness b, bool sharingAvailable) => ListView(
    padding: const EdgeInsets.fromLTRB(22, 40, 22, 40),
    children: [
      DashedRoundedBox(
        child: Column(children: [
          SpaceIconTile(icon: Icons.groups_rounded, color: spaceBrass(b), background: AppTheme.proBgOn(b), size: 64, radius: 18, iconSize: 32),
          const SizedBox(height: 16),
          Text('ابدأ أول مساحة مشتركة', textAlign: TextAlign.center, style: AppTheme.sectionStyle.copyWith(fontSize: 19, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text('رحلة، سكن مشترك، أو عائلة — كل مصروف يُقسَّم لحظة إضافته، والتسوية تصير بأقل عدد تحويلات.', textAlign: TextAlign.center, style: AppTheme.bodyStyle.copyWith(fontSize: 14, height: 1.7, color: spaceSecondaryText(b))),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(onPressed: () => context.push('/spaces/new'), icon: const Icon(Icons.add_rounded, size: 19), label: const Text('مساحة جديدة')),
          if (sharingAvailable) ...[const SizedBox(height: 6), TextButton(onPressed: () => context.push('/spaces/invite'), child: const Text('لديك رمز دعوة؟'))],
        ]),
      ),
    ],
  );

  Widget _list(BuildContext context, Brightness b, List<Space> active, int archivedCount, double owedToMe, double owedByMe) => ListView(
    padding: const EdgeInsets.fromLTRB(22, 4, 22, 100),
    children: [
      SpaceHero(children: [
        Row(children: [
          Expanded(child: SpaceHeroLabel('لك في كل المساحات')),
          Expanded(child: SpaceHeroLabel('عليك')),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: Text(spaceAmount(owedToMe), style: spaceFigure(26, color: AppTheme.healthBadgeGreen))),
          Expanded(child: Text(spaceAmount(owedByMe), style: spaceFigure(26, color: AppTheme.darkCardSalmon))),
        ]),
      ]),
      const SizedBox(height: 13),
      for (final space in active) ...[_spaceRow(context, b, space), const SizedBox(height: 9)],
      if (archivedCount > 0) ...[
        const SizedBox(height: 4),
        InkWell(
          onTap: () => context.push('/spaces/archived'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Expanded(child: Text('مساحات مؤرشفة · $archivedCount', style: AppTheme.labelStyle.copyWith(color: spaceMutedText(b)))),
              Icon(spaceChevron(context), size: 18, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
            ]),
          ),
        ),
      ],
    ],
  );

  Widget _spaceRow(BuildContext context, Brightness b, Space space) {
    final me = space.members.isEmpty ? null : space.members.first;
    final net = me == null ? 0.0 : space.netBalanceOf(me.id);
    final isPot = space.isPot;
    return SpaceCard(
      padding: const EdgeInsets.all(15),
      onTap: () => context.push('/spaces/${space.id}'),
      child: isPot ? _potRow(b, space) : _splitRow(b, space, net),
    );
  }

  Widget _splitRow(Brightness b, Space space, double net) => Row(children: [
    SpaceIconTile(icon: spaceKindIcon(space.kind), color: spaceKindColor(space.kind, b), background: spaceKindBg(space.kind, b)),
    const SizedBox(width: 12),
    Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(space.name, style: AppTheme.bodyStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text('${space.activeMembers.length} أعضاء · ${space.activeExpenses.isEmpty ? 'لا نشاط بعد' : 'آخر نشاط ${spaceShortDate(space.activeExpenses.first.date)}'}', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
        if (space.budget != null) ...[
          const SizedBox(height: 8),
          _budgetBar(b, space),
        ],
      ]),
    ),
    if (net.abs() >= 0.01) ...[
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
        Text(net >= 0 ? 'لك' : 'عليك', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
        Text(spaceAmount(net.abs()), style: AppTheme.bodyStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: net >= 0 ? AppTheme.positiveOn(b) : AppTheme.negativeOn(b), fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    ],
  ]);

  Widget _potRow(Brightness b, Space space) => Row(children: [
    SpaceIconTile(icon: spaceKindIcon(space.kind), color: spaceKindColor(space.kind, b), background: spaceKindBg(space.kind, b)),
    const SizedBox(width: 12),
    Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(space.name, style: AppTheme.bodyStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text('صندوق مشترك · ${space.activeMembers.length} أعضاء', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
      ]),
    ),
    const SizedBox(width: 8),
    Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
      Text('في الصندوق', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
      Text(spaceAmount(space.potBalance), style: AppTheme.bodyStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
    ]),
  ]);

  Widget _budgetBar(Brightness b, Space space) {
    final budget = space.budget!;
    final fraction = budget <= 0 ? 0.0 : (space.totalSpent / budget).clamp(0.0, 1.0);
    final daysLeft = space.endDate?.difference(DateTime.now()).inDays;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: SizedBox(height: 6, child: LinearProgressIndicator(value: fraction, backgroundColor: spaceSoftFill(b), valueColor: AlwaysStoppedAnimation(AppTheme.neutralOn(b)))),
      ),
      const SizedBox(height: 6),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(
          child: Text('${spaceAmount(space.totalSpent)} من ميزانية ${spaceAmount(budget)} $spaceCurrency', overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b), fontFeatures: const [FontFeature.tabularFigures()])),
        ),
        if (daysLeft != null && daysLeft >= 0) ...[
          const SizedBox(width: 6),
          Text(daysLeft == 0 ? 'ينتهي اليوم' : 'باقي $daysLeft ${daysLeft == 1 ? 'يوم' : (daysLeft == 2 ? 'يومان' : 'أيام')}', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
        ],
      ]),
    ]);
  }
}

class DashedRoundedBox extends StatelessWidget {
  const DashedRoundedBox({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return DashedRoundedBorder(
      color: spacePillBorder(b),
      radius: 20,
      strokeWidth: 1,
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36), decoration: BoxDecoration(color: AppTheme.cardBgOn(b), borderRadius: BorderRadius.circular(20)), child: child),
    );
  }
}
