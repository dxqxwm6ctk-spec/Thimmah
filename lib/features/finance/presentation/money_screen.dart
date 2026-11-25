import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/entitlement/feature_gate.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../core/export/export_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../receipts/presentation/receipt_capture_screen.dart';
import '../../payment_capture/presentation/payment_capture_controller.dart';
import 'finance_visuals.dart';
import '../../rent/presentation/rent_controller.dart' show rentPaymentByTransactionProvider;
import '../../rent/presentation/rent_ui.dart' show rentMonthShort;
import '../../spaces/presentation/space_controller.dart' show spaceTransactionLinksProvider;
import '../domain/account_reconciliation.dart';
import '../domain/finance_filters.dart';
import '../domain/finance_models.dart';
import '../domain/smart_categorization.dart';
import 'finance_controller.dart';

class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});
  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  int tab = 0;
  String query = '';
  TransactionSort sort = TransactionSort.dateDesc;
  bool _openedAccountFromRoute = false;
  final Set<String> _collapsedMonths = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_openedAccountFromRoute ||
        GoRouterState.of(context).uri.queryParameters['addAccount'] != 'true') {
      return;
    }
    _openedAccountFromRoute = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _addAccount(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final state = ref.watch(financeControllerProvider);
    final rentLinks = ref.watch(rentPaymentByTransactionProvider);
    final spaceLinks = ref.watch(spaceTransactionLinksProvider);
    final pendingCaptures = ref.watch(paymentCaptureControllerProvider.select((state) => state.pending.length));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.money, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
        actions: [
          IconButton(icon: const Icon(Icons.photo_camera_outlined), tooltip: l10n.captureReceipt, onPressed: () => _openReceiptCapture(context)),
          IconButton(icon: const Icon(Icons.folder_open_outlined), tooltip: l10n.receiptArchive, onPressed: () => context.push('/receipts/archive')),
          PopupMenuButton<String>(
            icon: const Icon(Icons.ios_share_outlined),
            tooltip: l10n.exportTransactions,
            onSelected: (value) => _exportTransactions(context, state.valueOrNull, value),
            itemBuilder: (context) => [PopupMenuItem(value: 'pdf', child: Text(l10n.exportPdf)), PopupMenuItem(value: 'csv', child: Text(l10n.exportCsv))],
          ),
        ],
      ),
      floatingActionButton: state.valueOrNull == null || tab >= 2
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: [
              FloatingActionButton(
                heroTag: 'money-scan',
                onPressed: () => _openReceiptCapture(context),
                backgroundColor: AppTheme.cardBgOn(brightness),
                foregroundColor: AppTheme.textPrimaryOn(brightness),
                shape: const CircleBorder(),
                elevation: 0,
                child: const Icon(Icons.photo_camera_outlined),
              ),
              const SizedBox(width: 10),
              FloatingActionButton.extended(
                heroTag: 'money-add',
                onPressed: state.valueOrNull!.accounts.isEmpty ? () => _addAccount(context) : () => _addTransaction(context, state.valueOrNull!, tab == 0),
                backgroundColor: AppTheme.brassOn(brightness),
                foregroundColor: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
                shape: const StadiumBorder(),
                icon: const Icon(Icons.add_rounded),
                label: Text(tab == 0 ? l10n.addExpense : l10n.addIncome),
              ),
            ]),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(userFacingError(e))),
        data: (snapshot) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            // بطاقة الرصيد المضغوطة — الشهر جنب الرصيد الكلي بلا أزرار
            // إجراء داخلها (الإجراءات صارت بالـFAB تحت)، حتى تاخد قائمة
            // العمليات أكبر مساحة ممكنة (13b «list-first»).
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l10n.totalBalance, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
                    const SizedBox(height: 6),
                    Text(formatMoney(snapshot.totalBalance), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 28)),
                  ]),
                ),
                const SizedBox(width: 16),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(l10n.thisMonth, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
                  const SizedBox(height: 6),
                  Row(children: [
                    Text('+${snapshot.currentMonthIncome.toStringAsFixed(2)}', style: AppTheme.labelStyle.copyWith(color: AppTheme.positiveOn(brightness), fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
                    const SizedBox(width: 6),
                    Text('−${snapshot.currentMonthExpenses.toStringAsFixed(2)}', style: AppTheme.labelStyle.copyWith(color: AppTheme.negativeOn(brightness), fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
                  ]),
                  const SizedBox(height: 6),
                  // صرف اليوم — مؤشر سريع بدون ما يفتح التقارير.
                  Text(l10n.spentToday(formatMoney(_spentToday(snapshot))), style: AppTheme.labelStyle.copyWith(fontSize: 11.5, color: AppTheme.heroMutedOn(brightness))),
                ]),
              ]),
            ),
            const SizedBox(height: 14),
            // صف الاختصارات الستة — رقاقات قابلة للتمرير أفقياً بدل شبكة
            // ثابتة، حتى تفضل قائمة العمليات هي الأكبر بالشاشة.
            SizedBox(
              height: 40,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                _shortcutPill(context, brightness, icon: Icons.sms_outlined, color: AppTheme.brassOn(brightness), bg: AppTheme.proBgOn(brightness), label: pendingCaptures > 0 ? '${l10n.paymentMessages} ($pendingCaptures)' : l10n.paymentMessages, onTap: () => context.push('/captures')),
                _shortcutPill(context, brightness, icon: Icons.event_repeat_rounded, color: AppTheme.neutralOn(brightness), bg: AppTheme.neutralBgOn(brightness), label: l10n.instTitle, onTap: () => context.push('/installments')),
                _shortcutPill(context, brightness, icon: Icons.autorenew_rounded, color: AppTheme.positiveOn(brightness), bg: AppTheme.positiveBgOn(brightness), label: l10n.subsTitle, onTap: () => context.push('/subscriptions')),
                _shortcutPill(context, brightness, icon: Icons.diversity_3_rounded, color: AppTheme.brassOn(brightness), bg: AppTheme.proBgOn(brightness), label: l10n.savingsCircles, onTap: () => context.push('/circles')),
                _shortcutPill(context, brightness, icon: Icons.calendar_month_outlined, color: AppTheme.neutralOn(brightness), bg: AppTheme.neutralBgOn(brightness), label: l10n.financialCalendar, onTap: () => context.push('/calendar')),
                _shortcutPill(context, brightness, icon: Icons.people_alt_outlined, color: AppTheme.negativeOn(brightness), bg: AppTheme.negativeBgOn(brightness), label: l10n.debtsAndPeopleShortcut, onTap: () => context.push('/people')),
                _shortcutPill(context, brightness, icon: Icons.home_work_outlined, color: AppTheme.brassOn(brightness), bg: AppTheme.proBgOn(brightness), label: l10n.rentTitle, onTap: () => context.push('/rent')),
                _shortcutPill(context, brightness, icon: Icons.groups_outlined, color: AppTheme.neutralOn(brightness), bg: AppTheme.neutralBgOn(brightness), label: l10n.sharedSpacesShortcut, onTap: () => context.push('/spaces')),
                _shortcutPill(context, brightness, icon: Icons.repeat_rounded, color: AppTheme.positiveOn(brightness), bg: AppTheme.positiveBgOn(brightness), label: l10n.recurringTransactions, onTap: () => context.push('/recurring')),
                _shortcutPill(context, brightness, icon: Icons.bolt_outlined, color: AppTheme.textMutedOn(brightness), bg: brightness == Brightness.dark ? AppTheme.darkCardHairline : AppTheme.dividerLight, label: l10n.templates, onTap: () => context.push('/templates')),
                _shortcutPill(context, brightness, icon: Icons.category_outlined, color: AppTheme.textMutedOn(brightness), bg: brightness == Brightness.dark ? AppTheme.darkCardHairline : AppTheme.dividerLight, label: l10n.categories, onTap: () => context.push('/categories'), isLast: true),
              ]),
            ),
            const SizedBox(height: 16),
            SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 0, label: Text(l10n.expensesTab)),
                ButtonSegment(value: 1, label: Text(l10n.incomeTab)),
                ButtonSegment(value: 2, label: Text(l10n.accountsTab)),
              ],
              selected: {tab},
              onSelectionChanged: (value) => setState(() => tab = value.first),
            ),
            const SizedBox(height: 16),
            if (tab < 2) ...[
              if (_templatesFor(snapshot, tab == 0).isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _templatesFor(snapshot, tab == 0)
                      .map(
                        (template) => ActionChip(
                          avatar: const Icon(Icons.bolt_outlined, size: 16),
                          label: Text(
                            '${template.name} • ${formatMoney(template.amount)}',
                          ),
                          onPressed: () => _useTemplate(context, template),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: l10n.searchByNoteOrPerson,
                        prefixIcon: const Icon(Icons.search),
                        isDense: true,
                      ),
                      onChanged: (value) => setState(() => query = value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<TransactionSort>(
                    icon: const Icon(Icons.sort_rounded),
                    tooltip: l10n.sort,
                    initialValue: sort,
                    onSelected: (value) => setState(() => sort = value),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: TransactionSort.dateDesc,
                        child: Text(l10n.sortNewestFirst),
                      ),
                      PopupMenuItem(
                        value: TransactionSort.dateAsc,
                        child: Text(l10n.sortOldestFirst),
                      ),
                      PopupMenuItem(
                        value: TransactionSort.amountDesc,
                        child: Text(l10n.sortAmountDesc),
                      ),
                      PopupMenuItem(
                        value: TransactionSort.amountAsc,
                        child: Text(l10n.sortAmountAsc),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ..._buildMonthlyGroupedTransactions(
                context,
                l10n,
                brightness,
                snapshot,
                tab == 0
                    ? FinanceTransactionType.expense
                    : FinanceTransactionType.income,
                rentLinks,
                spaceLinks,
              ),
            ] else ...[
              DashedRoundedBorder(
                color: AppTheme.brassOn(brightness),
                radius: AppTheme.radiusButton,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.radiusButton),
                    onTap: () => _addAccount(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add,
                            color: AppTheme.brassOn(brightness),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.addAccount,
                            style: AppTheme.bodyStyle.copyWith(
                              color: AppTheme.brassOn(brightness),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...snapshot.accounts.map(
                (account) =>
                    _accountCard(context, l10n, brightness, snapshot, account),
              ),
              if (snapshot.accounts.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(30),
                  child: Center(child: Text(l10n.addFirstAccount)),
                ),
            ],
          ],
        ),
      ),
    );
  }

  /// رقاقة اختصار واحدة بصف التمرير الأفقي فوق تبويبات المصروفات/الدخل/
  /// الحسابات — أيقونة ملوّنة صغيرة + اسم، بلا حدود شبكة ثابتة.
  double _spentToday(FinanceSnapshot snapshot) {
    final now = DateTime.now();
    return snapshot.transactions
        .where((item) => item.type == FinanceTransactionType.expense && item.date.year == now.year && item.date.month == now.month && item.date.day == now.day)
        .fold<double>(0, (sum, item) => sum + item.amount);
  }

  Widget _shortcutPill(BuildContext context, Brightness brightness, {required IconData icon, required Color color, required Color bg, required String label, required VoidCallback onTap, bool isLast = false}) => Padding(
    padding: EdgeInsetsDirectional.only(end: isLast ? 0 : 8),
    child: Material(
      color: AppTheme.cardBgOn(brightness),
      shape: StadiumBorder(side: BorderSide(color: AppTheme.cardBorderOn(brightness))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 26, height: 26, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: Icon(icon, size: 15, color: color)),
            const SizedBox(width: 8),
            Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimaryOn(brightness))),
          ]),
        ),
      ),
    ),
  );

  /// بطاقة حساب: الاسم/الرصيد بالأعلى، وتحتهم زران متساويا العرض
  /// (تسوية الرصيد / تصدير) — الاتفاقية المعتمدة لكل بطاقة حساب.
  Widget _accountCard(
    BuildContext context,
    AppLocalizations l10n,
    Brightness brightness,
    FinanceSnapshot snapshot,
    Account account,
  ) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.name,
                      style: AppTheme.bodyStyle.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      account.type.name,
                      style: AppTheme.labelStyle.copyWith(
                        color: AppTheme.textMutedOn(brightness),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                formatMoney(snapshot.balanceFor(account.id), signed: true),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _reconcile(context, snapshot, account),
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: Text(
                    l10n.reconcileAccount,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    ),
                    side: BorderSide(color: AppTheme.cardBorderOn(brightness)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PopupMenuButton<String>(
                  tooltip: l10n.exportAccountStatement,
                  onSelected: (value) => _exportAccountStatement(
                    context,
                    snapshot,
                    account,
                    value,
                  ),
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'pdf', child: Text(l10n.exportPdf)),
                    PopupMenuItem(value: 'csv', child: Text(l10n.exportCsv)),
                  ],
                  child: IgnorePointer(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.ios_share_outlined, size: 18),
                      label: Text(
                        l10n.exportAccountStatement,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusPill,
                          ),
                        ),
                        side: BorderSide(
                          color: AppTheme.cardBorderOn(brightness),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  static const _arMonths = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
  ];

  String _formatMonthHeader(DateTime date) {
    final isArabic = (Intl.defaultLocale ?? 'ar').startsWith('ar');
    if (!isArabic) {
      return DateFormat('MMMM y', 'en').format(date);
    }
    return '${_arMonths[date.month - 1]} ${date.year}';
  }

  List<Widget> _buildMonthlyGroupedTransactions(
    BuildContext context,
    AppLocalizations l10n,
    Brightness brightness,
    FinanceSnapshot snapshot,
    FinanceTransactionType type,
    Map<String, dynamic> rentLinks,
    Map<String, dynamic> spaceLinks,
  ) {
    final items = _filteredTransactions(snapshot, type);
    if (items.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(30),
          child: Center(child: Text(l10n.noMatchingTransactions)),
        ),
      ];
    }

    final now = DateTime.now();
    final groups = <DateTime, List<FinanceTransaction>>{};
    for (final item in items) {
      final monthKey = DateTime(item.date.year, item.date.month);
      groups.putIfAbsent(monthKey, () => []).add(item);
    }

    final sortedMonths = groups.keys.toList();
    if (sort == TransactionSort.dateAsc) {
      sortedMonths.sort((a, b) => a.compareTo(b));
    } else {
      sortedMonths.sort((a, b) => b.compareTo(a));
    }

    final widgets = <Widget>[];

    for (final month in sortedMonths) {
      final monthTransactions = groups[month]!;
      final monthTotal = monthTransactions.fold(0.0, (sum, tx) => sum + tx.amount);
      final isCurrentMonth = month.year == now.year && month.month == now.month;
      final monthKey = '${month.year}-${month.month}';
      final isCollapsed = _collapsedMonths.contains(monthKey);

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() {
              if (isCollapsed) {
                _collapsedMonths.remove(monthKey);
              } else {
                _collapsedMonths.add(monthKey);
              }
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isCurrentMonth
                          ? AppTheme.proBgOn(brightness)
                          : (brightness == Brightness.dark
                              ? AppTheme.darkCardHairline
                              : AppTheme.dividerLight),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: isCurrentMonth
                          ? AppTheme.brassOn(brightness)
                          : AppTheme.textMutedOn(brightness),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          _formatMonthHeader(month),
                          style: AppTheme.sectionStyle.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isCurrentMonth) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.proBgOn(brightness),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: AppTheme.brassOn(brightness).withValues(alpha: .3),
                              ),
                            ),
                            child: Text(
                              l10n.thisMonth,
                              style: AppTheme.labelStyle.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.brassOn(brightness),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: tab == 0
                          ? AppTheme.negativeBgOn(brightness)
                          : AppTheme.positiveBgOn(brightness),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      formatMoney(monthTotal),
                      style: TextStyle(
                        color: tab == 0
                            ? AppTheme.negativeOn(brightness)
                            : AppTheme.positiveOn(brightness),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    isCollapsed
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_up_rounded,
                    size: 20,
                    color: AppTheme.textMutedOn(brightness),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      if (!isCollapsed) {
        widgets.add(
          Card(
            margin: const EdgeInsets.only(bottom: 6),
            child: Column(
              children: [
                for (final (index, item) in monthTransactions.indexed)
                  Container(
                    decoration: BoxDecoration(
                      border: index < monthTransactions.length - 1
                          ? Border(bottom: BorderSide(color: AppTheme.cardBorderOn(brightness)))
                          : null,
                    ),
                    child: ListTile(
                      onTap: () {
                        final rent = rentLinks[item.id];
                        if (rent != null) {
                          context.push('/rent/${rent.contract.id}');
                          return;
                        }
                        final space = spaceLinks[item.id];
                        context.push(space == null ? '/money/${item.id}' : '/spaces/${space.space.id}/expense/${space.expense.id}');
                      },
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: tab == 0
                              ? AppTheme.negativeBgOn(brightness)
                              : AppTheme.positiveBgOn(brightness),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          financeIconFor(
                            '${item.note} ${snapshot.categoryName(item.categoryId)}',
                            fallback: tab == 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                          ),
                          size: 19,
                          color: tab == 0
                              ? AppTheme.negativeOn(brightness)
                              : AppTheme.positiveOn(brightness),
                        ),
                      ),
                      title: Text(
                        item.note.isEmpty
                            ? (tab == 0 ? l10n.expenseFallbackLabel : l10n.incomeFallbackLabel)
                            : item.note,
                        style: AppTheme.bodyStyle.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: rentLinks[item.id] == null && spaceLinks[item.id] == null
                          ? Text(
                              formatDate(item.date),
                              style: AppTheme.labelStyle.copyWith(
                                fontSize: 11,
                                color: AppTheme.textMutedOn(brightness),
                              ),
                            )
                          : Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: rentLinks[item.id] != null
                                        ? AppTheme.proBgOn(brightness)
                                        : AppTheme.neutralBgOn(brightness),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    rentLinks[item.id] != null
                                        ? l10n.rentTag(rentMonthShort(rentLinks[item.id]!.payment.period))
                                        : spaceLinks[item.id]!.space.name,
                                    style: AppTheme.labelStyle.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: rentLinks[item.id] != null
                                          ? AppTheme.brassOn(brightness)
                                          : AppTheme.neutralOn(brightness),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    formatDate(item.date),
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.labelStyle.copyWith(
                                      fontSize: 11,
                                      color: AppTheme.textMutedOn(brightness),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      trailing: Text(
                        formatMoney(item.amount),
                        style: TextStyle(
                          color: tab == 0
                              ? AppTheme.negativeOn(brightness)
                              : AppTheme.positiveOn(brightness),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }
    }

    return widgets;
  }

  List<FinanceTransaction> _filteredTransactions(
    FinanceSnapshot snapshot,
    FinanceTransactionType type,
  ) => filterTransactions(
    snapshot.transactions,
    query: query,
    type: type,
    sort: sort,
  );
  List<TransactionTemplate> _templatesFor(
    FinanceSnapshot snapshot,
    bool expense,
  ) => snapshot.templates
      .where(
        (item) =>
            item.type ==
            (expense
                ? FinanceTransactionType.expense
                : FinanceTransactionType.income),
      )
      .toList();

  Future<void> _useTemplate(
    BuildContext context,
    TransactionTemplate template,
  ) async {
    try {
      await ref
          .read(financeControllerProvider.notifier)
          .addTransactionFromTemplate(template);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).templateAdded(template.name),
            ),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(userFacingError(error))));
      }
    }
  }

  /// نقطة الدخول الأساسية لتصوير الفواتير — محمية بـPro هون فقط؛ بمجرد
  /// الدخول لمسار التصوير ما في إعادة فحص بأي شاشة فرعية (تكرار مزعج).
  Future<void> _openReceiptCapture(BuildContext context) async {
    if (!await requireFeature(context, ref, PremiumFeature.receiptCapture)) {
      return;
    }
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ReceiptCaptureScreen()));
  }

  Future<void> _exportTransactions(
    BuildContext context,
    FinanceSnapshot? snapshot,
    String format,
  ) async {
    if (snapshot == null) return;
    final feature = format == 'pdf'
        ? PremiumFeature.pdfExport
        : PremiumFeature.csvExport;
    if (!await requireFeature(context, ref, feature)) return;
    if (!context.mounted) return;
    try {
      final service = ref.read(exportServiceProvider);
      if (format == 'pdf') {
        await service.shareTransactionReportPdf(snapshot);
      } else {
        await service.shareTransactionsCsv(snapshot);
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(userFacingError(error))));
      }
    }
  }

  Future<void> _exportAccountStatement(
    BuildContext context,
    FinanceSnapshot snapshot,
    Account account,
    String format,
  ) async {
    final feature = format == 'pdf'
        ? PremiumFeature.pdfExport
        : PremiumFeature.csvExport;
    if (!await requireFeature(context, ref, feature)) return;
    if (!context.mounted) return;
    try {
      final service = ref.read(exportServiceProvider);
      if (format == 'pdf') {
        await service.shareAccountStatementPdf(snapshot, account);
      } else {
        await service.shareAccountStatementCsv(
          snapshot,
          account.id,
          account.name,
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(userFacingError(error))));
      }
    }
  }

  Future<void> _reconcile(
    BuildContext context,
    FinanceSnapshot snapshot,
    Account account,
  ) async {
    final l10n = AppLocalizations.of(context);
    final actual = TextEditingController(
      text: snapshot.balanceFor(account.id).toStringAsFixed(2),
    );
    ReconciliationDiff? preview;
    await showDialog<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.reconcileTitle(account.name)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.recordedBalance(
                  formatMoney(snapshot.balanceFor(account.id)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: actual,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.actualBalance),
                onChanged: (value) {
                  final parsed = double.tryParse(value);
                  setDialogState(
                    () => preview = parsed == null
                        ? null
                        : computeReconciliationDiff(
                            finance: snapshot,
                            accountId: account.id,
                            actualBalance: parsed,
                          ),
                  );
                },
              ),
              if (preview != null) ...[
                const SizedBox(height: 12),
                _reconcileBanner(preview!, Theme.of(context).brightness, l10n),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                final parsed = double.tryParse(actual.text);
                if (parsed == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.enterValidBalance)),
                  );
                  return;
                }
                try {
                  await ref
                      .read(financeControllerProvider.notifier)
                      .reconcileAccount(
                        accountId: account.id,
                        actualBalance: parsed,
                      );
                  if (dialog.mounted) {
                    Navigator.pop(dialog);
                  }
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(userFacingError(error))),
                    );
                  }
                }
              },
              child: Text(l10n.reconcileAction),
            ),
          ],
        ),
      ),
    );
  }

  /// شريط معاينة التسوية الحيّة: جملة كاملة والمبلغ بارز (bold) داخل
  /// بطاقة ملوّنة — أخضر لمّا الرصيدان متطابقان، أحمر/تحذيري لمّا رح
  /// تُنشأ عملية تصحيحية.
  Widget _reconcileBanner(
    ReconciliationDiff preview,
    Brightness brightness,
    AppLocalizations l10n,
  ) {
    if (preview.isBalanced) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.positiveBgOn(brightness),
          borderRadius: BorderRadius.circular(AppTheme.radiusInput),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 18,
              color: AppTheme.positiveOn(brightness),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.accountAlreadyBalanced,
                style: AppTheme.labelStyle.copyWith(
                  color: AppTheme.positiveOn(brightness),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }
    final isIncome = preview.adjustmentType == FinanceTransactionType.income;
    final amountText = formatMoney(preview.adjustmentAmount);
    final sentence = isIncome
        ? l10n.reconcileIncomePreview(amountText)
        : l10n.reconcileExpensePreview(amountText);
    final color = isIncome
        ? AppTheme.positiveOn(brightness)
        : AppTheme.negativeOn(brightness);
    final bg = isIncome
        ? AppTheme.positiveBgOn(brightness)
        : AppTheme.negativeBgOn(brightness);
    final parts = sentence.split(amountText);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusInput),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTheme.bodyStyle.copyWith(fontSize: 13, color: color),
                children: [
                  if (parts.isNotEmpty) TextSpan(text: parts[0]),
                  TextSpan(
                    text: amountText,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (parts.length > 1) TextSpan(text: parts[1]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.addAccount),
        content: TextField(
          controller: name,
          decoration: InputDecoration(labelText: l10n.accountName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await ref
                    .read(financeControllerProvider.notifier)
                    .addAccount(name: name.text, type: AccountType.cash);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(userFacingError(error))),
                  );
                }
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _addTransaction(
    BuildContext context,
    FinanceSnapshot snapshot,
    bool expense,
  ) async {
    final l10n = AppLocalizations.of(context);
    final amount = TextEditingController();
    final note = TextEditingController();
    final account = snapshot.accounts.first.id;
    final type = expense
        ? FinanceTransactionType.expense
        : FinanceTransactionType.income;
    final defaultCategoryId = expense ? 'other' : 'income';
    var categoryId = defaultCategoryId;
    var suggestedCategoryId = defaultCategoryId;
    final eligibleCategories = snapshot.categories
        .where(
          (item) =>
              item.active &&
              (item.type ==
                      (expense
                          ? FinanceCategoryType.expense
                          : FinanceCategoryType.income) ||
                  item.type == FinanceCategoryType.both),
        )
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                expense ? l10n.addExpense : l10n.addIncome,
                style: AppTheme.sectionStyle.copyWith(fontSize: 20),
              ),
              TextField(
                controller: amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: expense
                    ? TextStyle(
                        color: AppTheme.negativeOn(
                          Theme.of(context).brightness,
                        ),
                        fontWeight: FontWeight.w700,
                      )
                    : null,
                decoration: InputDecoration(labelText: l10n.amount),
              ),
              TextField(
                controller: note,
                decoration: InputDecoration(labelText: l10n.note),
                onChanged: (value) {
                  final suggestion = suggestCategoryFor(
                    note: value,
                    type: type,
                    history: snapshot.transactions,
                  );
                  if (suggestion != null &&
                      eligibleCategories.any((item) => item.id == suggestion)) {
                    setSheetState(() {
                      suggestedCategoryId = suggestion;
                      categoryId = suggestion;
                    });
                  }
                },
              ),
              if (eligibleCategories.isNotEmpty) ...[
                const SizedBox(height: 10),
                Builder(
                  builder: (context) {
                    final brightness = Theme.of(context).brightness;
                    final isSuggested =
                        categoryId == suggestedCategoryId &&
                        suggestedCategoryId != defaultCategoryId;
                    return DropdownButtonFormField<String>(
                      initialValue: categoryId,
                      decoration: InputDecoration(
                        labelText: l10n.category,
                        enabledBorder: isSuggested
                            ? OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusInput,
                                ),
                                borderSide: BorderSide(
                                  color: AppTheme.brassOn(brightness),
                                  width: 1.4,
                                ),
                              )
                            : null,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: defaultCategoryId,
                          child: Text(l10n.noCategory),
                        ),
                        ...eligibleCategories.map(
                          (item) => DropdownMenuItem(
                            value: item.id,
                            child: Text(item.name),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => categoryId = value);
                        }
                      },
                    );
                  },
                ),
                if (categoryId == suggestedCategoryId &&
                    suggestedCategoryId != defaultCategoryId)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.suggestedCategoryHint,
                      style: AppTheme.labelStyle.copyWith(
                        fontSize: 11,
                        color: AppTheme.textMutedOn(
                          Theme.of(context).brightness,
                        ),
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  try {
                    await ref
                        .read(financeControllerProvider.notifier)
                        .addTransaction(
                          amount: double.parse(amount.text),
                          type: type,
                          categoryId: categoryId,
                          accountId: account,
                          note: note.text,
                        );
                    if (sheet.mounted) {
                      Navigator.pop(sheet);
                    }
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.transactionSaveFailed)),
                      );
                    }
                  }
                },
                child: Text(l10n.saveTransaction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
