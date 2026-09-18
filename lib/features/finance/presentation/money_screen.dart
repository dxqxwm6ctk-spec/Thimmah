import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../core/export/export_service.dart';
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
    final state = ref.watch(financeControllerProvider);
    return AppPage(
      title: 'المال',
      subtitle: 'كل أموالك في مكان واحد',
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.ios_share_outlined),
          tooltip: 'تصدير العمليات',
          onSelected: (value) => _exportTransactions(context, state.valueOrNull, value),
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'pdf', child: Text('تصدير PDF')),
            PopupMenuItem(value: 'csv', child: Text('تصدير CSV')),
          ],
        ),
      ],
      child: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (e, _) => Center(child: Text(userFacingError(e))), data: (snapshot) => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('الرصيد الكلي'), Text(formatMoney(snapshot.totalBalance), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.navy))]))),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: TextButton.icon(onPressed: () => context.push('/people'), icon: const Icon(Icons.people_alt_outlined), label: const Text('إدارة الديون والأشخاص'))),
        TextButton.icon(onPressed: () => context.push('/categories'), icon: const Icon(Icons.category_outlined), label: const Text('التصنيفات')),
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        TextButton.icon(onPressed: () => context.push('/templates'), icon: const Icon(Icons.bolt_outlined), label: const Text('القوالب')),
        TextButton.icon(onPressed: () => context.push('/recurring'), icon: const Icon(Icons.repeat_rounded), label: const Text('المتكررة')),
      ]),
      SegmentedButton<int>(segments: const [ButtonSegment(value: 0, label: Text('المصروفات')), ButtonSegment(value: 1, label: Text('الدخل')), ButtonSegment(value: 2, label: Text('الحسابات'))], selected: {tab}, onSelectionChanged: (value) => setState(() => tab = value.first)),
      const SizedBox(height: 16),
      if (tab < 2) ...[
        FilledButton.icon(onPressed: snapshot.accounts.isEmpty ? () => _addAccount(context) : () => _addTransaction(context, snapshot, tab == 0), icon: const Icon(Icons.add), label: Text(tab == 0 ? 'إضافة مصروف' : 'إضافة دخل')),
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
          Expanded(child: TextField(decoration: InputDecoration(hintText: 'ابحث بالملاحظة...', prefixIcon: const Icon(Icons.search), isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), onChanged: (value) => setState(() => query = value))),
          const SizedBox(width: 8),
          PopupMenuButton<TransactionSort>(
            icon: const Icon(Icons.sort_rounded),
            tooltip: 'ترتيب',
            initialValue: sort,
            onSelected: (value) => setState(() => sort = value),
            itemBuilder: (context) => const [
              PopupMenuItem(value: TransactionSort.dateDesc, child: Text('الأحدث أولاً')),
              PopupMenuItem(value: TransactionSort.dateAsc, child: Text('الأقدم أولاً')),
              PopupMenuItem(value: TransactionSort.amountDesc, child: Text('الأعلى مبلغاً')),
              PopupMenuItem(value: TransactionSort.amountAsc, child: Text('الأقل مبلغاً')),
            ],
          ),
        ]),
        const SizedBox(height: 12),
        ..._filteredTransactions(snapshot, tab == 0 ? FinanceTransactionType.expense : FinanceTransactionType.income).map((item) => ListTile(leading: CircleAvatar(backgroundColor: tab == 0 ? AppTheme.coral.withValues(alpha: .12) : AppTheme.mint.withValues(alpha: .12), child: Icon(tab == 0 ? Icons.arrow_upward : Icons.arrow_downward, color: tab == 0 ? AppTheme.coral : AppTheme.mint)), title: Text(item.note.isEmpty ? (tab == 0 ? 'مصروف' : 'دخل') : item.note), subtitle: Text(formatDate(item.date)), trailing: Text(formatMoney(item.amount), style: TextStyle(color: tab == 0 ? AppTheme.coral : AppTheme.mint, fontWeight: FontWeight.bold)))),
        if (_filteredTransactions(snapshot, tab == 0 ? FinanceTransactionType.expense : FinanceTransactionType.income).isEmpty) const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('لا توجد عمليات مطابقة'))),
      ] else ...[
        FilledButton.icon(onPressed: () => _addAccount(context), icon: const Icon(Icons.add), label: const Text('إضافة حساب')),
        const SizedBox(height: 12),
        ...snapshot.accounts.map((account) => ListTile(
          leading: const Icon(Icons.account_balance_wallet_outlined),
          title: Text(account.name),
          subtitle: Text(account.type.name),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(formatMoney(snapshot.balanceFor(account.id), signed: true), style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.fact_check_outlined), onPressed: () => _reconcile(context, snapshot, account), tooltip: 'تسوية الحساب'),
            PopupMenuButton<String>(
              icon: const Icon(Icons.ios_share_outlined),
              tooltip: 'تصدير كشف الحساب',
              onSelected: (value) => _exportAccountStatement(context, snapshot, account, value),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'pdf', child: Text('تصدير PDF')),
                PopupMenuItem(value: 'csv', child: Text('تصدير CSV')),
              ],
            ),
          ]),
        )),
        if (snapshot.accounts.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('أضف حسابك الأول'))),
      ],
    ])));
  }

  List<FinanceTransaction> _filteredTransactions(FinanceSnapshot snapshot, FinanceTransactionType type) => filterTransactions(snapshot.transactions, query: query, type: type, sort: sort);
  List<TransactionTemplate> _templatesFor(FinanceSnapshot snapshot, bool expense) => snapshot.templates.where((item) => item.type == (expense ? FinanceTransactionType.expense : FinanceTransactionType.income)).toList();

  Future<void> _useTemplate(BuildContext context, TransactionTemplate template) async {
    try {
      await ref.read(financeControllerProvider.notifier).addTransactionFromTemplate(template);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('أُضيفت ${template.name}')));
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }

  Future<void> _exportTransactions(BuildContext context, FinanceSnapshot? snapshot, String format) async {
    if (snapshot == null) return;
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
    final actual = TextEditingController(text: snapshot.balanceFor(account.id).toStringAsFixed(2));
    ReconciliationDiff? preview;
    await showDialog<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('تسوية ${account.name}'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('الرصيد المسجَّل: ${formatMoney(snapshot.balanceFor(account.id))}'),
            const SizedBox(height: 12),
            TextField(
              controller: actual,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'الرصيد الفعلي'),
              onChanged: (value) {
                final parsed = double.tryParse(value);
                setDialogState(() => preview = parsed == null ? null : computeReconciliationDiff(finance: snapshot, accountId: account.id, actualBalance: parsed));
              },
            ),
            if (preview != null) ...[
              const SizedBox(height: 12),
              if (preview!.isBalanced)
                const Text('الحساب متوازن أصلاً — لا حاجة لتسوية.', style: TextStyle(color: Colors.grey))
              else
                Text(
                  preview!.adjustmentType == FinanceTransactionType.income
                      ? 'رح تُنشأ عملية دخل تصحيحية بقيمة ${formatMoney(preview!.adjustmentAmount)}'
                      : 'رح تُنشأ عملية مصروف تصحيحية بقيمة ${formatMoney(preview!.adjustmentAmount)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
            ],
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                final parsed = double.tryParse(actual.text);
                if (parsed == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخل رصيداً صالحاً')));
                  return;
                }
                try {
                  await ref.read(financeControllerProvider.notifier).reconcileAccount(accountId: account.id, actualBalance: parsed);
                  if (dialog.mounted) Navigator.pop(dialog);
                } catch (error) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
                }
              },
              child: const Text('تسوية'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addAccount(BuildContext context) async {
    final name = TextEditingController();
    await showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(title: const Text('إضافة حساب'), content: TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم الحساب')), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addAccount(name: name.text, type: AccountType.cash); if (dialogContext.mounted) Navigator.pop(dialogContext); } catch (error) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error)))); } }, child: const Text('حفظ'))]));
  }

  Future<void> _addTransaction(BuildContext context, FinanceSnapshot snapshot, bool expense) async {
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
            Text(expense ? 'إضافة مصروف' : 'إضافة دخل', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ')),
            TextField(
              controller: note,
              decoration: const InputDecoration(labelText: 'الملاحظة'),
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
                decoration: const InputDecoration(labelText: 'التصنيف'),
                items: [
                  DropdownMenuItem(value: defaultCategoryId, child: const Text('بلا تصنيف')),
                  ...eligibleCategories.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))),
                ],
                onChanged: (value) { if (value != null) setSheetState(() => categoryId = value); },
              ),
              if (categoryId == suggestedCategoryId && suggestedCategoryId != defaultCategoryId)
                Padding(padding: const EdgeInsets.only(top: 4), child: Text('مقترح بناءً على عمليات سابقة بنفس الملاحظة', style: TextStyle(fontSize: 11, color: Colors.grey.shade600))),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                try {
                  await ref.read(financeControllerProvider.notifier).addTransaction(amount: double.parse(amount.text), type: type, categoryId: categoryId, accountId: account, note: note.text);
                  if (sheet.mounted) Navigator.pop(sheet);
                } catch (_) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر حفظ العملية')));
                }
              },
              child: const Text('حفظ العملية'),
            ),
          ]),
        ),
      ),
    );
  }
}
