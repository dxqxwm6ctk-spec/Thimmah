import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/finance_models.dart';
import 'finance_controller.dart';

class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});
  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeControllerProvider);
    return AppPage(title: 'المال', subtitle: 'كل أموالك في مكان واحد', child: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (e, _) => Center(child: Text('تعذر تحميل البيانات')), data: (snapshot) => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('الرصيد الكلي'), Text(formatMoney(snapshot.totalBalance), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.navy))]))),
      const SizedBox(height: 16),
      TextButton.icon(onPressed: () => context.push('/people'), icon: const Icon(Icons.people_alt_outlined), label: const Text('إدارة الديون والأشخاص')),
      SegmentedButton<int>(segments: const [ButtonSegment(value: 0, label: Text('المصروفات')), ButtonSegment(value: 1, label: Text('الدخل')), ButtonSegment(value: 2, label: Text('الحسابات'))], selected: {tab}, onSelectionChanged: (value) => setState(() => tab = value.first)),
      const SizedBox(height: 16),
      if (tab < 2) ...[
        FilledButton.icon(onPressed: snapshot.accounts.isEmpty ? () => _addAccount(context) : () => _addTransaction(context, snapshot, tab == 0), icon: const Icon(Icons.add), label: Text(tab == 0 ? 'إضافة مصروف' : 'إضافة دخل')),
        const SizedBox(height: 12),
        ...snapshot.transactions.where((item) => tab == 0 ? item.type == FinanceTransactionType.expense : item.type == FinanceTransactionType.income).map((item) => ListTile(leading: CircleAvatar(backgroundColor: tab == 0 ? AppTheme.coral.withValues(alpha: .12) : AppTheme.mint.withValues(alpha: .12), child: Icon(tab == 0 ? Icons.arrow_upward : Icons.arrow_downward, color: tab == 0 ? AppTheme.coral : AppTheme.mint)), title: Text(item.note.isEmpty ? (tab == 0 ? 'مصروف' : 'دخل') : item.note), subtitle: Text(formatDate(item.date)), trailing: Text(formatMoney(item.amount), style: TextStyle(color: tab == 0 ? AppTheme.coral : AppTheme.mint, fontWeight: FontWeight.bold)))),
        if (snapshot.transactions.where((item) => tab == 0 ? item.type == FinanceTransactionType.expense : item.type == FinanceTransactionType.income).isEmpty) const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('لا توجد عمليات بعد'))),
      ] else ...[
        FilledButton.icon(onPressed: () => _addAccount(context), icon: const Icon(Icons.add), label: const Text('إضافة حساب')),
        const SizedBox(height: 12),
        ...snapshot.accounts.map((account) => ListTile(leading: const Icon(Icons.account_balance_wallet_outlined), title: Text(account.name), subtitle: Text(account.type.name), trailing: Text(formatMoney(snapshot.balanceFor(account.id), signed: true), style: const TextStyle(fontWeight: FontWeight.bold))),),
        if (snapshot.accounts.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('أضف حسابك الأول'))),
      ],
    ])));
  }

  Future<void> _addAccount(BuildContext context) async {
    final name = TextEditingController();
    await showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(title: const Text('إضافة حساب'), content: TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم الحساب')), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addAccount(name: name.text, type: AccountType.cash); if (dialogContext.mounted) Navigator.pop(dialogContext); } catch (error) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error)))); } }, child: const Text('حفظ'))]));
  }

  Future<void> _addTransaction(BuildContext context, FinanceSnapshot snapshot, bool expense) async {
    final amount = TextEditingController(); final note = TextEditingController();
    final account = snapshot.accounts.first.id;
    await showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (sheet) => Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(expense ? 'إضافة مصروف' : 'إضافة دخل', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ')), TextField(controller: note, decoration: const InputDecoration(labelText: 'الملاحظة')), const SizedBox(height: 16), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addTransaction(amount: double.parse(amount.text), type: expense ? FinanceTransactionType.expense : FinanceTransactionType.income, categoryId: expense ? 'other' : 'income', accountId: account, note: note.text); if (sheet.mounted) Navigator.pop(sheet); } catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر حفظ العملية'))); } }, child: const Text('حفظ العملية'))])));
  }
}
