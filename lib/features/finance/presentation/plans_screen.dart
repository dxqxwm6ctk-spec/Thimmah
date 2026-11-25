import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/entitlement/feature_gate.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../l10n/app_localizations.dart';
import '../../receipts/presentation/receipt_capture_screen.dart';
import '../domain/finance_filters.dart';
import '../domain/finance_models.dart';
import 'finance_controller.dart';
import 'add_budget_dialog.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});
  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  int tab = 0;
  String billQuery = '';
  BillStatus billStatus = BillStatus.all;
  String subscriptionQuery = '';
  SubscriptionStatus subscriptionStatus = SubscriptionStatus.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final state = ref.watch(financeControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.plans, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
        actions: [
          if (tab == 0) IconButton(onPressed: () => setState(() => billQuery = billQuery.isEmpty ? ' ' : ''), icon: const Icon(Icons.search_rounded), tooltip: l10n.searchByBillName),
          IconButton(onPressed: () => context.push('/calendar'), icon: const Icon(Icons.calendar_month_outlined), tooltip: l10n.financialCalendar),
        ],
      ),
      floatingActionButton: state.valueOrNull == null || tab != 0
          ? (tab == 0
              ? null
              : FloatingActionButton(
                  onPressed: () => switch (tab) { 1 => _addSubscription(state.valueOrNull!), 2 => _addBudget(), _ => _addGoal() },
                  backgroundColor: AppTheme.brassOn(brightness),
                  foregroundColor: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
                  shape: const StadiumBorder(),
                  child: const Icon(Icons.add_rounded),
                ))
          : (_filteredBills(state.valueOrNull!).isEmpty
              ? null
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  FloatingActionButton(
                    heroTag: 'plans-scan',
                    onPressed: () => _addBill(state.valueOrNull!),
                    backgroundColor: AppTheme.cardBgOn(brightness),
                    foregroundColor: AppTheme.textPrimaryOn(brightness),
                    shape: const CircleBorder(),
                    elevation: 0,
                    child: const Icon(Icons.document_scanner_outlined),
                  ),
                  const SizedBox(width: 10),
                  FloatingActionButton.extended(
                    heroTag: 'plans-add',
                    onPressed: () => _addBill(state.valueOrNull!),
                    backgroundColor: AppTheme.brassOn(brightness),
                    foregroundColor: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
                    shape: const StadiumBorder(),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.billShort),
                  ),
                ])),
      body: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (error, _) => Center(child: Text(userFacingError(error))), data: (snapshot) => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
      _sectionTabBar(l10n),
      const SizedBox(height: 16),
      if (tab == 0) _billsTab(l10n, brightness, snapshot),
      if (tab == 1) ...[
        if (_filteredSubscriptions(snapshot).isNotEmpty) ...[_subscriptionsBurdenCard(snapshot), const SizedBox(height: 14)],
        _searchField(l10n.searchBySubscriptionName, (value) => setState(() => subscriptionQuery = value)),
        const SizedBox(height: 8),
        SegmentedButton<SubscriptionStatus>(segments: [ButtonSegment(value: SubscriptionStatus.all, label: Text(l10n.subscriptionStatusAll)), ButtonSegment(value: SubscriptionStatus.active, label: Text(l10n.subscriptionStatusActive)), ButtonSegment(value: SubscriptionStatus.inactive, label: Text(l10n.subscriptionStatusInactive))], selected: {subscriptionStatus}, onSelectionChanged: (value) => setState(() => subscriptionStatus = value.first)),
        const SizedBox(height: 12),
        ..._filteredSubscriptions(snapshot).map(_subscriptionTile),
        if (_filteredSubscriptions(snapshot).isEmpty) _emptyState(l10n.noMatchingSubscriptions, l10n.tryChangingSearchOrFilter),
      ],
      if (tab == 2) ...[
        if (snapshot.budgets.isEmpty) _emptyState(l10n.noBudgetsYet, l10n.addBudgetHint),
        ...snapshot.budgets.map((budget) => _budgetCard(snapshot, budget)),
      ],
      if (tab == 3) ...snapshot.goals.map((goal) => _goalCard(goal)),
    ])));
  }

  /// شريط أقسام مقطّع بدل صفَّي تبويبات متشابهين — قسم واحد بالأعلى
  /// يجمع الأربعة (فواتير/اشتراكات/ميزانيات/أهداف) بلون موحّد.
  Widget _sectionTabBar(AppLocalizations l10n) {
    final brightness = Theme.of(context).brightness;
    final options = [(0, l10n.billsTab, Icons.receipt_long_rounded), (1, l10n.subscriptionsTab, null), (2, l10n.budgetsTab, null), (3, l10n.goalsTab, null)];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: brightness == Brightness.dark ? AppTheme.darkCardHairline : AppTheme.dividerLight, borderRadius: BorderRadius.circular(13)),
      child: Row(children: [
        for (final (value, label, icon) in options)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => tab = value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: tab == value ? AppTheme.cardBgOn(brightness) : Colors.transparent, borderRadius: BorderRadius.circular(10), boxShadow: tab == value ? AppTheme.cardShadowOn(brightness) : null),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null && tab == value) ...[Icon(icon, size: 15, color: AppTheme.textPrimaryOn(brightness)), const SizedBox(width: 5)],
                  Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: tab == value ? FontWeight.w600 : FontWeight.w500, color: tab == value ? AppTheme.textPrimaryOn(brightness) : AppTheme.textMutedOn(brightness))),
                ]),
              ),
            ),
          ),
      ]),
    );
  }

  /// تبويب الفواتير الكامل (14a/14b) — بطاقة "مستحق خلال 7 أيام" وشريط
  /// تقويم أسبوعي عند وجود فواتير، أو حالة فراغ بستة اقتراحات سريعة.
  Widget _billsTab(AppLocalizations l10n, Brightness brightness, FinanceSnapshot snapshot) {
    final allBills = snapshot.bills;
    if (allBills.isEmpty) return _billsEmptyState(l10n, brightness, snapshot);
    final now = DateTime.now();
    final upcoming = allBills.where((b) => !b.paid && !b.dueDate.isBefore(DateTime(now.year, now.month, now.day)) && b.dueDate.isBefore(now.add(const Duration(days: 7)))).toList();
    final overdueCount = allBills.where((b) => !b.paid && b.dueDate.isBefore(now)).length;
    final dueSoonTotal = upcoming.fold(0.0, (sum, b) => sum + b.amount);
    final filtered = _filteredBills(snapshot);
    final overdueBills = filtered.where((b) => !b.paid && b.dueDate.isBefore(now)).toList()..sort((a, c) => a.dueDate.compareTo(c.dueDate));
    final thisWeekBills = filtered.where((b) => !b.paid && !b.dueDate.isBefore(DateTime(now.year, now.month, now.day)) && b.dueDate.isBefore(now.add(const Duration(days: 7)))).toList()..sort((a, c) => a.dueDate.compareTo(c.dueDate));
    final laterBills = filtered.where((b) => !overdueBills.contains(b) && !thisWeekBills.contains(b)).toList()..sort((a, c) => a.dueDate.compareTo(c.dueDate));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _billsSummaryCard(l10n, brightness, dueSoonTotal, upcoming.length, overdueCount, allBills),
      const SizedBox(height: 14),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          _billFilterChip(l10n.billStatusAll, filtered.length, BillStatus.all),
          _billFilterChip(l10n.billStatusOverdue, allBills.where((b) => !b.paid && b.dueDate.isBefore(now)).length, BillStatus.overdue),
          _billFilterChip(l10n.billStatusUnpaid, allBills.where((b) => !b.paid && b.dueDate.isAfter(now)).length, BillStatus.unpaid),
          _billFilterChip(l10n.billStatusPaid, allBills.where((b) => b.paid).length, BillStatus.paid, isLast: true),
        ]),
      ),
      const SizedBox(height: 16),
      if (overdueBills.isNotEmpty) ...[
        Text(l10n.overdueSection, style: AppTheme.sectionStyle.copyWith(fontSize: 15, color: AppTheme.negativeOn(brightness))),
        const SizedBox(height: 6),
        Card(child: Column(children: [for (final (index, bill) in overdueBills.indexed) _billRow(l10n, brightness, snapshot, bill, divider: index < overdueBills.length - 1)])),
        const SizedBox(height: 16),
      ],
      if (thisWeekBills.isNotEmpty) ...[
        Text(l10n.thisWeekSection, style: AppTheme.sectionStyle.copyWith(fontSize: 15)),
        const SizedBox(height: 6),
        Card(child: Column(children: [for (final (index, bill) in thisWeekBills.indexed) _billRow(l10n, brightness, snapshot, bill, divider: index < thisWeekBills.length - 1)])),
        const SizedBox(height: 16),
      ],
      if (laterBills.isNotEmpty) ...[
        ..._buildMonthlyLaterBills(l10n, brightness, snapshot, laterBills),
      ],
      if (filtered.isEmpty) _emptyState(l10n.noMatchingBills, l10n.tryChangingSearchOrFilter),
    ]);
  }

  static const _arMonths = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
  ];

  String _formatBillMonth(DateTime date) {
    final isArabic = (Intl.defaultLocale ?? 'ar').startsWith('ar');
    if (!isArabic) {
      return DateFormat('MMMM y', 'en').format(date);
    }
    return '${_arMonths[date.month - 1]} ${date.year}';
  }

  List<Widget> _buildMonthlyLaterBills(
    AppLocalizations l10n,
    Brightness brightness,
    FinanceSnapshot snapshot,
    List<Bill> bills,
  ) {
    final groups = <DateTime, List<Bill>>{};
    for (final b in bills) {
      final key = DateTime(b.dueDate.year, b.dueDate.month);
      groups.putIfAbsent(key, () => []).add(b);
    }
    final sortedMonths = groups.keys.toList()..sort((a, b) => a.compareTo(b));
    final widgets = <Widget>[];

    for (final month in sortedMonths) {
      final monthBills = groups[month]!;
      final totalAmount = monthBills.fold(0.0, (sum, b) => sum + b.amount);

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatBillMonth(month),
                style: AppTheme.sectionStyle.copyWith(fontSize: 15),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.neutralBgOn(brightness),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  formatMoney(totalAmount),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.neutralOn(brightness),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      widgets.add(
        Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            children: [
              for (final (index, bill) in monthBills.indexed)
                _billRow(
                  l10n,
                  brightness,
                  snapshot,
                  bill,
                  divider: index < monthBills.length - 1,
                ),
            ],
          ),
        ),
      );
    }

    return widgets;
  }

  Widget _billFilterChip(String label, int count, BillStatus status, {bool isLast = false}) {
    final brightness = Theme.of(context).brightness;
    final selected = billStatus == status;
    return Padding(
      padding: EdgeInsetsDirectional.only(end: isLast ? 0 : 8),
      child: GestureDetector(
        onTap: () => setState(() => billStatus = status),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: selected ? AppTheme.textPrimaryOn(brightness) : null, border: selected ? null : Border.all(color: AppTheme.cardBorderOn(brightness))),
          child: Text('$label $count', style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: selected ? FontWeight.w600 : FontWeight.w400, color: selected ? AppTheme.screenBgOn(brightness) : AppTheme.textMutedOn(brightness))),
        ),
      ),
    );
  }

  /// بطاقة سطح الحبر: مستحق خلال 7 أيام + شريط تقويم أسبوعي بنقطة تحت
  /// كل يوم فيه فاتورة مستحقة (14a).
  Widget _billsSummaryCard(AppLocalizations l10n, Brightness brightness, double dueSoonTotal, int upcomingCount, int overdueCount, List<Bill> allBills) {
    final now = DateTime.now();
    final weekDays = List.generate(7, (i) => now.add(Duration(days: i)));
    final dueDays = allBills.where((b) => !b.paid).map((b) => DateTime(b.dueDate.year, b.dueDate.month, b.dueDate.day)).toSet();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.dueWithin7Days, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
              const SizedBox(height: 6),
              Text(formatMoney(dueSoonTotal), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 28)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(l10n.billsCountLabel(upcomingCount), style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
            if (overdueCount > 0) ...[const SizedBox(height: 4), Text(l10n.overdueCountLabel(overdueCount), style: AppTheme.labelStyle.copyWith(color: AppTheme.darkCardSalmon, fontWeight: FontWeight.w600))],
          ]),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          for (final day in weekDays)
            Expanded(
              child: Column(children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: _isSameDay(day, now) ? AppTheme.heroMutedOn(brightness).withValues(alpha: .18) : null),
                  child: Text('${day.day}', style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: _isSameDay(day, now) ? FontWeight.w700 : FontWeight.w500, color: AppTheme.heroOnSurfaceOn(brightness))),
                ),
                const SizedBox(height: 3),
                Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle, color: dueDays.contains(DateTime(day.year, day.month, day.day)) ? AppTheme.brassOn(brightness) : Colors.transparent)),
              ]),
            ),
        ]),
      ]),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  /// أيقونة حسب اسم الفاتورة — كهرباء/مياه/إنترنت/موبايل/غاز/مدرسة،
  /// وإلا أيقونة فاتورة عامة. مطابقة نصية على الاسم لأنه ما في حقل
  /// نوع مخصّص للفواتير حالياً.
  IconData _billIcon(String name) {
    final lower = name.toLowerCase();
    if (name.contains('كهرباء') || lower.contains('electric')) return Icons.bolt_rounded;
    if (name.contains('مياه') || name.contains('ماء') || lower.contains('water')) return Icons.water_drop_rounded;
    if (name.contains('إنترنت') || name.contains('انترنت') || lower.contains('internet') || lower.contains('wifi')) return Icons.wifi_rounded;
    if (name.contains('موبايل') || name.contains('جوال') || lower.contains('mobile') || lower.contains('phone')) return Icons.smartphone_rounded;
    if (name.contains('غاز') || lower.contains('gas')) return Icons.local_gas_station_rounded;
    if (name.contains('مدرسة') || name.contains('قسط') || lower.contains('school')) return Icons.school_rounded;
    return Icons.receipt_long_rounded;
  }

  Widget _billRow(AppLocalizations l10n, Brightness brightness, FinanceSnapshot snapshot, Bill bill, {required bool divider}) {
    final now = DateTime.now();
    final days = DateTime(bill.dueDate.year, bill.dueDate.month, bill.dueDate.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    final overdue = !bill.paid && days < 0;
    final tagText = bill.paid ? l10n.billStatusPaid : (overdue ? l10n.overdueByDays(-days) : (days == 0 ? l10n.dueTodayLabel : l10n.dueInDaysLabel(days)));
    final tagColor = bill.paid ? AppTheme.positiveOn(brightness) : (overdue ? AppTheme.negativeOn(brightness) : (days <= 2 ? AppTheme.brassOn(brightness) : AppTheme.textMutedOn(brightness)));
    final tagBg = bill.paid ? AppTheme.positiveBgOn(brightness) : (overdue ? AppTheme.negativeBgOn(brightness) : (days <= 2 ? AppTheme.proBgOn(brightness) : AppTheme.cardBorderOn(brightness).withValues(alpha: .3)));
    return InkWell(
      onTap: () => _editBill(snapshot, bill),
      onLongPress: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.delete),
            content: Text('${l10n.delete} "${bill.name}"؟'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.negativeOn(brightness),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.delete),
              ),
            ],
          ),
        );
        if (confirm == true) {
          await _deleteBill(bill.id);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: AppTheme.cardBorderOn(brightness))) : null),
        child: Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: overdue ? AppTheme.negativeBgOn(brightness) : AppTheme.neutralBgOn(brightness), borderRadius: BorderRadius.circular(12)), child: Icon(_billIcon(bill.name), size: 19, color: overdue ? AppTheme.negativeOn(brightness) : AppTheme.neutralOn(brightness))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(bill.name, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
              Text(overdue ? l10n.wasDueOn(formatDate(bill.dueDate)) : l10n.billDueDateLabel(formatDate(bill.dueDate)), style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness))),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(formatMoney(bill.amount), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => _toggleBillPaid(bill),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: tagBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: tagColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      bill.paid ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                      size: 12,
                      color: tagColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      tagText,
                      style: AppTheme.labelStyle.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: tagColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  /// حالة فراغ الفواتير — شرح بسيط وستة اقتراحات سريعة (كهرباء/مياه/
  /// إنترنت/موبايل/غاز/قسط مدرسة) بدل قائمة فاضية بلا تفسير (14b).
  Widget _billsEmptyState(AppLocalizations l10n, Brightness brightness, FinanceSnapshot snapshot) {
    final quickAdds = [(l10n.electricityBill, Icons.bolt_rounded), (l10n.waterBill, Icons.water_drop_rounded), (l10n.internetBill, Icons.wifi_rounded), (l10n.mobileBill, Icons.smartphone_rounded), (l10n.gasBill, Icons.local_gas_station_rounded), (l10n.schoolInstallmentBill, Icons.school_rounded)];
    return Column(children: [
      const SizedBox(height: 20),
      Container(width: 64, height: 64, decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(18)), child: Icon(Icons.receipt_long_rounded, size: 32, color: AppTheme.brassOn(brightness))),
      const SizedBox(height: 16),
      Text(l10n.noBillsYet, textAlign: TextAlign.center, style: AppTheme.sectionStyle.copyWith(fontSize: 17)),
      const SizedBox(height: 6),
      Text(l10n.noBillsYetHint, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(fontSize: 13, height: 1.6, color: AppTheme.textMutedOn(brightness))),
      const SizedBox(height: 18),
      Text(l10n.startWithOneOfThese, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness), fontWeight: FontWeight.w600)),
      const SizedBox(height: 10),
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.05,
        children: [for (final (label, icon) in quickAdds) _quickAddTile(brightness, icon, label, snapshot)],
      ),
      const SizedBox(height: 20),
      FilledButton.icon(onPressed: () => _addBill(snapshot), icon: const Icon(Icons.add_rounded, size: 19), label: Text(l10n.addBill)),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: () => _openReceiptCapture(context), icon: const Icon(Icons.document_scanner_outlined, size: 19), label: Text(l10n.scanBill)),
    ]);
  }

  Widget _quickAddTile(Brightness brightness, IconData icon, String label, FinanceSnapshot snapshot) => Material(
    color: AppTheme.cardBgOn(brightness),
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _addBill(snapshot, prefilledName: label),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 22, color: AppTheme.brassOn(brightness)),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      ),
    ),
  );

  Future<void> _openReceiptCapture(BuildContext context) async {
    if (!await requireFeature(context, ref, PremiumFeature.receiptCapture)) return;
    if (!context.mounted) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReceiptCaptureScreen()));
  }

  List<Bill> _filteredBills(FinanceSnapshot snapshot) => filterBills(snapshot.bills, query: billQuery, status: billStatus);
  List<Subscription> _filteredSubscriptions(FinanceSnapshot snapshot) => filterSubscriptions(snapshot.subscriptions, query: subscriptionQuery, status: subscriptionStatus);

  /// بطاقة عبء الاشتراكات: مجموع الشهري والسنوي بسطح الحبر (hero) —
  /// نفس اتفاقية البطاقة الرئيسية بالشاشات الأخرى.
  Widget _subscriptionsBurdenCard(FinanceSnapshot snapshot) {
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    final activeSubs = snapshot.subscriptions.where((item) => item.active);
    final monthly = activeSubs.fold<double>(0, (sum, item) => sum + item.monthlyCost);
    final yearly = activeSubs.fold<double>(0, (sum, item) => sum + item.yearlyCost);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.monthlyBurden, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
            const SizedBox(height: 6),
            Text(formatMoney(monthly), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 24)),
          ]),
        ),
        Container(width: 1, height: 36, color: AppTheme.heroMutedOn(brightness).withValues(alpha: .3)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.yearlyBurden, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
            const SizedBox(height: 6),
            Text(formatMoney(yearly), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 24)),
          ]),
        ),
      ]),
    );
  }

  /// اشتراك موقوف بيظهر بلون مكتوم (أيقونة/اسم/مبلغ) — إشارة بصرية إنه
  /// غير نشط حالياً بلا ما تخفيه عن القائمة.
  Widget _subscriptionTile(Subscription item) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final muted = brightness == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive;
    final color = item.active ? null : muted;
    return ListTile(
      leading: Icon(Icons.autorenew_rounded, color: color),
      title: Text(item.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, color: color)),
      subtitle: Text(l10n.nextPaymentLabel(formatDate(item.nextPayment)), style: AppTheme.labelStyle.copyWith(color: item.active ? AppTheme.textMutedOn(brightness) : muted)),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(formatMoney(item.monthlyCost), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: color)),
        IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _deleteSubscription(item.id), tooltip: l10n.deleteSubscriptionTooltip),
      ]),
    );
  }

  Widget _searchField(String hint, ValueChanged<String> onChanged) => TextField(
    decoration: InputDecoration(hintText: hint, prefixIcon: const Icon(Icons.search), isDense: true),
    onChanged: onChanged,
  );
  Widget _emptyState(String title, String subtitle) {
    final brightness = Theme.of(context).brightness;
    return Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(children: [
      Icon(Icons.pie_chart_outline, size: 42, color: AppTheme.iconInactive),
      const SizedBox(height: 8),
      Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(subtitle, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
    ]),
  );
  }
  Widget _budgetCard(FinanceSnapshot snapshot, Budget budget) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final spent = snapshot.spentFor(budget);
    final percent = snapshot.percentUsedFor(budget);
    final over = snapshot.isOverBudget(budget);
    final color = over ? AppTheme.negativeOn(brightness) : (percent > .8 ? AppTheme.brassOn(brightness) : AppTheme.positiveOn(brightness));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(snapshot.categoryName(budget.categoryId), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold))),
                IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _editBudget(snapshot, budget), tooltip: l10n.editBudgetTooltip),
                IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _deleteBudget(budget.id), tooltip: l10n.deleteBudgetTooltip),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.spentOfBudget(formatMoney(spent), formatMoney(budget.amount)), style: AppTheme.bodyStyle.copyWith(color: color, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: percent.clamp(0, 1), minHeight: 8, borderRadius: BorderRadius.circular(6), color: over ? AppTheme.negativeOn(brightness) : AppTheme.brassOn(brightness), backgroundColor: color.withValues(alpha: .12)),
            const SizedBox(height: 6),
            Text(over ? l10n.overBudgetBy(formatMoney(spent - budget.amount)) : l10n.budgetRemaining(formatMoney(snapshot.remainingFor(budget))), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: over ? AppTheme.negativeOn(brightness) : AppTheme.textMutedOn(brightness))),
          ],
        ),
      ),
    );
  }
  Widget _goalCard(Goal goal) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final isComplete = goal.progress >= 1;
    // الهدف المكتمل هو المكان الوحيد اللي صف قائمة بياخد فيه معاملة
    // سطح الحبر (hero) — علامة مميّزة إنه أُنجز، مو صف عادي بالقائمة.
    if (isComplete) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge), boxShadow: AppTheme.cardShadowOn(brightness)),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppTheme.positiveOn(brightness), shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, color: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(goal.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: AppTheme.heroOnSurfaceOn(brightness))),
              const SizedBox(height: 2),
              Text(formatMoney(goal.targetAmount), style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
            ]),
          ),
          TextButton.icon(
            icon: Icon(Icons.delete_outline_rounded, color: AppTheme.heroMutedOn(brightness)),
            onPressed: () => _deleteGoal(goal.id),
            label: Text(l10n.deleteGoalAction, style: TextStyle(color: AppTheme.heroMutedOn(brightness))),
          ),
        ]),
      );
    }
    return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(goal.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
              Text('${(goal.progress * 100).round()}%', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: goal.progress, minHeight: 8, borderRadius: BorderRadius.circular(6), color: AppTheme.brassOn(brightness), backgroundColor: AppTheme.brassOn(brightness).withValues(alpha: .12)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text(l10n.goalRemaining(formatMoney(goal.remaining)), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))),
              if (goal.remaining > 0)
                FilledButton.icon(
                  icon: const Icon(Icons.check_circle_outline),
                  onPressed: () => _completeGoal(goal),
                  label: Text(l10n.completeGoalAction),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _deleteGoal(goal.id),
              label: Text(l10n.deleteGoalAction),
            ),
          ),
        ],
      ),
    ),
  );
  }
  Future<void> _deleteBudget(String id) async {
    final failureMessage = AppLocalizations.of(context).budgetDeleteFailed;
    try {
      await ref.read(financeControllerProvider.notifier).deleteBudget(id);
    } catch (_) {
      _message(failureMessage);
    }
  }

  Future<void> _toggleBillPaid(Bill bill) async {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;

    if (bill.paid) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('إلغاء الدفع'),
          content: Text('هل تريد إعادة فاتورة "${bill.name}" إلى غير مدفوعة؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('تأكيد'),
            ),
          ],
        ),
      );
      if (confirm == true) {
        try {
          await ref.read(financeControllerProvider.notifier).toggleBillPaid(bill.id, markPaid: false);
          if (mounted) _message('تمت إعادة الفاتورة إلى غير مدفوعة');
        } catch (_) {
          if (mounted) _message('تعذر تحديث الفاتورة');
        }
      }
      return;
    }

    bool recordExpense = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('تسجيل الفاتورة كمدفوعة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('هل قمت بتسديد فاتورة "${bill.name}" بقيمة ${formatMoney(bill.amount)}؟'),
              const SizedBox(height: 16),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: recordExpense,
                title: const Text('تسجيلها كمصروف في الحساب'),
                subtitle: const Text('سيتم خصم المبلغ من الرصيد وقيد العملية'),
                onChanged: (val) => setDialogState(() => recordExpense = val ?? true),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.positiveOn(brightness),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogCtx, true),
              child: const Text('تأكيد الدفع'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(financeControllerProvider.notifier).toggleBillPaid(
          bill.id,
          markPaid: true,
          recordExpense: recordExpense,
        );
        if (mounted) _message('تم تسجيل الفاتورة كمدفوعة بنجاح ✓');
      } catch (_) {
        if (mounted) _message('تعذر تحديث الفاتورة');
      }
    }
  }

  Future<void> _deleteBill(String id) async {
    final failureMessage = AppLocalizations.of(context).billDeleteFailed;
    try {
      await ref.read(financeControllerProvider.notifier).deleteBill(id);
    } catch (_) {
      _message(failureMessage);
    }
  }

  Future<void> _deleteSubscription(String id) async {
    final failureMessage = AppLocalizations.of(context).subscriptionDeleteFailed;
    try {
      await ref.read(financeControllerProvider.notifier).deleteSubscription(id);
    } catch (_) {
      _message(failureMessage);
    }
  }

  Future<void> _deleteGoal(String id) async {
    final failureMessage = AppLocalizations.of(context).goalDeleteFailed;
    try {
      await ref.read(financeControllerProvider.notifier).deleteGoal(id);
    } catch (_) {
      _message(failureMessage);
    }
  }

  Future<void> _completeGoal(Goal goal) async {
    final failureMessage = AppLocalizations.of(context).goalCompleteFailed;
    try {
      await ref.read(financeControllerProvider.notifier).completeGoal(goal.id);
    } catch (_) {
      _message(failureMessage);
    }
  }
  Future<void> _addBill(FinanceSnapshot snapshot, {String? prefilledName}) async {
    final l10n = AppLocalizations.of(context);
    if (snapshot.accounts.isEmpty) { _message(l10n.addAccountFirst); return; }
    await _billSheet(title: l10n.addBillTitle, accountId: snapshot.accounts.first.id, initialName: prefilledName ?? '', onSave: ({required name, required amount, required dueDate, required reminderEnabled, required reminderAt, required accountId, bool paid = false}) => ref.read(financeControllerProvider.notifier).addBill(name: name, amount: amount, dueDate: dueDate, accountId: accountId, reminderEnabled: reminderEnabled, reminderAt: reminderAt));
  }

  Future<void> _editBill(FinanceSnapshot snapshot, Bill bill) async {
    await _billSheet(
      title: AppLocalizations.of(context).editBillTitle,
      accountId: bill.accountId,
      initialName: bill.name,
      initialAmount: bill.amount,
      initialDueDate: bill.dueDate,
      initialReminderEnabled: bill.reminderEnabled,
      initialReminderAt: bill.reminderAt,
      initialPaid: bill.paid,
      onSave: ({required name, required amount, required dueDate, required reminderEnabled, required reminderAt, required accountId, bool paid = false}) =>
          ref.read(financeControllerProvider.notifier).updateBill(Bill(id: bill.id, name: name, amount: amount, dueDate: dueDate, categoryId: bill.categoryId, accountId: accountId, recurrence: bill.recurrence, paid: paid, reminderEnabled: reminderEnabled, reminderAt: reminderAt, note: bill.note)),
      showPaidToggle: true,
    );
  }

  Future<void> _billSheet({
    required String title,
    required String accountId,
    required Future<void> Function({required String name, required double amount, required DateTime dueDate, required bool reminderEnabled, required DateTime? reminderAt, required String accountId, bool paid}) onSave,
    String initialName = '',
    double? initialAmount,
    DateTime? initialDueDate,
    bool initialReminderEnabled = false,
    DateTime? initialReminderAt,
    bool initialPaid = false,
    bool showPaidToggle = false,
    Future<void> Function()? onDelete,
  }) async {
    final name = TextEditingController(text: initialName);
    final amount = TextEditingController(text: initialAmount == null ? '' : initialAmount.toStringAsFixed(2));
    var dueDate = initialDueDate ?? DateTime.now().add(const Duration(days: 7));
    var reminderEnabled = initialReminderEnabled;
    var reminderAt = initialReminderAt;
    var paid = initialPaid;
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(title, style: AppTheme.sectionStyle.copyWith(fontSize: 20)),
              const SizedBox(height: 12),
              TextField(controller: name, decoration: InputDecoration(labelText: l10n.nameLabel)),
              const SizedBox(height: 10),
              TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.amount)),
              const SizedBox(height: 10),
              ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.event_outlined), title: Text(l10n.billDueDateLabel(formatDate(dueDate))), onTap: () async { final picked = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 3650)), lastDate: DateTime.now().add(const Duration(days: 3650)), initialDate: dueDate); if (picked != null) setSheetState(() => dueDate = picked); }),
              if (showPaidToggle) ...[
                const SizedBox(height: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  onTap: () => setSheetState(() => paid = !paid),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: paid ? AppTheme.positiveBgOn(Theme.of(context).brightness) : (Theme.of(context).brightness == Brightness.dark ? AppTheme.darkCardHairline : AppTheme.dividerLight),
                      borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                      border: Border.all(
                        color: paid ? AppTheme.positiveOn(Theme.of(context).brightness) : AppTheme.cardBorderOn(Theme.of(context).brightness),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          paid ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          color: paid ? AppTheme.positiveOn(Theme.of(context).brightness) : AppTheme.textMutedOn(Theme.of(context).brightness),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                paid ? 'تم دفع هذه الفاتورة' : 'الفاتورة غير مدفوعة بعد',
                                style: AppTheme.bodyStyle.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: paid ? AppTheme.positiveOn(Theme.of(context).brightness) : null,
                                ),
                              ),
                              Text(
                                paid ? 'اضغط للعودة كغير مدفوعة' : 'اضغط لتسجيلها كمدفوعة',
                                style: AppTheme.labelStyle.copyWith(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: paid,
                          activeThumbColor: AppTheme.positiveOn(Theme.of(context).brightness),
                          onChanged: (value) => setSheetState(() => paid = value),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.enableReminderToggle), value: reminderEnabled, onChanged: (value) => setSheetState(() => reminderEnabled = value)),
              if (reminderEnabled) ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.alarm_outlined), title: Text(reminderAt == null ? l10n.chooseReminderTime : TimeOfDay.fromDateTime(reminderAt!).format(context)), onTap: () async { final picked = await showTimePicker(context: context, initialTime: reminderAt == null ? const TimeOfDay(hour: 9, minute: 0) : TimeOfDay.fromDateTime(reminderAt!)); if (picked != null) setSheetState(() => reminderAt = DateTime(dueDate.year, dueDate.month, dueDate.day, picked.hour, picked.minute)); }),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final parsedAmount = double.tryParse(amount.text);
                  if (parsedAmount == null || parsedAmount <= 0) { _message(l10n.enterAmountGreaterThanZero); return; }
                  if (reminderEnabled && reminderAt == null) { _message(l10n.chooseReminderTimeValidation); return; }
                  try {
                    await onSave(name: name.text, amount: parsedAmount, dueDate: dueDate, reminderEnabled: reminderEnabled, reminderAt: reminderAt, accountId: accountId, paid: paid);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  } catch (error) {
                    _message(userFacingError(error));
                  }
                },
                child: Text(l10n.save),
              ),
              if (onDelete != null) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: sheetContext,
                      builder: (ctx) => AlertDialog(
                        title: Text(l10n.delete),
                        content: Text('${l10n.delete} "${name.text}"؟'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(l10n.cancel),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.negativeOn(Theme.of(context).brightness),
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text(l10n.delete),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await onDelete();
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    }
                  },
                  icon: Icon(Icons.delete_outline_rounded, size: 18, color: AppTheme.negativeOn(Theme.of(context).brightness)),
                  label: Text(l10n.delete, style: TextStyle(color: AppTheme.negativeOn(Theme.of(context).brightness), fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppTheme.negativeOn(Theme.of(context).brightness).withValues(alpha: .5)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
  Future<void> _addSubscription(FinanceSnapshot snapshot) async {
    final l10n = AppLocalizations.of(context);
    if (snapshot.accounts.isEmpty) { _message(l10n.addAccountFirst); return; }
    final name = TextEditingController();
    final amount = TextEditingController();
    await showDialog<void>(context: context, builder: (dialog) => AlertDialog(title: Text(l10n.addSubscription), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: InputDecoration(labelText: l10n.nameLabel)), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.monthlyAmount))]), actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: Text(l10n.cancel)), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addSubscription(name: name.text, amount: double.parse(amount.text), nextPayment: DateTime.now().add(const Duration(days: 30)), accountId: snapshot.accounts.first.id); if (dialog.mounted) Navigator.pop(dialog); } catch (_) { _message(l10n.subscriptionSaveFailed); } }, child: Text(l10n.save))]));
  }
  Future<void> _addGoal() async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final amount = TextEditingController();
    await showDialog<void>(context: context, builder: (dialog) => AlertDialog(title: Text(l10n.addGoal), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: InputDecoration(labelText: l10n.nameLabel)), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.targetAmount))]), actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: Text(l10n.cancel)), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addGoal(name: name.text, target: double.parse(amount.text), deadline: DateTime.now().add(const Duration(days: 365))); if (dialog.mounted) Navigator.pop(dialog); } catch (_) { _message(l10n.goalSaveFailed); } }, child: Text(l10n.save))]));
  }

  Future<void> _addBudget() async {
    await AddBudgetDialog.show(context);
  }

  Future<void> _editBudget(FinanceSnapshot snapshot, Budget budget) async {
    final l10n = AppLocalizations.of(context);
    final amount = TextEditingController(text: budget.amount.toStringAsFixed(0));
    String selectedCategoryId = budget.categoryId;
    await showDialog<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.editBudgetTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (snapshot.categories.isNotEmpty) ...[
                Text(l10n.categories, style: AppTheme.labelStyle),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: snapshot.categories.any((c) => c.id == selectedCategoryId) ? selectedCategoryId : snapshot.categories.first.id,
                  items: snapshot.categories
                      .map((cat) => DropdownMenuItem(
                            value: cat.id,
                            child: Text(cat.name),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedCategoryId = val);
                  },
                  decoration: const InputDecoration(isDense: true),
                ),
                const SizedBox(height: 12),
              ],
              TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.monthlyAmount)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: Text(l10n.cancel)),
            FilledButton(
              onPressed: () async {
                final parsedAmount = double.tryParse(amount.text);
                if (parsedAmount == null || parsedAmount <= 0) return;
                try {
                  await ref.read(financeControllerProvider.notifier).updateBudget(Budget(id: budget.id, categoryId: selectedCategoryId, amount: parsedAmount, month: budget.month));
                  if (dialog.mounted) Navigator.pop(dialog);
                } catch (_) {
                  _message(l10n.budgetUpdateFailed);
                }
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  void _message(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
}
