import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/entitlement/feature_gate.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../core/export/export_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../receipts/presentation/receipt_capture_screen.dart';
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
    return AppPage(
      title: l10n.money,
      subtitle: l10n.moneySubtitle,
      actions: [
        IconButton(
          icon: const Icon(Icons.folder_open_outlined),
          tooltip: l10n.receiptArchive,
          onPressed: () => context.push('/receipts/archive'),
        ),
        IconButton(
          icon: const Icon(Icons.photo_camera_outlined),
          tooltip: l10n.captureReceipt,
          onPressed: () => _openReceiptCapture(context),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.ios_share_outlined),
          tooltip: l10n.exportTransactions,
          onSelected: (value) =>
              _exportTransactions(context, state.valueOrNull, value),
          itemBuilder: (context) => [
            PopupMenuItem(value: 'pdf', child: Text(l10n.exportPdf)),
            PopupMenuItem(value: 'csv', child: Text(l10n.exportCsv)),
          ],
        ),
      ],
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(userFacingError(e))),
        data: (snapshot) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppTheme.heroSurfaceOn(brightness),
                borderRadius: BorderRadius.circular(AppTheme.radiusHero),
                boxShadow: AppTheme.cardShadowOn(brightness),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.totalBalance,
                    style: AppTheme.labelStyle.copyWith(
                      color: AppTheme.heroMutedOn(brightness),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatMoney(snapshot.totalBalance),
                    style: AppTheme.figureStyle.copyWith(
                      color: AppTheme.heroOnSurfaceOn(brightness),
                      fontSize: 32,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => context.push('/people'),
                    icon: const Icon(Icons.people_alt_outlined),
                    label: Text(l10n.manageDebtsAndPeople),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => context.push('/categories'),
                  icon: const Icon(Icons.category_outlined),
                  label: Text(l10n.categories),
                ),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 4,
              children: [
                // الإيجارات تدخل من صف الاختصارات الموجود — رقاقة واحدة
                // جديدة، لا تبويب جديد (T11).
                TextButton.icon(
                  onPressed: () => context.push('/rent'),
                  style: TextButton.styleFrom(
                    backgroundColor: AppTheme.proBgOn(brightness),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.home_work_outlined),
                  label: Text(l10n.rentTitle),
                ),
                // المساحات المشتركة — نفس فكرة رقاقة الإيجارات (8a).
                TextButton.icon(
                  onPressed: () => context.push('/spaces'),
                  style: TextButton.styleFrom(
                    backgroundColor: AppTheme.neutralBgOn(brightness),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.groups_outlined),
                  label: const Text('المساحات'),
                ),
                TextButton.icon(
                  onPressed: () => context.push('/templates'),
                  icon: const Icon(Icons.bolt_outlined),
                  label: Text(l10n.templates),
                ),
                TextButton.icon(
                  onPressed: () => context.push('/recurring'),
                  icon: const Icon(Icons.repeat_rounded),
                  label: Text(l10n.recurringTransactions),
                ),
              ],
            ),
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
              FilledButton.icon(
                onPressed: snapshot.accounts.isEmpty
                    ? () => _addAccount(context)
                    : () => _addTransaction(context, snapshot, tab == 0),
                icon: const Icon(Icons.add),
                label: Text(tab == 0 ? l10n.addExpense : l10n.addIncome),
              ),
              if (_templatesFor(snapshot, tab == 0).isNotEmpty) ...[
                const SizedBox(height: 12),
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
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: l10n.searchByNote,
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
              ..._filteredTransactions(
                snapshot,
                tab == 0
                    ? FinanceTransactionType.expense
                    : FinanceTransactionType.income,
              ).map(
                (item) => ListTile(
                  // حركة إيجار: النقر يفتح عقدها، والوسم يسمّي الشهر اللي تغطيه.
                  onTap: () {
                    final rent = rentLinks[item.id];
                    if (rent != null) {
                      context.push('/rent/${rent.contract.id}');
                      return;
                    }
                    final space = spaceLinks[item.id];
                    context.push(space == null ? '/money/${item.id}' : '/spaces/${space.space.id}/expense/${space.expense.id}');
                  },
                  leading: CircleAvatar(
                    backgroundColor: tab == 0
                        ? AppTheme.negativeBgOn(brightness)
                        : AppTheme.positiveBgOn(brightness),
                    child: Icon(
                      tab == 0 ? Icons.arrow_upward : Icons.arrow_downward,
                      color: tab == 0
                          ? AppTheme.negativeOn(brightness)
                          : AppTheme.positiveOn(brightness),
                    ),
                  ),
                  title: Text(
                    item.note.isEmpty
                        ? (tab == 0
                              ? l10n.expenseFallbackLabel
                              : l10n.incomeFallbackLabel)
                        : item.note,
                    style: AppTheme.bodyStyle.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: rentLinks[item.id] == null && spaceLinks[item.id] == null
                      ? Text(
                          formatDate(item.date),
                          style: AppTheme.labelStyle.copyWith(
                            color: AppTheme.textMutedOn(brightness),
                          ),
                        )
      : Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: rentLinks[item.id] != null ? AppTheme.proBgOn(brightness) : AppTheme.neutralBgOn(brightness),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                rentLinks[item.id] != null
                                    ? l10n.rentTag(rentMonthShort(rentLinks[item.id]!.payment.period))
                                    : spaceLinks[item.id]!.space.name,
                                style: AppTheme.labelStyle.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: rentLinks[item.id] != null ? AppTheme.brassOn(brightness) : AppTheme.neutralOn(brightness),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                formatDate(item.date),
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.labelStyle.copyWith(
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
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (_filteredTransactions(
                snapshot,
                tab == 0
                    ? FinanceTransactionType.expense
                    : FinanceTransactionType.income,
              ).isEmpty)
                Padding(
                  padding: const EdgeInsets.all(30),
                  child: Center(child: Text(l10n.noMatchingTransactions)),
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
