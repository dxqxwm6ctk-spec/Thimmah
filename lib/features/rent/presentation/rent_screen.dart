import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart' show DashedRoundedBorder;
import '../domain/rent_models.dart';
import 'rent_controller.dart';
import 'rent_ui.dart';
import 'shared_rent_controller.dart';

enum _RentFilter { all, paid, due, late, upcoming }

/// الإيجارات (T1 فارغ، T2 اللوحة) — صفحة ثانوية مثل التقويم المالي،
/// تُفتح من رقاقة «الإيجارات» بتبويب المال. القائمة مرتّبة حسب الإلحاح:
/// المتأخر أولاً، ثم المستحق قريباً، ثم المدفوع.
class RentScreen extends ConsumerStatefulWidget {
  const RentScreen({super.key});
  @override
  ConsumerState<RentScreen> createState() => _RentScreenState();
}

class _RentScreenState extends ConsumerState<RentScreen> {
  _RentFilter filter = _RentFilter.all;
  String query = '';

  AppLocalizations get l => AppLocalizations.of(context);

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final contracts = ref.watch(rentControllerProvider).valueOrNull ?? const <RentContract>[];
    // مجرّد المراقبة تكفي لتحميل العقود المشتركة ومزامنتها محلياً.
    ref.watch(sharedRentControllerProvider);
    final sharingAvailable = ref.watch(sharedRentAvailableProvider);
    final active = contracts.where((item) => !item.ended).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.rentTitle, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
        actions: [
          if (sharingAvailable)
            IconButton(tooltip: l.rentHaveInviteCode, onPressed: () => context.push('/rent/invite'), icon: const Icon(Icons.vpn_key_outlined)),
          if (active.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 14),
              child: _SquareIconButton(icon: Icons.bar_chart_rounded, onTap: () => context.push('/rent/stats')),
            ),
        ],
      ),
      floatingActionButton: active.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showRentRoleSheet(context),
              backgroundColor: AppTheme.brassOn(b),
              foregroundColor: b == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.rentNew, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(sharedRentControllerProvider.notifier).load(),
        child: contracts.isEmpty ? _empty(context, b, sharingAvailable) : _dashboard(context, b, contracts),
      ),
    );
  }

  Widget _empty(BuildContext context, Brightness b, bool sharingAvailable) => ListView(
    padding: const EdgeInsets.fromLTRB(22, 40, 22, 40),
    children: [
      DashedBox(
        child: Column(children: [
          RentIconTile(icon: Icons.home_work_rounded, color: rentBrass(b), background: AppTheme.proBgOn(b), size: 64, radius: 18, iconSize: 32),
          const SizedBox(height: 16),
          Text(l.rentEmptyTitle, textAlign: TextAlign.center, style: AppTheme.sectionStyle.copyWith(fontSize: 19, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Text(l.rentEmptyBody, textAlign: TextAlign.center, style: AppTheme.bodyStyle.copyWith(fontSize: 14, height: 1.7, color: rentSecondaryText(b))),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(onPressed: () => showRentRoleSheet(context), icon: const Icon(Icons.add_rounded, size: 19), label: Text(l.rentAdd)),
          if (sharingAvailable) ...[
            const SizedBox(height: 6),
            TextButton(onPressed: () => context.push('/rent/invite'), child: Text(l.rentHaveLandlordCode)),
          ],
        ]),
      ),
      const SizedBox(height: 22),
      _explainer(b, Icons.key_rounded, AppTheme.positiveOn(b), l.rentLandlordQuestion, l.rentLandlordPitch),
      const SizedBox(height: 14),
      _explainer(b, Icons.house_rounded, AppTheme.negativeOn(b), l.rentTenantQuestion, l.rentTenantPitch),
    ],
  );

  Widget _explainer(Brightness b, IconData icon, Color color, String title, String body) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 21, color: color)),
      const SizedBox(width: 13),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(body, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, height: 1.6, color: rentSecondaryText(b))),
        ]),
      ),
    ]),
  );

  Widget _dashboard(BuildContext context, Brightness b, List<RentContract> contracts) {
    final now = DateTime.now();
    final landlord = contracts.where((item) => item.isLandlord && !item.ended).toList();
    final heroContracts = landlord.isNotEmpty ? landlord : contracts.where((item) => !item.ended).toList();
    final summary = RentMonthSummary.compute(heroContracts, now);
    final tenants = landlord.map((item) => item.counterpartyName.trim()).where((name) => name.isNotEmpty).toSet().length;

    final visible = contracts.where((contract) {
      final status = contract.statusAt(now);
      final matchesFilter = switch (filter) {
        _RentFilter.all => true,
        _RentFilter.paid => status == RentPaymentStatus.paid,
        _RentFilter.due => status == RentPaymentStatus.dueSoon || status == RentPaymentStatus.awaitingConfirmation,
        _RentFilter.late => status == RentPaymentStatus.late,
        _RentFilter.upcoming => status == RentPaymentStatus.upcoming,
      };
      final q = query.trim();
      final matchesQuery = q.isEmpty || contract.propertyName.contains(q) || contract.counterpartyName.contains(q);
      return matchesFilter && matchesQuery;
    }).toList()
      ..sort((a, c) => _urgency(a, now).compareTo(_urgency(c, now)));

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 110),
      children: [
        RentHero(children: [
          RentHeroLabel(landlord.isNotEmpty ? l.rentThisMonthLandlord : l.rentThisMonthTenant),
          const SizedBox(height: 6),
          RentHeroAmount(rentAmount(summary.total), size: 40),
          const RentHeroDivider(),
          Row(children: [
            _heroCount(b, landlord.isNotEmpty ? landlord.length : heroContracts.length, landlord.isNotEmpty ? l.rentCountProperties : l.rentCountContracts),
            if (landlord.isNotEmpty) ...[const SizedBox(width: 16), _heroCount(b, tenants, l.rentCountTenants)],
          ]),
        ]),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(child: _statTile(b, l.rentPaidTile, summary.paid, AppTheme.positiveOn(b))),
          const SizedBox(width: 9),
          Expanded(child: _statTile(b, l.rentDueTile, summary.due, rentBrass(b), dot: AppTheme.brassOn(b))),
          const SizedBox(width: 9),
          Expanded(child: _statTile(b, l.rentLateTile, summary.late, AppTheme.negativeOn(b), border: summary.late > 0 ? AppTheme.dangerBorderOn(b) : null)),
        ]),
        const SizedBox(height: 13),
        TextField(
          onChanged: (value) => setState(() => query = value),
          decoration: InputDecoration(
            hintText: l.rentSearchHint,
            prefixIcon: const Icon(Icons.search_rounded, size: 19),
            isDense: true,
            filled: true,
            fillColor: rentSoftFill(b),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 13),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: RentChoicePills<_RentFilter>(
            values: _RentFilter.values,
            selected: filter,
            label: (value) => switch (value) {
              _RentFilter.all => l.rentFilterAll,
              _RentFilter.paid => l.rentFilterPaid,
              _RentFilter.due => l.rentFilterDue,
              _RentFilter.late => l.rentFilterLate,
              _RentFilter.upcoming => l.rentFilterUpcoming,
            },
            onSelected: (value) => setState(() => filter = value),
          ),
        ),
        const SizedBox(height: 13),
        if (visible.isEmpty)
          Padding(padding: const EdgeInsets.all(28), child: Center(child: Text(l.rentNoMatches, style: AppTheme.labelStyle.copyWith(color: rentMutedText(b))))),
        for (final contract in visible) ...[_contractRow(context, b, contract, now), const SizedBox(height: 9)],
      ],
    );
  }

  /// ترتيب الإلحاح: متأخر ← بانتظار تأكيد ← مستحق قريباً ← قادم ← مدفوع ← منتهٍ.
  int _urgency(RentContract contract, DateTime now) {
    if (contract.ended) return 9;
    return switch (contract.statusAt(now)) {
      RentPaymentStatus.late => 0,
      RentPaymentStatus.awaitingConfirmation => 1,
      RentPaymentStatus.dueSoon => 2,
      RentPaymentStatus.upcoming => 3,
      RentPaymentStatus.paid => 4,
    };
  }

  Widget _heroCount(Brightness b, int count, String label) => Text.rich(
    TextSpan(children: [
      TextSpan(text: '$count', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.heroOnSurfaceOn(b))),
      TextSpan(text: ' $label'),
    ]),
    style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(b)),
  );

  Widget _statTile(Brightness b, String label, double value, Color color, {Color? dot, Color? border}) => RentCard(
    padding: const EdgeInsets.all(13),
    borderColor: border,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: dot ?? color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Flexible(child: Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b)))),
      ]),
      const SizedBox(height: 6),
      FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(rentAmount(value), style: rentFigure(18, color: color))),
    ]),
  );

  Widget _contractRow(BuildContext context, Brightness b, RentContract contract, DateTime now) {
    final status = contract.ended ? RentPaymentStatus.upcoming : contract.statusAt(now);
    final focus = _focusPayment(contract, now);
    final tileColor = switch (status) {
      RentPaymentStatus.late => AppTheme.negativeOn(b),
      RentPaymentStatus.paid => AppTheme.positiveOn(b),
      RentPaymentStatus.dueSoon || RentPaymentStatus.awaitingConfirmation => rentBrass(b),
      RentPaymentStatus.upcoming => AppTheme.neutralOn(b),
    };
    final tileBg = switch (status) {
      RentPaymentStatus.upcoming => AppTheme.neutralBgOn(b),
      _ => rentStatusBg(status, b),
    };
    final subtitle = [
      if (contract.counterpartyName.isNotEmpty) contract.counterpartyName,
      l.rentDueDayShort('${contract.dueDay}'),
      if (!contract.isLandlord) l.rentRoleTenant,
    ].join(' · ');
    return RentCard(
      padding: const EdgeInsets.all(13),
      borderColor: status == RentPaymentStatus.late ? AppTheme.dangerBorderOn(b) : null,
      onTap: () => context.push('/rent/${contract.id}'),
      child: Row(children: [
        RentIconTile(icon: propertyIcon(contract.propertyType), color: tileColor, background: tileBg),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(contract.propertyName, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600))),
              if (contract.isShared) ...[const SizedBox(width: 6), Icon(Icons.link_rounded, size: 15, color: AppTheme.positiveOn(b))],
            ]),
            const SizedBox(height: 3),
            Text(subtitle, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(rentAmount(focus?.amount ?? contract.monthlyRent), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
          const SizedBox(height: 3),
          Text(contract.ended ? l.rentEnded : (focus == null ? l.rentStatusPaidShort : rentStatusShort(focus, now)), style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: contract.ended ? rentMutedText(b) : rentStatusColor(status, b))),
        ]),
      ]),
    );
  }

  /// الدفعة اللي تمثّل العقد بالقائمة: أول متأخرة، أو أول غير مسجّلة،
  /// أو آخر مدفوعة لو كله مسجّل.
  RentPayment? _focusPayment(RentContract contract, DateTime now) {
    final sorted = contract.sortedPayments;
    return sorted.where((item) => item.statusAt(now) == RentPaymentStatus.late).firstOrNull ??
        sorted.where((item) => item.awaitingConfirmation).firstOrNull ??
        sorted.where((item) => !item.isSettledLocally).firstOrNull ??
        sorted.lastOrNull;
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Material(
      color: AppTheme.cardBgOn(b),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AppTheme.cardBorderOn(b))),
      child: InkWell(borderRadius: BorderRadius.circular(12), onTap: onTap, child: SizedBox(width: 38, height: 38, child: Icon(icon, size: 20, color: rentSecondaryText(b)))),
    );
  }
}

/// صندوق متقطّع بحدّ رمادي للحالة الفارغة (T1).
class DashedBox extends StatelessWidget {
  const DashedBox({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return DashedRoundedBorder(
      color: rentPillBorder(b),
      radius: 20,
      strokeWidth: 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        decoration: BoxDecoration(color: AppTheme.cardBgOn(b), borderRadius: BorderRadius.circular(20)),
        child: child,
      ),
    );
  }
}

/// «من أنت في هذا العقد؟» (T3) — التفرّع الوحيد بالتدفّق: مؤجّر = دخل،
/// مستأجر = مصروف. كل خيار يقول أثره المحاسبي بسطر واحد.
Future<void> showRentRoleSheet(BuildContext context) async {
  var role = RentRole.landlord;
  final chosen = await showRentSheet<RentRole>(
    context,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setState) {
        final b = Theme.of(context).brightness;
        final l = AppLocalizations.of(context);
        Widget option(RentRole value, IconData icon, Color color, Color bg, String title, String body) {
          final selected = role == value;
          return Material(
            color: AppTheme.cardBgOn(b),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: selected ? AppTheme.textPrimaryOn(b) : AppTheme.cardBorderOn(b), width: selected ? 1.5 : 1)),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => setState(() => role = value),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  RentIconTile(icon: icon, color: color, background: bg, size: 48, radius: 14, iconSize: 24),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: AppTheme.sectionStyle.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text(body, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, color: rentSecondaryText(b))),
                    ]),
                  ),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? AppTheme.textPrimaryOn(b) : null, border: selected ? null : Border.all(color: rentPillBorder(b), width: 1.5)),
                    child: selected ? Icon(Icons.check_rounded, size: 15, color: AppTheme.cardBgOn(b)) : null,
                  ),
                ]),
              ),
            ),
          );
        }

        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          RentSheetHeader(title: l.rentNew, subtitle: l.rentWhoAreYou),
          const SizedBox(height: 16),
          option(RentRole.landlord, Icons.key_rounded, AppTheme.positiveOn(b), AppTheme.positiveBgOn(b), l.rentIAmLandlord, l.rentIAmLandlordHint),
          const SizedBox(height: 12),
          option(RentRole.tenant, Icons.house_rounded, AppTheme.negativeOn(b), AppTheme.negativeBgOn(b), l.rentIAmTenant, l.rentIAmTenantHint),
          const SizedBox(height: 18),
          RentPrimaryButton(label: l.rentContinue, onPressed: () => Navigator.of(sheetContext).pop(role)),
        ]);
      },
    ),
  );
  if (chosen != null && context.mounted) context.push('/rent/new?role=${chosen.name}');
}
