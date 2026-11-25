import '../../finance/domain/finance_models.dart';

/// إضافة (+) أو سحب (−) من هدف ادخار. الهدف نفسه (`Goal.currentAmount`)
/// بيضل مصدر الرصيد؛ هالسجل للتاريخ والرسم البياني بس.
class GoalContribution {
  const GoalContribution({required this.id, required this.goalId, required this.amount, required this.date, this.note = ''});
  final String id;
  final String goalId;

  /// موجب = إضافة، سالب = سحب.
  final double amount;
  final DateTime date;
  final String note;

  Map<String, dynamic> toJson() => {'id': id, 'goalId': goalId, 'amount': amount, 'date': date.toIso8601String(), 'note': note};
  factory GoalContribution.fromJson(Map<String, dynamic> json) => GoalContribution(
    id: json['id'] as String,
    goalId: json['goalId'] as String,
    amount: (json['amount'] as num).toDouble(),
    date: DateTime.parse(json['date'] as String),
    note: json['note'] as String? ?? '',
  );
}

/// نقطة برسم تطوّر رصيد الهدف.
typedef GoalPoint = ({DateTime date, double balance});

/// تطوّر الرصيد عبر الزمن. أي رصيد ما إله سجل (مدّخر قبل الميزة) بيظهر
/// كنقطة بداية قبل أول إضافة.
List<GoalPoint> goalBalanceHistory(Goal goal, List<GoalContribution> contributions, {DateTime? now}) {
  final sorted = [...contributions]..sort((a, b) => a.date.compareTo(b.date));
  final logged = sorted.fold<double>(0, (sum, item) => sum + item.amount);
  var balance = goal.currentAmount - logged;
  final start = sorted.isEmpty ? (now ?? DateTime.now()).subtract(const Duration(days: 30)) : sorted.first.date.subtract(const Duration(days: 1));
  final points = <GoalPoint>[(date: start, balance: balance)];
  for (final item in sorted) {
    balance += item.amount;
    points.add((date: item.date, balance: balance));
  }
  points.add((date: now ?? DateTime.now(), balance: goal.currentAmount));
  return points;
}

/// الأيام الباقية للموعد (سالب لو فات).
int goalDaysLeft(Goal goal, {DateTime? now}) {
  final today = now ?? DateTime.now();
  return DateTime(goal.deadline.year, goal.deadline.month, goal.deadline.day).difference(DateTime(today.year, today.month, today.day)).inDays;
}
