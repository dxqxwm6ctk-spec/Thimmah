import 'person.dart';

/// استراتيجيتان لترتيب سداد الديون — لا فوائد بهالتطبيق (كل دَين مبلغ
/// ثابت بلا نسبة فائدة)، فـ"الانهيار الجليدي" التقليدي (أعلى فائدة أولاً)
/// غير قابل للتطبيق حرفياً. بدلها نرتّب بالمبلغ: الأصغر أولاً (snowball —
/// نفسي، تصفية سريعة) أو الأكبر أولاً (تقليل عدد الأشهر اللي فيها أكثر
/// من دَين مفتوح).
enum RepaymentStrategy { smallestFirst, largestFirst }

/// دَين واحد ضمن خطة السداد — يمثّل شخصاً عليه مبلغ مستحق (balance < 0).
class DebtPlanItem {
  const DebtPlanItem({required this.personId, required this.personName, required this.balance});
  final String personId;
  final String personName;

  /// المبلغ المتبقي (موجب دايماً — القيمة المطلقة لرصيد الشخص السالب).
  final double balance;
}

/// شهر واحد بخطة السداد — كم دفعت لكل شخص وكم تبقّى بعدها.
class RepaymentMonth {
  const RepaymentMonth({required this.month, required this.payments, required this.remainingByPerson});
  final int month;

  /// كم انصرف لكل شخص هالشهر (معرّف الشخص → المبلغ).
  final Map<String, double> payments;

  /// المتبقي لكل شخص بعد دفعات هالشهر.
  final Map<String, double> remainingByPerson;

  double get totalPaid => payments.values.fold(0, (sum, value) => sum + value);
}

/// خطة سداد كاملة — **تقديرية وليست مضمونة**. مبنية على افتراض إن
/// المستخدم بيدفع نفس [monthlyBudget] كل شهر بلا انقطاع وبلا ديون جديدة.
class RepaymentPlan {
  const RepaymentPlan({required this.strategy, required this.monthlyBudget, required this.months, required this.order});
  final RepaymentStrategy strategy;
  final double monthlyBudget;
  final List<RepaymentMonth> months;

  /// ترتيب سداد الأشخاص حسب الاستراتيجية.
  final List<DebtPlanItem> order;

  int get monthsToPayoff => months.length;
  double get totalDebt => order.fold(0, (sum, item) => sum + item.balance);
}

/// يبني خطة سداد لكل الأشخاص اللي عليهم مبلغ مستحق (balance < 0)، بترتيب
/// [strategy] ودفعة شهرية ثابتة [monthlyBudget].
///
/// المنطق: بكل شهر، الدَين الأول بالترتيب ياخذ الدفعة كاملة حتى ينسدّ،
/// والباقي يروح للي بعده. هذا هو "التساقط" (snowball/avalanche) المعروف —
/// كل الميزانية على دَين واحد بمرة، مش موزّعة بالتساوي.
///
/// يرمي [ArgumentError] لو [monthlyBudget] غير موجب، لأن خطة بدفعة صفرية
/// أو سالبة لا تنتهي أبداً.
RepaymentPlan buildRepaymentPlan({required List<Person> people, required RepaymentStrategy strategy, required double monthlyBudget, int maxMonths = 600}) {
  if (monthlyBudget <= 0) {
    throw ArgumentError.value(monthlyBudget, 'monthlyBudget', 'يجب أن تكون الدفعة الشهرية أكبر من صفر');
  }

  final debts = people.where((person) => person.balance < -0.01).map((person) => DebtPlanItem(personId: person.id, personName: person.name, balance: person.balance.abs())).toList();

  final order = switch (strategy) {
    RepaymentStrategy.smallestFirst => (debts.toList()..sort((a, b) => a.balance.compareTo(b.balance))),
    RepaymentStrategy.largestFirst => (debts.toList()..sort((a, b) => b.balance.compareTo(a.balance))),
  };

  if (order.isEmpty) return RepaymentPlan(strategy: strategy, monthlyBudget: monthlyBudget, months: const [], order: const []);

  final remaining = {for (final item in order) item.personId: item.balance};
  final months = <RepaymentMonth>[];

  for (var month = 1; month <= maxMonths; month++) {
    if (remaining.values.every((value) => value < 0.01)) break;
    var budget = monthlyBudget;
    final payments = <String, double>{};
    for (final item in order) {
      if (budget <= 0) break;
      final owed = remaining[item.personId]!;
      if (owed < 0.01) continue;
      final payment = owed < budget ? owed : budget;
      payments[item.personId] = payment;
      remaining[item.personId] = owed - payment;
      budget -= payment;
    }
    months.add(RepaymentMonth(month: month, payments: payments, remainingByPerson: Map.of(remaining)));
  }

  return RepaymentPlan(strategy: strategy, monthlyBudget: monthlyBudget, months: months, order: order);
}
