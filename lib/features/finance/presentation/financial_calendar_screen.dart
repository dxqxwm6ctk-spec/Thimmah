import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../people/domain/person.dart';
import '../../people/presentation/people_controller.dart';
import '../domain/finance_models.dart';
import '../domain/financial_calendar.dart';
import 'finance_controller.dart';

class FinancialCalendarScreen extends ConsumerWidget {
  const FinancialCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finance = ref.watch(financeControllerProvider).valueOrNull;
    final people = ref.watch(peopleControllerProvider).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).financialCalendar)),
      body: finance == null
          ? const Center(child: CircularProgressIndicator())
          : _CalendarBody(finance: finance, people: people),
    );
  }
}

class _CalendarBody extends StatelessWidget {
  const _CalendarBody({required this.finance, required this.people});
  final FinanceSnapshot finance;
  final List<Person> people;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final events = buildFinancialCalendar(finance: finance, people: people);
    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Center(child: Text(l10n.noUpcomingCommitments)),
      );
    }
    final grouped = groupFinancialEventsByDay(events);
    final days = grouped.keys.toList()..sort();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final dayEvents = grouped[day]!;
        final isOverdue = dayEvents.first.isOverdue;
        final isToday = dayEvents.first.isToday;
        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                if (isToday) Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: Container(width: 7, height: 7, decoration: BoxDecoration(color: AppTheme.brassOn(brightness), shape: BoxShape.circle))),
                Text(formatDate(day), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: isOverdue ? AppTheme.negativeOn(brightness) : (isToday ? AppTheme.brassOn(brightness) : null))),
                if (isOverdue) Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: _Badge(label: l10n.overdueBadge, color: AppTheme.negativeOn(brightness))),
                if (isToday) Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: _Badge(label: l10n.todayBadge, color: AppTheme.brassOn(brightness))),
              ]),
              const SizedBox(height: 6),
              ...dayEvents.map((event) => Card(
                child: ListTile(
                  leading: Icon(_iconFor(event.kind), color: _colorFor(event.kind, brightness)),
                  title: Text(event.title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: event.subtitle.isEmpty ? Text(_labelFor(l10n, event.kind), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))) : Text('${_labelFor(l10n, event.kind)} • ${event.subtitle}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                  trailing: Text(formatMoney(event.amount), style: TextStyle(fontWeight: FontWeight.bold, color: _colorFor(event.kind, brightness))),
                  onTap: () => _navigate(context, event),
                ),
              )),
            ],
          ),
        );
      },
    );
  }

  void _navigate(BuildContext context, FinancialEvent event) {
    switch (event.kind) {
      case FinancialEventKind.bill:
      case FinancialEventKind.subscription:
        context.push('/plans');
      case FinancialEventKind.debtDue:
        if (event.personId != null) context.push('/people/${event.personId}');
    }
  }

  IconData _iconFor(FinancialEventKind kind) => switch (kind) {
    FinancialEventKind.bill => Icons.receipt_long_outlined,
    FinancialEventKind.subscription => Icons.autorenew_rounded,
    FinancialEventKind.debtDue => Icons.people_alt_outlined,
  };

  // اتفاقية دلالية موحّدة: استحقاق فاتورة = كهرماني/نحاسي (تذكير قادم لا
  // خطأ)، اشتراك = محايد (أزرق دافئ)، استحقاق دَين = أخضر. التأخير (بادج
  // "متأخر" بأعلى اليوم) يستعمل الأحمر بشكل منفصل بغض النظر عن النوع.
  Color _colorFor(FinancialEventKind kind, Brightness brightness) => switch (kind) {
    FinancialEventKind.bill => AppTheme.brassOn(brightness),
    FinancialEventKind.subscription => AppTheme.neutralOn(brightness),
    FinancialEventKind.debtDue => AppTheme.positiveOn(brightness),
  };

  String _labelFor(AppLocalizations l10n, FinancialEventKind kind) => switch (kind) {
    FinancialEventKind.bill => l10n.billLabel,
    FinancialEventKind.subscription => l10n.subscriptionLabel,
    FinancialEventKind.debtDue => l10n.debtDueLabel,
  };
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(8)),
    child: Text(label, style: AppTheme.labelStyle.copyWith(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
  );
}
