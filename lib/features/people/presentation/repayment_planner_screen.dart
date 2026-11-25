import 'package:material_ui/material_ui.dart';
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
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(title: const Text('خطة سداد الديون')),
      body: FeatureGate(
        feature: PremiumFeature.debtPlanner,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 40), children: [
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(
          'هذه خطة تقديرية فقط لمساعدتك على التنظيم — مبنية على افتراض إنك رح تدفع نفس المبلغ الشهري بلا انقطاع وبلا ديون جديدة. النتيجة الفعلية بتختلف حسب ظروفك.',
          style: AppTheme.labelStyle.copyWith(fontSize: 12),
        ))),
        const SizedBox(height: 16),
        if (debts.isEmpty)
          Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('لا توجد ديون عليك حالياً — لا حاجة لخطة سداد.', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))))
        else ...[
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('إعداد الخطة', style: AppTheme.sectionStyle),
            const SizedBox(height: 16),
            TextField(controller: _budgetController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'الدفعة الشهرية المتاحة')),
            const SizedBox(height: 16),
            Text('الاستراتيجية', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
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
              style: AppTheme.labelStyle.copyWith(fontSize: 12),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => _buildPlan(debts), child: const Text('احسب الخطة')),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: TextStyle(color: AppTheme.negativeOn(brightness)))),
          ]))),
          if (plan != null) ...[
            const SizedBox(height: 16),
            _summaryCard(plan!),
            const SizedBox(height: 16),
            _orderCard(plan!),
            const SizedBox(height: 16),
            _scheduleCard(plan!, brightness),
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

  /// بطاقة الملخّص بسطح الحبر (hero) — نفس اتفاقية البطاقة الرئيسية
  /// بباقي الشاشات، مع جملة ديناميكية عن تاريخ السداد المتوقّع.
  Widget _summaryCard(RepaymentPlan plan) {
    final brightness = Theme.of(context).brightness;
    final payoffDate = DateTime.now().add(Duration(days: plan.monthsToPayoff * 30));
    final payoffSentence = 'بالاستمرار على نفس الدفعة الشهرية، بتصير حراً من هالديون تقريباً بـ${formatDate(payoffDate)}.';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ملخّص الخطة', style: AppTheme.sectionStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness))),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _stat('إجمالي الدَين', formatMoney(plan.totalDebt), brightness),
          _stat('عدد الأشهر المتوقّع', '${plan.monthsToPayoff}', brightness),
        ]),
        const SizedBox(height: 14),
        Text(payoffSentence, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness), fontSize: 12)),
      ]),
    );
  }

  Widget _stat(String label, String value, Brightness brightness) => Column(children: [
    Text(value, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.heroOnSurfaceOn(brightness))),
    Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.heroMutedOn(brightness))),
  ]);

  Widget _orderCard(RepaymentPlan plan) => Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('ترتيب السداد', style: AppTheme.sectionStyle),
    const SizedBox(height: 12),
    ...plan.order.asMap().entries.map((entry) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(child: Text('${entry.key + 1}')),
      title: Text(entry.value.personName, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
      trailing: Text(formatMoney(entry.value.balance), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
    )),
    // صف ختامي ثابت يعلّم اكتمال الخطة — "خالٍ من الديون".
    Builder(builder: (context) {
      final brightness = Theme.of(context).brightness;
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(backgroundColor: AppTheme.positiveBgOn(brightness), child: Icon(Icons.check_rounded, color: AppTheme.positiveOn(brightness))),
        title: Text('خالٍ من الديون', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: AppTheme.positiveOn(brightness))),
      );
    }),
  ])));

  Widget _scheduleCard(RepaymentPlan plan, Brightness brightness) => Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('الجدول الشهري', style: AppTheme.sectionStyle),
    const SizedBox(height: 12),
    ...plan.months.take(12).map((month) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('الشهر ${month.month}', style: AppTheme.bodyStyle),
        Text(formatMoney(month.totalPaid), style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.positiveOn(brightness))),
      ]),
    )),
    if (plan.months.length > 12) Padding(padding: const EdgeInsets.only(top: 4), child: Text('و ${plan.months.length - 12} شهراً إضافياً حتى السداد الكامل.', style: AppTheme.labelStyle.copyWith(fontSize: 12))),
  ])));
}
