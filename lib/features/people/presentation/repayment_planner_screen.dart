import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/entitlement/feature_gate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/debt_repayment_planner.dart';
import '../domain/person.dart';
import 'people_controller.dart';

class RepaymentPlannerScreen extends ConsumerStatefulWidget {
  const RepaymentPlannerScreen({super.key});
  @override
  ConsumerState<RepaymentPlannerScreen> createState() => _RepaymentPlannerScreenState();
}

class _RepaymentPlannerScreenState extends ConsumerState<RepaymentPlannerScreen> {
  final _budgetController = TextEditingController();
  RepaymentStrategy strategy = RepaymentStrategy.smallestFirst;
  RepaymentPlan? plan;
  String? error;

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final people = ref.watch(peopleControllerProvider).valueOrNull ?? const [];
    final debts = people.where((person) => person.balance < -0.01).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('خطة سداد الديون')),
      body: FeatureGate(
        feature: PremiumFeature.debtPlanner,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 40), children: [
        const Card(child: Padding(padding: EdgeInsets.all(16), child: Text(
          'هذه خطة تقديرية فقط لمساعدتك على التنظيم — مبنية على افتراض إنك رح تدفع نفس المبلغ الشهري بلا انقطاع وبلا ديون جديدة. النتيجة الفعلية بتختلف حسب ظروفك.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ))),
        const SizedBox(height: 16),
        if (debts.isEmpty)
          const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('لا توجد ديون عليك حالياً — لا حاجة لخطة سداد.')))
        else ...[
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('إعداد الخطة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: _budgetController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الدفعة الشهرية المتاحة')),
            const SizedBox(height: 16),
            const Text('الاستراتيجية', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SegmentedButton<RepaymentStrategy>(
              segments: const [
                ButtonSegment(value: RepaymentStrategy.smallestFirst, label: Text('الأصغر أولاً')),
                ButtonSegment(value: RepaymentStrategy.largestFirst, label: Text('الأكبر أولاً')),
              ],
              selected: {strategy},
              onSelectionChanged: (value) => setState(() => strategy = value.first),
            ),
            const SizedBox(height: 8),
            Text(
              strategy == RepaymentStrategy.smallestFirst
                  ? 'تسدّد أصغر دَين أولاً حتى ينتهي، ثم تنتقل للي بعده — يعطيك تصفيات سريعة تحافظ على حماسك.'
                  : 'تسدّد أكبر دَين أولاً — يقلّل عدد الأشهر اللي عندك فيها أكثر من دَين مفتوح بنفس الوقت.',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => _buildPlan(debts), child: const Text('احسب الخطة')),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: const TextStyle(color: AppTheme.coral))),
          ]))),
          if (plan != null) ...[
            const SizedBox(height: 16),
            _summaryCard(plan!),
            const SizedBox(height: 16),
            _orderCard(plan!),
            const SizedBox(height: 16),
            _scheduleCard(plan!),
          ],
        ],
        ]),
      ),
    );
  }

  void _buildPlan(List<Person> debts) {
    final budget = double.tryParse(_budgetController.text);
    if (budget == null || budget <= 0) {
      setState(() { error = 'أدخل دفعة شهرية أكبر من صفر'; plan = null; });
      return;
    }
    setState(() {
      error = null;
      plan = buildRepaymentPlan(people: debts, strategy: strategy, monthlyBudget: budget);
    });
  }

  Widget _summaryCard(RepaymentPlan plan) => Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('ملخّص الخطة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    const SizedBox(height: 16),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      _stat('إجمالي الدَين', formatMoney(plan.totalDebt)),
      _stat('عدد الأشهر المتوقّع', '${plan.monthsToPayoff}'),
    ]),
  ])));

  Widget _stat(String label, String value) => Column(children: [
    Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
  ]);

  Widget _orderCard(RepaymentPlan plan) => Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('ترتيب السداد', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    ...plan.order.asMap().entries.map((entry) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(child: Text('${entry.key + 1}')),
      title: Text(entry.value.personName),
      trailing: Text(formatMoney(entry.value.balance), style: const TextStyle(fontWeight: FontWeight.bold)),
    )),
  ])));

  Widget _scheduleCard(RepaymentPlan plan) => Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('الجدول الشهري', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    ...plan.months.take(12).map((month) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('الشهر ${month.month}'),
        Text(formatMoney(month.totalPaid), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.mint)),
      ]),
    )),
    if (plan.months.length > 12) Padding(padding: const EdgeInsets.only(top: 4), child: Text('و ${plan.months.length - 12} شهراً إضافياً حتى السداد الكامل.', style: const TextStyle(fontSize: 12, color: Colors.grey))),
  ])));
}
