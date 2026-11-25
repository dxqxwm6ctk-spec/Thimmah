import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../people/presentation/people_controller.dart';
import '../../installments/presentation/installment_controller.dart';
import '../../savings_circles/presentation/savings_circle_controller.dart';
import '../domain/financial_calendar.dart';
import 'finance_controller.dart';
import 'finance_visuals.dart';

/// التقويم المالي الشهري — كل يوم بيعرض أيقونة لكل شي صار أو مستحق فيه
/// (شراء، دخل، فاتورة، اشتراك، دَين، جمعية)، والضغط على اليوم بيعرض التفاصيل.
class FinancialCalendarScreen extends ConsumerStatefulWidget {
  const FinancialCalendarScreen({super.key});

  @override
  ConsumerState<FinancialCalendarScreen> createState() => _FinancialCalendarScreenState();
}

class _FinancialCalendarScreenState extends ConsumerState<FinancialCalendarScreen> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _selected = DateTime(now.year, now.month, now.day);
  }

  void _shiftMonth(int delta) => setState(() {
    _month = DateTime(_month.year, _month.month + delta);
    final now = DateTime.now();
    _selected = (_month.year == now.year && _month.month == now.month) ? DateTime(now.year, now.month, now.day) : _month;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final finance = ref.watch(financeControllerProvider).valueOrNull;
    final people = ref.watch(peopleControllerProvider).valueOrNull ?? const [];
    final circleEvents = [...ref.watch(savingsCircleCalendarEventsProvider), ...ref.watch(installmentCalendarEventsProvider)];
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(backgroundColor: AppTheme.screenBgOn(brightness), title: Text(l10n.financialCalendar)),
      body: finance == null
          ? const Center(child: CircularProgressIndicator())
          : Builder(builder: (context) {
              final grouped = groupFinancialEventsByDay(buildCalendarEvents(finance: finance, people: people, extra: circleEvents));
              final monthEvents = [
                for (final entry in grouped.entries)
                  if (entry.key.year == _month.year && entry.key.month == _month.month) ...entry.value,
              ];
              final dayEvents = grouped[_selected] ?? const <FinancialEvent>[];
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                children: [
                  _MonthHeader(month: _month, onPrevious: () => _shiftMonth(-1), onNext: () => _shiftMonth(1)),
                  const SizedBox(height: 10),
                  _MonthSummary(events: monthEvents),
                  const SizedBox(height: 14),
                  _MonthGrid(month: _month, selected: _selected, grouped: grouped, onSelect: (day) => setState(() => _selected = day)),
                  const SizedBox(height: 12),
                  const _Legend(),
                  const SizedBox(height: 18),
                  Text(DateFormat.MMMMEEEEd(Localizations.localeOf(context).languageCode).format(_selected), style: AppTheme.sectionStyle),
                  const SizedBox(height: 10),
                  if (dayEvents.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      alignment: Alignment.center,
                      decoration: _cardDecoration(brightness),
                      child: Column(children: [
                        Icon(Icons.event_available_outlined, color: AppTheme.textMutedOn(brightness)),
                        const SizedBox(height: 6),
                        Text(l10n.calendarDayEmpty, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                      ]),
                    )
                  else
                    Material(
                      color: AppTheme.cardBgOn(brightness),
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard), side: BorderSide(color: AppTheme.cardBorderOn(brightness))),
                      child: Column(children: [
                        for (final (index, event) in dayEvents.indexed) ...[
                          if (index > 0) Divider(height: 1, indent: 64, color: AppTheme.cardBorderOn(brightness)),
                          _EventTile(event: event),
                        ],
                      ]),
                    ),
                ],
              );
            }),
    );
  }
}

BoxDecoration _cardDecoration(Brightness brightness) => BoxDecoration(
  color: AppTheme.cardBgOn(brightness),
  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
  border: Border.all(color: AppTheme.cardBorderOn(brightness)),
);

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.month, required this.onPrevious, required this.onNext});
  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Row(children: [
      IconButton(onPressed: onPrevious, icon: Icon(rtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded)),
      Expanded(child: Text(DateFormat.yMMMM(locale).format(month), textAlign: TextAlign.center, style: AppTheme.sectionStyle.copyWith(fontSize: 19))),
      IconButton(onPressed: onNext, icon: Icon(rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded)),
    ]);
  }
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary({required this.events});
  final List<FinancialEvent> events;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    double sum(bool Function(FinancialEvent) test) => events.where(test).fold(0, (total, event) => total + event.amount);
    final spent = sum((event) => event.kind == FinancialEventKind.expense);
    final earned = sum((event) => event.kind == FinancialEventKind.income);
    final upcoming = events.where((event) => !event.done).length;
    Widget cell(String label, String value, Color color) => Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.heroMutedOn(brightness))),
        const SizedBox(height: 4),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: color, fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Row(children: [
        cell(l10n.calendarMonthSpent, formatMoney(spent), AppTheme.heroOnSurfaceOn(brightness)),
        cell(l10n.calendarMonthEarned, formatMoney(earned), AppTheme.positiveOn(brightness)),
        cell(l10n.calendarMonthUpcoming, '$upcoming', AppTheme.brassOn(brightness)),
      ]),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.month, required this.selected, required this.grouped, required this.onSelect});
  final DateTime month;
  final DateTime selected;
  final Map<DateTime, List<FinancialEvent>> grouped;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final locale = Localizations.localeOf(context).languageCode;
    // أول يوم بالأسبوع حسب لغة الواجهة (السبت/الأحد/الإثنين) — من Material.
    final firstWeekday = MaterialLocalizations.of(context).firstDayOfWeekIndex; // 0 = الأحد
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = (first.weekday % 7 - firstWeekday + 7) % 7;
    final cells = leading + daysInMonth;
    final rows = (cells / 7).ceil();
    final today = DateTime.now();
    final weekdayNames = [for (var i = 0; i < 7; i++) DateFormat.E(locale).format(DateTime(2023, 1, 1 + (firstWeekday + i) % 7))];

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 6),
      decoration: _cardDecoration(brightness),
      child: Column(children: [
        Row(children: [
          for (final name in weekdayNames)
            Expanded(child: Text(name, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness)))),
        ]),
        const SizedBox(height: 6),
        for (var row = 0; row < rows; row++)
          Row(children: [
            for (var column = 0; column < 7; column++)
              Expanded(
                child: Builder(builder: (context) {
                  final dayNumber = row * 7 + column - leading + 1;
                  if (dayNumber < 1 || dayNumber > daysInMonth) return const SizedBox(height: 62);
                  final day = DateTime(month.year, month.month, dayNumber);
                  return _DayCell(
                    day: day,
                    events: grouped[day] ?? const [],
                    isToday: day.year == today.year && day.month == today.month && day.day == today.day,
                    isSelected: day == selected,
                    onTap: () => onSelect(day),
                  );
                }),
              ),
          ]),
      ]),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.events, required this.isToday, required this.isSelected, required this.onTap});
  final DateTime day;
  final List<FinancialEvent> events;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final hasOverdue = events.any((event) => event.isOverdue);
    // الخلية عرضها ~45px: 3 أيقونات بالضبط، أو 2 + «+n» لو أكثر.
    final shown = events.take(events.length > 3 ? 2 : 3).toList();
    final more = events.length - shown.length;
    final brass = AppTheme.brassOn(brightness);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: isSelected ? brass.withValues(alpha: .14) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isSelected ? brass : (isToday ? brass.withValues(alpha: .5) : Colors.transparent), width: isSelected ? 1.4 : 1),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(
                  '${day.day}',
                  style: AppTheme.labelStyle.copyWith(
                    fontSize: 13,
                    fontWeight: isToday || isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isToday ? brass : AppTheme.textPrimaryOn(brightness),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (hasOverdue) Padding(padding: const EdgeInsetsDirectional.only(start: 3), child: Container(width: 5, height: 5, decoration: BoxDecoration(color: AppTheme.negativeOn(brightness), shape: BoxShape.circle))),
              ]),
              const SizedBox(height: 5),
              SizedBox(
                height: 16,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (final event in shown) _MiniBadge(visual: financeVisualFor(event, brightness)),
                    if (more > 0) Padding(padding: const EdgeInsetsDirectional.only(start: 1), child: Text('+$more', style: AppTheme.labelStyle.copyWith(fontSize: 9, fontWeight: FontWeight.w700, color: AppTheme.textMutedOn(brightness)))),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.visual});
  final FinanceVisual visual;

  @override
  Widget build(BuildContext context) => Container(
    width: 15,
    height: 15,
    margin: const EdgeInsets.symmetric(horizontal: 0.5),
    decoration: BoxDecoration(color: visual.background, shape: BoxShape.circle),
    child: Icon(visual.icon, size: 9.5, color: visual.color),
  );
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final items = [
      (FinancialEventKind.expense, l10n.calendarExpenseLabel),
      (FinancialEventKind.income, l10n.calendarIncomeLabel),
      (FinancialEventKind.bill, l10n.billLabel),
      (FinancialEventKind.subscription, l10n.subscriptionLabel),
      (FinancialEventKind.debtDue, l10n.debtDueLabel),
      (FinancialEventKind.savingsCircle, l10n.savingsCircleLabel),
      (FinancialEventKind.installment, l10n.instLabel),
    ];
    return Wrap(spacing: 12, runSpacing: 8, children: [
      for (final (kind, label) in items)
        Row(mainAxisSize: MainAxisSize.min, children: [
          _MiniBadge(visual: financeVisualFor(FinancialEvent(id: '', kind: kind, title: '', amount: 0, date: DateTime(2000)), brightness)),
          const SizedBox(width: 5),
          Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11.5, color: AppTheme.textMutedOn(brightness))),
        ]),
    ]);
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});
  final FinancialEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final visual = financeVisualFor(event, brightness);
    final label = switch (event.kind) {
      FinancialEventKind.bill => l10n.billLabel,
      FinancialEventKind.subscription => l10n.subscriptionLabel,
      FinancialEventKind.debtDue => l10n.debtDueLabel,
      FinancialEventKind.expense => l10n.calendarExpenseLabel,
      FinancialEventKind.income => l10n.calendarIncomeLabel,
      FinancialEventKind.savingsCircle => l10n.savingsCircleLabel,
      FinancialEventKind.installment => l10n.instLabel,
    };
    final isIncome = event.kind == FinancialEventKind.income;
    final amountColor = isIncome ? AppTheme.positiveOn(brightness) : (event.kind == FinancialEventKind.expense ? AppTheme.textPrimaryOn(brightness) : visual.color);
    final status = event.isOverdue
        ? (l10n.overdueBadge, AppTheme.negativeOn(brightness))
        : (event.kind == FinancialEventKind.bill && event.done ? (l10n.calendarPaidBadge, AppTheme.positiveOn(brightness)) : null);
    return InkWell(
      onTap: () => _navigate(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: visual.background, borderRadius: BorderRadius.circular(12)),
            child: Icon(visual.icon, size: 20, color: visual.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(event.title.isEmpty ? label : event.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(event.subtitle.isEmpty ? label : '$label · ${event.subtitle}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${isIncome ? '+' : ''}${formatMoney(event.amount)}', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: amountColor, fontFeatures: const [FontFeature.tabularFigures()])),
            if (status != null)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: status.$2.withValues(alpha: .12), borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                child: Text(status.$1, style: AppTheme.labelStyle.copyWith(fontSize: 10.5, fontWeight: FontWeight.w700, color: status.$2)),
              ),
          ]),
        ]),
      ),
    );
  }

  void _navigate(BuildContext context) {
    if (event.route != null) {
      context.push(event.route!);
      return;
    }
    switch (event.kind) {
      case FinancialEventKind.bill:
      case FinancialEventKind.subscription:
        context.push('/plans');
      case FinancialEventKind.debtDue:
        if (event.personId != null) context.push('/people/${event.personId}');
      case FinancialEventKind.expense:
      case FinancialEventKind.income:
      case FinancialEventKind.savingsCircle:
      case FinancialEventKind.installment:
        break;
    }
  }
}
