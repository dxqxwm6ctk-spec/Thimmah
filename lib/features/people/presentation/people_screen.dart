import 'package:flutter/material.dart';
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
    final state = ref.watch(peopleControllerProvider);
    return AppPage(
      title: l10n.people,
      subtitle: l10n.peopleSubtitle,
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
        IconButton(onPressed: () => context.push('/people/new'), icon: const Icon(Icons.person_add_alt_1_outlined)),
      ],
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(userFacingError(error))),
        data: (people) {
          final visible = filterPeople(people, query: _query, filter: _filter);
          return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
            TextField(controller: _searchController, onChanged: (value) => setState(() => _query = value), decoration: InputDecoration(hintText: l10n.searchPeople, prefixIcon: const Icon(Icons.search_rounded), suffixIcon: const Icon(Icons.tune_rounded))),
            const SizedBox(height: 14),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [(PeopleFilter.all, l10n.all), (PeopleFilter.owedToMe, l10n.owedToThemFilter), (PeopleFilter.owedByMe, l10n.owedByThemFilter)].map((item) => Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: ChoiceChip(label: Text(item.$2), selected: _filter == item.$1, onSelected: (_) => setState(() => _filter = item.$1)))).toList())),
            const SizedBox(height: 18),
            if (visible.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l10n.noPeopleFound))),
            ...visible.map(_personTile),
          ]);
        },
      ),
    );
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

  Widget _personTile(Person person) {
    final brightness = Theme.of(context).brightness;
    final statusColor = person.isSettled ? AppTheme.textMutedOn(brightness) : person.balance >= 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness);
    return Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(
      onTap: () => context.push('/people/${person.id}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(backgroundColor: person.color, child: Text(person.initials, style: TextStyle(color: AppTheme.textPrimaryOn(brightness), fontWeight: FontWeight.bold))),
      title: Text(person.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
      subtitle: Text(person.isSettled ? AppLocalizations.of(context).settled : person.balance > 0 ? AppLocalizations.of(context).debtToMe : AppLocalizations.of(context).debtFromMe, style: AppTheme.labelStyle.copyWith(color: statusColor)),
      trailing: Text(formatMoney(person.remainingBalance), style: TextStyle(fontWeight: FontWeight.w700, color: statusColor)),
    ));
  }
}
