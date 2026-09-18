import '../../people/domain/person.dart';
import 'finance_models.dart';

/// نقطة واحدة بتاريخ صافي المركز المالي — نقد + مستحقات قبض − مستحقات دفع
/// كما كانت بنهاية شهر معيّن.
class NetPositionPoint {
  const NetPositionPoint({required this.month, required this.cashBalance, required this.receivables, required this.liabilities});
  final DateTime month;
  final double cashBalance;
  final double receivables;
  final double liabilities;
  double get netPosition => cashBalance + receivables - liabilities;
}

/// يبني تاريخ صافي المركز المالي بإعادة حساب الرصيد عند نهاية كل شهر من
/// السجلّات الموجودة فعلاً — بلا جدول لقطات جديد وبلا تعديل أي بيانات.
/// الدقة محكومة بدقة تواريخ العمليات المسجّلة أصلاً، لأنها نفسها
/// المصدر الوحيد للحقيقة بهذا التطبيق.
///
/// يبدأ من أول شهر فيه أي نشاط (عملية مالية أو معاملة دَين) وينتهي
/// بالشهر الحالي. لو ما في أي بيانات، يرجّع قائمة فاضية.
List<NetPositionPoint> buildNetPositionHistory({required FinanceSnapshot finance, required List<Person> people, int maxMonths = 12}) {
  final activityDates = <DateTime>[
    ...finance.transactions.map((item) => item.date),
    for (final person in people) ...person.transactions.map((item) => item.date),
  ];
  if (activityDates.isEmpty) return const [];

  activityDates.sort();
  final earliest = DateTime(activityDates.first.year, activityDates.first.month);
  final now = DateTime.now();
  final latest = DateTime(now.year, now.month);

  var totalMonths = (latest.year - earliest.year) * 12 + (latest.month - earliest.month) + 1;
  var start = earliest;
  if (totalMonths > maxMonths) {
    totalMonths = maxMonths;
    final startOffset = (latest.year - earliest.year) * 12 + (latest.month - earliest.month) - maxMonths + 1;
    start = DateTime(earliest.year, earliest.month + startOffset);
  }

  final points = <NetPositionPoint>[];
  for (var i = 0; i < totalMonths; i++) {
    final month = DateTime(start.year, start.month + i);
    final monthEnd = DateTime(month.year, month.month + 1, 0, 23, 59, 59, 999);
    points.add(NetPositionPoint(
      month: month,
      cashBalance: finance.totalBalanceAsOf(monthEnd),
      receivables: _receivablesAsOf(people, monthEnd),
      liabilities: _liabilitiesAsOf(people, monthEnd),
    ));
  }
  return points;
}

double _receivablesAsOf(List<Person> people, DateTime asOf) {
  var total = 0.0;
  for (final person in people) {
    final balance = person.transactions.where((item) => !item.date.isAfter(asOf)).fold(0.0, (sum, item) => sum + item.signedAmount);
    if (balance > 0) total += balance;
  }
  return total;
}

double _liabilitiesAsOf(List<Person> people, DateTime asOf) {
  var total = 0.0;
  for (final person in people) {
    final balance = person.transactions.where((item) => !item.date.isAfter(asOf)).fold(0.0, (sum, item) => sum + item.signedAmount);
    if (balance < 0) total += balance.abs();
  }
  return total;
}
