import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/finance_models.dart';
import 'finance_controller.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});
  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeControllerProvider);
    return AppPage(title: 'الخطط', subtitle: 'خطط لالتزاماتك وأهدافك', child: state.when(loading: () => const Center(child: CircularProgressIndicator()), error: (_, _) => const Center(child: Text('تعذر تحميل الخطط')), data: (snapshot) => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
      SegmentedButton<int>(segments: const [ButtonSegment(value: 0, label: Text('الفواتير')), ButtonSegment(value: 1, label: Text('الاشتراكات')), ButtonSegment(value: 2, label: Text('الميزانيات')), ButtonSegment(value: 3, label: Text('الأهداف'))], selected: {tab}, onSelectionChanged: (value) => setState(() => tab = value.first)),
      const SizedBox(height: 16),
      if (tab == 0) ...[_addButton('إضافة فاتورة', () => _addBill(snapshot)), ...snapshot.bills.map((bill) => ListTile(leading: const Icon(Icons.receipt_long_outlined), title: Text(bill.name), subtitle: Text('موعد التسديد: ${formatDate(bill.dueDate)}'), trailing: Text(formatMoney(bill.amount), style: const TextStyle(fontWeight: FontWeight.bold))))],
      if (tab == 1) ...[_addButton('إضافة اشتراك', () => _addSubscription(snapshot)), ...snapshot.subscriptions.map((item) => ListTile(leading: const Icon(Icons.autorenew_rounded), title: Text(item.name), subtitle: Text('القادم: ${formatDate(item.nextPayment)}'), trailing: Text(formatMoney(item.monthlyCost), style: const TextStyle(fontWeight: FontWeight.bold))) )],
      if (tab == 2) ...[Text('مصروفات هذا الشهر: ${formatMoney(snapshot.currentMonthExpenses)}'), const SizedBox(height: 12), ...snapshot.budgets.map((budget) => ListTile(leading: const Icon(Icons.pie_chart_outline), title: Text(budget.categoryId), subtitle: Text('الميزانية الشهرية'), trailing: Text(formatMoney(budget.amount))) )],
      if (tab == 3) ...[_addButton('إضافة هدف', () => _addGoal()), ...snapshot.goals.map((goal) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(goal.name, style: const TextStyle(fontWeight: FontWeight.bold)), Text('${(goal.progress * 100).round()}%')]), const SizedBox(height: 8), LinearProgressIndicator(value: goal.progress), const SizedBox(height: 8), Text('المتبقي: ${formatMoney(goal.remaining)}')]))) )],
    ])));
  }
  Widget _addButton(String text, VoidCallback onTap) => FilledButton.icon(onPressed: onTap, icon: const Icon(Icons.add), label: Text(text));
  Future<void> _addBill(FinanceSnapshot snapshot) async { if (snapshot.accounts.isEmpty) { _message('أضف حساباً أولاً'); return; } final name = TextEditingController(); final amount = TextEditingController(); await showDialog<void>(context: context, builder: (dialog) => AlertDialog(title: const Text('إضافة فاتورة'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')), TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ'))]), actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addBill(name: name.text, amount: double.parse(amount.text), dueDate: DateTime.now().add(const Duration(days: 7)), accountId: snapshot.accounts.first.id); if (dialog.mounted) Navigator.pop(dialog); } catch (_) { _message('تعذر حفظ الفاتورة'); } }, child: const Text('حفظ'))])); }
  Future<void> _addSubscription(FinanceSnapshot snapshot) async { if (snapshot.accounts.isEmpty) { _message('أضف حساباً أولاً'); return; } final name = TextEditingController(); final amount = TextEditingController(); await showDialog<void>(context: context, builder: (dialog) => AlertDialog(title: const Text('إضافة اشتراك'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')), TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ الشهري'))]), actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addSubscription(name: name.text, amount: double.parse(amount.text), nextPayment: DateTime.now().add(const Duration(days: 30)), accountId: snapshot.accounts.first.id); if (dialog.mounted) Navigator.pop(dialog); } catch (_) { _message('تعذر حفظ الاشتراك'); } }, child: const Text('حفظ'))])); }
  Future<void> _addGoal() async { final name = TextEditingController(); final amount = TextEditingController(); await showDialog<void>(context: context, builder: (dialog) => AlertDialog(title: const Text('إضافة هدف'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')), TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ المستهدف'))]), actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')), FilledButton(onPressed: () async { try { await ref.read(financeControllerProvider.notifier).addGoal(name: name.text, target: double.parse(amount.text), deadline: DateTime.now().add(const Duration(days: 365))); if (dialog.mounted) Navigator.pop(dialog); } catch (_) { _message('تعذر حفظ الهدف'); } }, child: const Text('حفظ'))])); }
  void _message(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
}
