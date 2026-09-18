import 'finance_models.dart';
import 'recurring_transaction_engine.dart';

/// حدث مالي متوقّع ضمن نافذة التوقّع — مصدره دايماً بيانات حقيقية
/// مسجّلة فعلاً (فاتورة غير مدفوعة، اشتراك نشط، قاعدة تكرار)، وليس أي
/// تخمين. **توقّع لا ضمان**: يفترض استمرار الوضع الحالي بلا انقطاع.
enum ForecastSource { bill, subscription, recurring }

class ForecastEvent {
  const ForecastEvent({required this.date, required this.amount, required this.type, required this.source, required this.label});
  final DateTime date;
  final double amount;
  final FinanceTransactionType type;
  final ForecastSource source;
  final String label;
  double get signedAmount => type == FinanceTransactionType.income ? amount : -amount;
}

/// نقطة واحدة بمنحنى التوقّع — الرصيد المتوقّع بنهاية يوم معيّن.
class ForecastPoint {
  const ForecastPoint({required this.date, required this.projectedBalance, required this.events});
  final DateTime date;
  final double projectedBalance;
  final List<ForecastEvent> events;
}

/// توقّع كامل لنافذة زمنية — **تقديري وليس مضموناً**. يفترض بقاء الرصيد
/// الحالي والالتزامات المعروفة (فواتير غير مدفوعة، اشتراكات نشطة، قواعد
/// تكرار) على حالها بلا مفاجآت (دخل أو مصروف غير متوقَّع).
class CashFlowForecast {
  const CashFlowForecast({required this.startBalance, required this.days, required this.points});
  final double startBalance;
  final int days;
  final List<ForecastPoint> points;

  double get endBalance => points.isEmpty ? startBalance : points.last.projectedBalance;
  double get netChange => endBalance - startBalance;
  double get lowestProjectedBalance => points.isEmpty ? startBalance : points.map((p) => p.projectedBalance).reduce((a, b) => a < b ? a : b);

  /// أول يوم يتوقَّع فيه الرصيد يصير سالباً — مؤشر تحذير مبكر. `null` لو
  /// ما في يوم كهيك بالنافذة المتوقَّعة.
  DateTime? get firstNegativeDay => points.where((p) => p.projectedBalance < 0).firstOrNull?.date;
}

/// يبني توقّع تدفق نقدي [days] يوماً قدّام، بادئاً من [startBalance]
/// (عادةً `FinanceSnapshot.totalBalance` الحالي). دالة نقية — لا قراءة
/// ولا كتابة، ولا تعديل على أي فاتورة أو اشتراك أو قاعدة تكرار.
///
/// المصادر الثلاثة الوحيدة للأحداث المتوقَّعة:
/// - فواتير غير مدفوعة بموعد استحقاق ضمن النافذة.
/// - اشتراكات نشطة (تُسقَط للأمام بحسب `recurrence` بدءاً من `nextPayment`).
/// - قواعد تكرار نشطة (نفس محرّك `dueOccurrences` المستعمل للتجسيد الفعلي).
CashFlowForecast buildCashFlowForecast({required FinanceSnapshot finance, required double startBalance, required int days, DateTime? from}) {
  final start = from ?? DateTime.now();
  final startDay = DateTime(start.year, start.month, start.day);
  final endDay = startDay.add(Duration(days: days));

  final events = <ForecastEvent>[
    for (final bill in finance.bills.where((item) => !item.paid && !item.dueDate.isBefore(startDay) && !item.dueDate.isAfter(endDay)))
      ForecastEvent(date: DateTime(bill.dueDate.year, bill.dueDate.month, bill.dueDate.day), amount: bill.amount, type: FinanceTransactionType.expense, source: ForecastSource.bill, label: bill.name),
    for (final subscription in finance.subscriptions.where((item) => item.active))
      ..._subscriptionOccurrences(subscription, startDay, endDay),
    for (final rule in finance.recurringTransactions.where((item) => item.active))
      for (final date in dueOccurrences(rule, until: endDay, from: startDay))
        ForecastEvent(date: date, amount: rule.amount, type: rule.type, source: ForecastSource.recurring, label: rule.name),
  ]..sort((a, b) => a.date.compareTo(b.date));

  final points = <ForecastPoint>[];
  var running = startBalance;
  for (var i = 0; i <= days; i++) {
    final day = startDay.add(Duration(days: i));
    final dayEvents = events.where((event) => event.date.year == day.year && event.date.month == day.month && event.date.day == day.day).toList();
    for (final event in dayEvents) {
      running += event.signedAmount;
    }
    points.add(ForecastPoint(date: day, projectedBalance: running, events: dayEvents));
  }

  return CashFlowForecast(startBalance: startBalance, days: days, points: points);
}

/// الاشتراك مش قاعدة تكرار — نسقطه يدوياً على نفس منطق `_nextDate` عبر
/// تمثيله كقاعدة تكرار مؤقتة، بدل تكرار حساب "الموعد التالي" من الصفر.
List<ForecastEvent> _subscriptionOccurrences(Subscription subscription, DateTime startDay, DateTime endDay) {
  final rule = RecurringTransaction(id: subscription.id, name: subscription.name, amount: subscription.amount, type: FinanceTransactionType.expense, categoryId: subscription.categoryId, accountId: subscription.accountId, recurrence: subscription.recurrence, startDate: subscription.nextPayment);
  return dueOccurrences(rule, until: endDay, from: startDay).map((date) => ForecastEvent(date: date, amount: subscription.amount, type: FinanceTransactionType.expense, source: ForecastSource.subscription, label: subscription.name)).toList();
}
