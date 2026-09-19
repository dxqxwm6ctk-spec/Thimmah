import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/entitlement/feature_gate.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../core/export/export_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(financeControllerProvider);
    return AppPage(
      title: l10n.money,
      subtitle: l10n.moneySubtitle,
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.ios_share_outlined),
          tooltip: l10n.exportTransactions,
          onSelected: (value) => _exportTransactions(context, state.valueOrNull, value),
          itemBuilder: (context) => [
            PopupMenuItem(value: 'pdf', child: Text(l10n.exportPdf)),
            PopupMenuItem(value: 'csv', child: Text(l10n.exportCsv)),
          ],
        ),
      ],
      child: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (e, _) => Center(child: Text(userFacingError(e))), data: (snapshot) => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l10n.totalBalance), Text(formatMoney(snapshot.totalBalance), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.navy))]))),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: TextButton.icon(onPressed: () => context.push('/people'), icon: const Icon(Icons.people_alt_outlined), label: Text(l10n.manageDebtsAndPeople))),
        TextButton.icon(onPressed: () => context.push('/categories'), icon: const Icon(Icons.category_outlined), label: Text(l10n.categories)),
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        TextButton.icon(onPressed: () => context.push('/templates'), icon: const Icon(Icons.bolt_outlined), label: Text(l10n.templates)),
        TextButton.icon(onPressed: () => context.push('/recurring'), icon: const Icon(Icons.repeat_rounded), label: Text(l10n.recurringTransactions)),
      ]),
      SegmentedButton<int>(segments: [ButtonSegment(value: 0, label: Text(l10n.expensesTab)), ButtonSegment(value: 1, label: Text(l10n.incomeTab)), ButtonSegment(value: 2, label: Text(l10n.accountsTab))], selected: {tab}, onSelectionChanged: (value) => setState(() => tab = value.first)),
      const SizedBox(height: 16),
      if (tab < 2) ...[
        FilledButton.icon(onPressed: snapshot.accounts.isEmpty ? () => _addAccount(context) : () => _addTransaction(context, snapshot, tab == 0), icon: const Icon(Icons.add), label: Text(tab == 0 ? l10n.addExpense : l10n.addIncome)),
        if (_templatesFor(snapshot, tab == 0).isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: _templatesFor(snapshot, tab == 0).map((template) => ActionChip(
            avatar: const Icon(Icons.bolt_outlined, size: 16),
            label: Text('${template.name} • ${formatMoney(template.amount)}'),
            onPressed: () => _useTemplate(context, template),
          )).toList()),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: TextField(decoration: InputDecoration(hintText: l10n.searchByNote, prefixIcon: const Icon(Icons.search), isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), onChanged: (value) => setState(() => query = value))),
          const SizedBox(width: 8),
          PopupMenuButton<TransactionSort>(
            icon: const Icon(Icons.sort_rounded),
            tooltip: l10n.sort,
            initialValue: sort,
            onSelected: (value) => setState(() => sort = value),
            itemBuilder: (context) => [
              PopupMenuItem(value: TransactionSort.dateDesc, child: Text(l10n.sortNewestFirst)),
              PopupMenuItem(value: TransactionSort.dateAsc, child: Text(l10n.sortOldestFirst)),
              PopupMenuItem(value: TransactionSort.amountDesc, child: Text(l10n.sortAmountDesc)),
              PopupMenuItem(value: TransactionSort.amountAsc, child: Text(l10n.sortAmountAsc)),
            ],
          ),
        ]),
        const SizedBox(height: 12),
        ..._filteredTransactions(snapshot, tab == 0 ? FinanceTransactionType.expense : FinanceTransactionType.income).map((item) => ListTile(leading: CircleAvatar(backgroundColor: tab == 0 ? AppTheme.coral.withValues(alpha: .12) : AppTheme.mint.withValues(alpha: .12), child: Icon(tab == 0 ? Icons.arrow_upward : Icons.arrow_downward, color: tab == 0 ? AppTheme.coral : AppTheme.mint)), title: Text(item.note.isEmpty ? (tab == 0 ? l10n.expenseFallbackLabel : l10n.incomeFallbackLabel) : item.note), subtitle: Text(formatDate(item.date)), trailing: Text(formatMoney(item.amount), style: TextStyle(color: tab == 0 ? AppTheme.coral : AppTheme.mint, fontWeight: FontWeight.bold)))),
        if (_filteredTransactions(snapshot, tab == 0 ? FinanceTransactionType.expense : FinanceTransactionType.income).isEmpty) Padding(padding: const EdgeInsets.all(30), child: Center(child: Text(l10n.noMatchingTransactions))),
      ] else ...[
        FilledButton.icon(onPressed: () => _addAccount(context), icon: const Icon(Icons.add), label: Text(l10n.addAccount)),
        const SizedBox(height: 12),
        ...snapshot.accounts.map((account) => ListTile(
          leading: const Icon(Icons.account_balance_wallet_outlined),
          title: Text(account.name),
          subtitle: Text(account.type.name),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(formatMoney(snapshot.balanceFor(account.id), signed: true), style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.fact_check_outlined), onPressed: () => _reconcile(context, snapshot, account), tooltip: l10n.reconcileAccount),
            PopupMenuButton<String>(
              icon: const Icon(Icons.ios_share_outlined),
              tooltip: l10n.exportAccountStatement,
              onSelected: (value) => _exportAccountStatement(context, snapshot, account, value),
              itemBuilder: (context) => [
                PopupMenuItem(value: 'pdf', child: Text(l10n.exportPdf)),
                PopupMenuItem(value: 'csv', child: Text(l10n.exportCsv)),
              ],
            ),
          ]),
        )),
        if (snapshot.accounts.isEmpty) Padding(padding: const EdgeInsets.all(30), child: Center(child: Text(l10n.addFirstAccount))),
      ],
    ])));
  }

  List<FinanceTransaction> _filteredTransactions(FinanceSnapshot snapshot, FinanceTransactionType type) => filterTransactions(snapshot.transactions, query: query, type: type, sort: sort);
  List<TransactionTemplate> _templatesFor(FinanceSnapshot snapshot, bool expense) => snapshot.templates.where((item) => item.type == (expense ? FinanceTransactionType.expense : FinanceTransactionType.income)).toList();

  Future<void> _useTemplate(BuildContext context, TransactionTemplate template) async {
    try {
      await ref.read(financeControllerProvider.notifier).addTransactionFromTemplate(template);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).templateAdded(template.name))));
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }

  Future<void> _exportTransactions(BuildContext context, FinanceSnapshot? snapshot, String format) async {
    if (snapshot == null) return;
    final feature = format == 'pdf' ? PremiumFeature.pdfExport : PremiumFeature.csvExport;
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
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }

  Future<void> _exportAccountStatement(BuildContext context, FinanceSnapshot snapshot, Account account, String format) async {
    final feature = format == 'pdf' ? PremiumFeature.pdfExport : PremiumFeature.csvExport;
    if (!await requireFeature(context, ref, feature)) return;
    if (!context.mounted) return;
    try {
      final service = ref.read(exportServiceProvider);
      if (format == 'pdf') {
        await service.shareAccountStatementPdf(snapshot, account);
      } else {
        await service.shareAccountStatementCsv(snapshot, account.id, account.name);
      }
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }

  Future<void> _reconcile(BuildContext context, FinanceSnapshot snapshot, Account account) async {
    final l10n = AppLocalizations.of(context);
    final actual = TextEditingController(text: snapshot.balanceFor(account.id).toStringAsFixed(2));
    ReconciliationDiff? preview;
    await showDialog<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.reconcileTitle(account.name)),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.recordedBalance(formatMoney(snapshot.balanceFor(account.id)))),
            const SizedBox(height: 12),
            TextField(
              controller: actual,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.actualBalance),
              onChanged: (value) {
                final parsed = double.tryParse(value);
                setDialogState(() => preview = parsed == null ? null : computeReconciliationDiff(finance: snapshot, accountId: account.id, actualBalance: parsed));
              },
            ),
            if (preview != null) ...[
              const SizedBox(height: 12),
              if (preview!.isBalanced)
                Text(l10n.accountAlreadyBalanced, style: const TextStyle(color: Colors.grey))
              else
                Text(
                  preview!.adjustmentType == FinanceTransactionType.income
                      ? l10n.reconcileIncomePreview(formatMoney(preview!.adjustmentAmount))
                      : l10n.reconcileExpensePreview(formatMoney(preview!.adjustmentAmount)),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
            ],
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: Text(l10n.cancel)),
            FilledButton(
              onPressed: () async {
                final parsed = double.tryParse(actual.text);
                if (parsed == null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.enterValidBalance)));
                  return;
                }
                try {
                  await ref.read(financeControllerProvider.notifier).reconcileAccount(accountId: account.id, actualBalance: parsed);
                  if (dialog.mounted) Navigator.pop(dialog);
                } catch (error) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
                }
              },
              child: Text(l10n.reconcileAction),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    await showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(title: Text(l10n.addAccount), content: TextField(controller: name, decoration: InputDecoration(labelText: l10n.accountName)), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel)), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addAccount(name: name.text, type: AccountType.cash); if (dialogContext.mounted) Navigator.pop(dialogContext); } catch (error) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error)))); } }, child: Text(l10n.save))]));
  }

  Future<void> _addTransaction(BuildContext context, FinanceSnapshot snapshot, bool expense) async {
    final l10n = AppLocalizations.of(context);
    final amount = TextEditingController();
    final note = TextEditingController();
    final account = snapshot.accounts.first.id;
    final type = expense ? FinanceTransactionType.expense : FinanceTransactionType.income;
    final defaultCategoryId = expense ? 'other' : 'income';
    var categoryId = defaultCategoryId;
    var suggestedCategoryId = defaultCategoryId;
    final eligibleCategories = snapshot.categories.where((item) => item.active && (item.type == (expense ? FinanceCategoryType.expense : FinanceCategoryType.income) || item.type == FinanceCategoryType.both)).toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(expense ? l10n.addExpense : l10n.addIncome, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            TextField(controller: amount, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l10n.amount)),
            TextField(
              controller: note,
              decoration: InputDecoration(labelText: l10n.note),
              onChanged: (value) {
                final suggestion = suggestCategoryFor(note: value, type: type, history: snapshot.transactions);
                if (suggestion != null && eligibleCategories.any((item) => item.id == suggestion)) {
                  setSheetState(() { suggestedCategoryId = suggestion; categoryId = suggestion; });
                }
              },
            ),
            if (eligibleCategories.isNotEmpty) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: categoryId,
                decoration: InputDecoration(labelText: l10n.category),
                items: [
                  DropdownMenuItem(value: defaultCategoryId, child: Text(l10n.noCategory)),
                  ...eligibleCategories.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))),
                ],
                onChanged: (value) { if (value != null) setSheetState(() => categoryId = value); },
              ),
              if (categoryId == suggestedCategoryId && suggestedCategoryId != defaultCategoryId)
                Padding(padding: const EdgeInsets.only(top: 4), child: Text(l10n.suggestedCategoryHint, style: TextStyle(fontSize: 11, color: Colors.grey.shade600))),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                try {
                  await ref.read(financeControllerProvider.notifier).addTransaction(amount: double.parse(amount.text), type: type, categoryId: categoryId, accountId: account, note: note.text);
                  if (sheet.mounted) Navigator.pop(sheet);
                } catch (_) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.transactionSaveFailed)));
                }
              },
              child: Text(l10n.saveTransaction),
            ),
          ]),
        ),
      ),
    );
  }
}
