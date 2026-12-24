import 'package:material_ui/material_ui.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/entitlement/feature_gate.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../core/export/export_service.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/people_filters.dart';
import '../domain/person.dart';
import 'people_controller.dart';

class PeopleScreen extends ConsumerStatefulWidget {
  const PeopleScreen({super.key});
  @override
  ConsumerState<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends ConsumerState<PeopleScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  PeopleFilter _filter = PeopleFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final state = ref.watch(peopleControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.people, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
        actions: [
          IconButton(onPressed: () => _openRepaymentPlan(context), icon: const Icon(Icons.route_outlined), tooltip: l10n.repaymentPlanTooltip),
          Builder(builder: (context) => PopupMenuButton<String>(
            icon: const Icon(Icons.ios_share_outlined),
            tooltip: l10n.exportTooltip,
            onSelected: (value) => _export(context, value),
            itemBuilder: (context) => [
              PopupMenuItem(value: 'pdf', child: Text(l10n.exportPdf)),
              PopupMenuItem(value: 'csv', child: Text(l10n.exportCsv)),
            ],
          )),
        ],
      ),
      floatingActionButton: state.valueOrNull == null || state.valueOrNull!.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push('/people/new'),
              backgroundColor: AppTheme.brassOn(brightness),
              foregroundColor: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(l10n.personShort),
            ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(userFacingError(error))),
        data: (people) {
          if (people.isEmpty) return _emptyState(context, brightness);
          final visible = filterPeople(people, query: _query, filter: _filter);
          final summary = DebtSummary(people: people);
          final followUp = visible.where(_needsFollowUp).toList()..sort(_byUrgency);
          final rest = visible.where((p) => !_needsFollowUp(p)).toList();
          return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
            _summaryCard(brightness, l10n, summary),
            const SizedBox(height: 14),
            TextField(controller: _searchController, onChanged: (value) => setState(() => _query = value), decoration: InputDecoration(hintText: l10n.searchPeople, prefixIcon: const Icon(Icons.search_rounded), suffixIcon: const Icon(Icons.swap_vert_rounded))),
            const SizedBox(height: 12),
            _filterTabBar(l10n, people),
            const SizedBox(height: 16),
            if (visible.isEmpty)
              Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l10n.noPeopleFound)))
            else ...[
              if (followUp.isNotEmpty) ...[
                Text(l10n.needsFollowUp, style: AppTheme.sectionStyle.copyWith(fontSize: 15)),
                const SizedBox(height: 6),
                Card(child: Column(children: [for (final (index, person) in followUp.indexed) _personTile(person, divider: index < followUp.length - 1)])),
                const SizedBox(height: 16),
              ],
              if (rest.isNotEmpty) ...[
                Text(l10n.theRest, style: AppTheme.sectionStyle.copyWith(fontSize: 15)),
                const SizedBox(height: 6),
                Card(child: Column(children: [for (final (index, person) in rest.indexed) _personTile(person, divider: index < rest.length - 1)])),
              ],
            ],
          ]);
        },
      ),
    );
  }

  /// بحاجة لمتابعة: عنده معاملة متأخرة (تاريخ استحقاق فات) أو مستحقة
  /// قريباً (خلال 7 أيام)، بغضّ النظر عن اتجاه الدَّين.
  bool _needsFollowUp(Person person) {
    final due = _soonestDueDate(person);
    if (due == null) return false;
    return due.difference(DateTime.now()).inDays <= 7;
  }

  DateTime? _soonestDueDate(Person person) {
    final dueDates = person.transactions.map((t) => t.dueDate).whereType<DateTime>().toList();
    if (dueDates.isEmpty) return null;
    dueDates.sort();
    return dueDates.first;
  }

  int _byUrgency(Person a, Person b) {
    final dueA = _soonestDueDate(a)!;
    final dueB = _soonestDueDate(b)!;
    return dueA.compareTo(dueB);
  }

  /// بطاقة داكنة تلخّص لك عند الناس/عليك للناس/الصافي — نفس اتفاقية
  /// سطح الحبر (hero) بباقي الشاشات.
  Widget _summaryCard(Brightness brightness, AppLocalizations l10n, DebtSummary summary) {
    final net = summary.netBalance;
    // سطح البطاقة بينعكس مع السطوع، فألوان الأرقام لازم تكون من الوضع المعاكس.
    final onHero = brightness == Brightness.dark ? Brightness.light : Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.owedToMeTotal, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
              const SizedBox(height: 6),
              Text(formatMoney(summary.owedToMe), style: AppTheme.figureStyle.copyWith(color: AppTheme.positiveOn(onHero), fontSize: 22)),
            ]),
          ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.owedByMeTotal, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
              const SizedBox(height: 6),
              Text(formatMoney(summary.owedByMe), style: AppTheme.figureStyle.copyWith(color: AppTheme.negativeOn(onHero), fontSize: 22)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Container(height: 1, color: AppTheme.heroMutedOn(brightness).withValues(alpha: .25)),
        const SizedBox(height: 12),
        Text(
          net >= 0 ? l10n.netInYourFavor(formatMoney(net, signed: true)) : l10n.netAgainstYou(formatMoney(net.abs(), signed: true)),
          style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness), fontSize: 13),
        ),
      ]),
    );
  }

  Widget _filterTabBar(AppLocalizations l10n, List<Person> people) {
    final brightness = Theme.of(context).brightness;
    final options = [(PeopleFilter.all, l10n.all, people.length), (PeopleFilter.owedToMe, l10n.owedToThemFilter, people.where((p) => p.balance > 0).length), (PeopleFilter.owedByMe, l10n.owedByThemFilter, people.where((p) => p.balance < 0).length)];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: brightness == Brightness.dark ? AppTheme.darkCardHairline : AppTheme.dividerLight, borderRadius: BorderRadius.circular(13)),
      child: Row(children: [
        for (final (filter, label, count) in options)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _filter = filter),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _filter == filter ? AppTheme.cardBgOn(brightness) : Colors.transparent, borderRadius: BorderRadius.circular(10), boxShadow: _filter == filter ? AppTheme.cardShadowOn(brightness) : null),
                child: Text('$label $count', style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: _filter == filter ? FontWeight.w600 : FontWeight.w500, color: _filter == filter ? AppTheme.textPrimaryOn(brightness) : AppTheme.textMutedOn(brightness))),
              ),
            ),
          ),
      ]),
    );
  }

  /// حالة فراغ غنية بدل "ما لقينا أشخاص" — دعوة واضحة، اختيار من جهات
  /// الاتصال، وثلاث طرق سريعة للبدء (15b).
  Widget _emptyState(BuildContext context, Brightness brightness) {
    final l10n = AppLocalizations.of(context);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 40, 20, 40), children: [
      SizedBox(
        height: 64,
        child: Stack(children: [
          Positioned(left: 0, child: CircleAvatar(radius: 32, backgroundColor: AppTheme.positiveBgOn(brightness), child: Icon(Icons.person_rounded, color: AppTheme.positiveOn(brightness), size: 30))),
          Positioned(left: 44, child: CircleAvatar(radius: 32, backgroundColor: AppTheme.proBgOn(brightness), child: Icon(Icons.person_rounded, color: AppTheme.brassOn(brightness), size: 30))),
        ]),
      ),
      const SizedBox(height: 18),
      Text(l10n.recordFirstDebt, textAlign: TextAlign.center, style: AppTheme.sectionStyle.copyWith(fontSize: 19, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Text(l10n.recordFirstDebtHint, textAlign: TextAlign.center, style: AppTheme.bodyStyle.copyWith(fontSize: 14, height: 1.7, color: AppTheme.textMutedOn(brightness))),
      const SizedBox(height: 20),
      FilledButton.icon(onPressed: () => context.push('/people/new'), icon: const Icon(Icons.person_add_alt_1_rounded, size: 19), label: Text(l10n.addPersonAction)),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: () => _pickFromContacts(context), icon: const Icon(Icons.contacts_outlined, size: 19), label: Text(l10n.chooseFromContacts)),
      const SizedBox(height: 22),
      Text(l10n.orStartWith, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness), fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Card(child: Column(children: [
        _quickStartRow(brightness, icon: Icons.arrow_upward_rounded, color: AppTheme.positiveOn(brightness), bg: AppTheme.positiveBgOn(brightness), label: l10n.iGaveSomeoneMoney, divider: true, onTap: () => context.push('/people/new')),
        _quickStartRow(brightness, icon: Icons.arrow_downward_rounded, color: AppTheme.negativeOn(brightness), bg: AppTheme.negativeBgOn(brightness), label: l10n.iTookMoneyFromSomeone, divider: true, onTap: () => context.push('/people/new')),
        _quickStartRow(brightness, icon: Icons.diversity_3_rounded, color: AppTheme.neutralOn(brightness), bg: AppTheme.neutralBgOn(brightness), label: l10n.sharedExpenseWithGroup, divider: false, onTap: () => context.push('/spaces/new')),
      ])),
    ]);
  }

  Widget _quickStartRow(Brightness brightness, {required IconData icon, required Color color, required Color bg, required String label, required bool divider, required VoidCallback onTap}) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: AppTheme.cardBorderOn(brightness))) : null),
      child: Row(children: [
        Container(width: 34, height: 34, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 18, color: color)),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w500))),
        Icon(Icons.chevron_left_rounded, color: brightness == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
      ]),
    ),
  );

  Future<void> _pickFromContacts(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      final contact = await FlutterNativeContactPicker().selectContact();
      final name = contact?.fullName?.trim();
      if (name == null || name.isEmpty) return;
      await ref.read(peopleControllerProvider.notifier).addPerson(name);
      if (context.mounted) context.push('/people');
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.contactPickFailed)));
    }
  }

  Future<void> _export(BuildContext context, String format) async {
    final feature = format == 'pdf' ? PremiumFeature.pdfExport : PremiumFeature.csvExport;
    if (!await requireFeature(context, ref, feature)) return;
    if (!context.mounted) return;
    final people = ref.read(peopleControllerProvider).valueOrNull;
    if (people == null) return;
    try {
      final service = ref.read(exportServiceProvider);
      if (format == 'pdf') {
        await service.shareDebtStatementPdf(people);
      } else {
        await service.shareDebtStatementCsv(people);
      }
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }

  Future<void> _openRepaymentPlan(BuildContext context) async {
    if (!await requireFeature(context, ref, PremiumFeature.debtPlanner)) return;
    if (context.mounted) context.push('/repayment-plan');
  }

  Widget _personTile(Person person, {required bool divider}) {
    final brightness = Theme.of(context).brightness;
    final statusColor = person.isSettled ? AppTheme.textMutedOn(brightness) : person.balance >= 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness);
    final due = _soonestDueDate(person);
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: AppTheme.cardBorderOn(brightness))) : null),
      child: ListTile(
        onTap: () => context.push('/people/${person.id}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(backgroundColor: person.color, child: Text(person.initials, style: TextStyle(color: AppTheme.textPrimaryOn(brightness), fontWeight: FontWeight.bold))),
        title: Text(person.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
        subtitle: Text(_subtitleFor(l10n, person, due), style: AppTheme.labelStyle.copyWith(color: due != null && due.isBefore(DateTime.now()) ? AppTheme.negativeOn(brightness) : statusColor)),
        trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Text(person.isSettled ? '' : person.balance > 0 ? l10n.owedToMeShort : l10n.owedByMeShort, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness))),
          Text(formatMoney(person.remainingBalance), style: TextStyle(fontWeight: FontWeight.w700, color: statusColor)),
        ]),
      ),
    );
  }

  String _subtitleFor(AppLocalizations l10n, Person person, DateTime? due) {
    if (person.isSettled) return l10n.settled;
    if (due == null) return person.balance > 0 ? l10n.debtToMe : l10n.debtFromMe;
    final days = due.difference(DateTime.now()).inDays;
    if (days < 0) return l10n.overdueByDays(-days);
    if (days == 0) return l10n.dueTodayLabel;
    return l10n.dueInDaysLabel(days);
  }
}
