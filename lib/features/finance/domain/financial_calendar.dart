import '../../people/domain/person.dart';
import 'finance_models.dart';

enum FinancialEventKind {
  bill,
  subscription,
  debtDue,

  /// عملية مصروف مسجّلة فعلاً (شراء) — بتظهر بالتقويم الشهري بيومها.
  expense,

  /// عملية دخل مسجّلة فعلاً.
  income,

  /// موعد دفعة أو قبض بجمعية.
  savingsCircle,

  /// موعد دفعة قسط.
  installment,
}

/// حدث مالي قادم — يوحّد الفواتير والاشتراكات ومواعيد استحقاق الديون
/// بشكل واحد قابل للعرض على تقويم أو قائمة، بلا تعديل أي من مصادرها.
class FinancialEvent {
  const FinancialEvent({required this.id, required this.kind, required this.title, required this.amount, required this.date, this.subtitle = '', this.personId, this.categoryName, this.done = false, this.route});
  final String id;
  final FinancialEventKind kind;
  final String title;
  final double amount;
  final DateTime date;
  final String subtitle;

  /// معرّف الشخص صاحب العملية — معبّأ فقط لأحداث [FinancialEventKind.debtDue].
  final String? personId;

  /// اسم تصنيف العملية — بيستعمله التقويم لاختيار أيقونة مناسبة.
  final String? categoryName;

  /// حدث خلص (عملية مسجّلة، فاتورة مدفوعة) — ما بينعرض كمتأخر.
  final bool done;

  /// مسار go_router لتفاصيل الحدث لو في (اختياري).
  final String? route;

  bool get isOverdue => !done && date.isBefore(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }
}

/// يجمع كل الالتزامات المالية القادمة من الفواتير غير المدفوعة،
/// الاشتراكات النشطة، وديون الأشخاص اللي إلها موعد استحقاق — مرتّبة
/// بالتاريخ. لا يعدّل أياً من `FinanceSnapshot` أو `Person`.
List<FinancialEvent> buildFinancialCalendar({required FinanceSnapshot finance, required List<Person> people}) {
  final events = <FinancialEvent>[
    for (final bill in finance.bills.where((item) => !item.paid))
      FinancialEvent(id: 'bill:${bill.id}', kind: FinancialEventKind.bill, title: bill.name, amount: bill.amount, date: bill.dueDate),
    for (final subscription in finance.subscriptions.where((item) => item.active))
      FinancialEvent(id: 'subscription:${subscription.id}', kind: FinancialEventKind.subscription, title: subscription.name, amount: subscription.amount, date: subscription.nextPayment),
    for (final person in people)
      for (final transaction in person.transactions.where((item) => item.kind == TransactionKind.debt && item.dueDate != null))
        FinancialEvent(id: 'debt:${transaction.id}', kind: FinancialEventKind.debtDue, title: person.name, subtitle: transaction.note, amount: transaction.amount, date: transaction.dueDate!, personId: person.id),
  ];
  events.sort((a, b) => a.date.compareTo(b.date));
  return events;
}

/// يجمّع الأحداث حسب اليوم (بتنسيق ISO للتاريخ فقط، بلا وقت) — يخدم
/// عرض التقويم/القائمة المجمّعة بالتاريخ.
Map<DateTime, List<FinancialEvent>> groupFinancialEventsByDay(List<FinancialEvent> events) {
  final grouped = <DateTime, List<FinancialEvent>>{};
  for (final event in events) {
    final day = DateTime(event.date.year, event.date.month, event.date.day);
    grouped.putIfAbsent(day, () => []).add(event);
  }
  return grouped;
}

/// كل أحداث التقويم الشهري: الالتزامات القادمة (متل [buildFinancialCalendar])
/// **وكمان** العمليات المسجّلة فعلاً (مصاريف/دخل) والفواتير المدفوعة —
/// حتى يشوف المستخدم «يوم 27 اشترى كذا، يوم 28 دفع كذا» بنفس المكان.
/// [extra] لمصادر تانية (الجمعيات) بدون ما يعتمد هالملف عليها.
List<FinancialEvent> buildCalendarEvents({required FinanceSnapshot finance, required List<Person> people, List<FinancialEvent> extra = const []}) {
  final categories = {for (final category in finance.categories) category.id: category.name};
  final events = <FinancialEvent>[
    ...buildFinancialCalendar(finance: finance, people: people),
    for (final bill in finance.bills.where((item) => item.paid))
      FinancialEvent(id: 'bill:${bill.id}', kind: FinancialEventKind.bill, title: bill.name, amount: bill.amount, date: bill.dueDate, categoryName: categories[bill.categoryId], done: true),
    for (final transaction in finance.transactions.where((item) => item.type != FinanceTransactionType.transfer))
      FinancialEvent(
        id: 'tx:${transaction.id}',
        kind: transaction.type == FinanceTransactionType.income ? FinancialEventKind.income : FinancialEventKind.expense,
        title: transaction.note.isNotEmpty ? transaction.note : (categories[transaction.categoryId] ?? ''),
        subtitle: transaction.note.isNotEmpty ? (categories[transaction.categoryId] ?? '') : '',
        categoryName: categories[transaction.categoryId],
        amount: transaction.amount,
        date: transaction.date,
        done: true,
        route: '/money/${transaction.id}',
      ),
    ...extra,
  ];
  events.sort((a, b) => a.date.compareTo(b.date));
  return events;
}
