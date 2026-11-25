/// قسط شهري ثابت (تابي، تمارا، قرض، جهاز بالتقسيط…): مبلغ كل دفعة، عدد
/// الدفعات الكلي، وكم دفعة انسدّت. مواعيد الدفعات شهرية من [firstDueDate].
class Installment {
  const Installment({
    required this.id,
    required this.name,
    required this.monthlyAmount,
    required this.totalPayments,
    required this.firstDueDate,
    this.provider = '',
    this.paidPayments = 0,
    this.accountId,
    this.note = '',
    this.reminders = true,
    this.createdAt,
  });

  final String id;
  final String name;

  /// الجهة: Tabby، ValU، البنك العربي…
  final String provider;
  final double monthlyAmount;
  final int totalPayments;
  final int paidPayments;
  final DateTime firstDueDate;
  final String? accountId;
  final String note;
  final bool reminders;
  final DateTime? createdAt;

  int get remainingPayments => (totalPayments - paidPayments).clamp(0, totalPayments);
  bool get isFinished => remainingPayments == 0;
  double get remainingAmount => monthlyAmount * remainingPayments;
  double get totalAmount => monthlyAmount * totalPayments;
  double get progress => totalPayments == 0 ? 0 : paidPayments / totalPayments;

  /// موعد الدفعة رقم [index] (من صفر) — شهرياً بنفس يوم أول دفعة، ومقصوص
  /// لآخر الشهر لو أقصر (31 يناير ← 28 فبراير ← 31 مارس).
  DateTime dueDate(int index) {
    final month = DateTime(firstDueDate.year, firstDueDate.month + index);
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    return DateTime(month.year, month.month, firstDueDate.day > lastDay ? lastDay : firstDueDate.day);
  }

  /// موعد الدفعة الجاية (أول دفعة ما انسدّت)، أو null لو خلص.
  DateTime? get nextDueDate => isFinished ? null : dueDate(paidPayments);
  DateTime get endDate => dueDate(totalPayments - 1);

  int? daysUntilNext(DateTime now) {
    final next = nextDueDate;
    if (next == null) return null;
    return next.difference(DateTime(now.year, now.month, now.day)).inDays;
  }

  Installment copyWith({String? name, String? provider, double? monthlyAmount, int? totalPayments, int? paidPayments, DateTime? firstDueDate, String? accountId, String? note, bool? reminders}) => Installment(
    id: id,
    name: name ?? this.name,
    provider: provider ?? this.provider,
    monthlyAmount: monthlyAmount ?? this.monthlyAmount,
    totalPayments: totalPayments ?? this.totalPayments,
    paidPayments: paidPayments ?? this.paidPayments,
    firstDueDate: firstDueDate ?? this.firstDueDate,
    accountId: accountId ?? this.accountId,
    note: note ?? this.note,
    reminders: reminders ?? this.reminders,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'provider': provider,
    'monthlyAmount': monthlyAmount,
    'totalPayments': totalPayments,
    'paidPayments': paidPayments,
    'firstDueDate': firstDueDate.toIso8601String(),
    'accountId': accountId,
    'note': note,
    'reminders': reminders,
    'createdAt': createdAt?.toIso8601String(),
  };

  factory Installment.fromJson(Map<String, dynamic> json) => Installment(
    id: json['id'] as String,
    name: json['name'] as String,
    provider: json['provider'] as String? ?? '',
    monthlyAmount: (json['monthlyAmount'] as num).toDouble(),
    totalPayments: (json['totalPayments'] as num).toInt(),
    paidPayments: (json['paidPayments'] as num?)?.toInt() ?? 0,
    firstDueDate: DateTime.parse(json['firstDueDate'] as String),
    accountId: json['accountId'] as String?,
    note: json['note'] as String? ?? '',
    reminders: json['reminders'] as bool? ?? true,
    createdAt: json['createdAt'] == null ? null : DateTime.tryParse(json['createdAt'] as String),
  );
}

/// ملخّص كل الأقساط الفعّالة للبطاقة الرئيسية.
class InstallmentsSummary {
  const InstallmentsSummary({required this.monthlyTotal, required this.remainingTotal, required this.activeCount, this.nextDropAmount, this.nextDropMonths});

  final double monthlyTotal;
  final double remainingTotal;
  final int activeCount;

  /// أول تخفيف للقسط الشهري: لما أقرب قسط يخلص، الشهري بينزل لهالمبلغ…
  final double? nextDropAmount;

  /// …بعد هالعدد من الأشهر.
  final int? nextDropMonths;
}

InstallmentsSummary summarizeInstallments(List<Installment> items) {
  final active = items.where((item) => !item.isFinished).toList();
  final monthly = active.fold<double>(0, (sum, item) => sum + item.monthlyAmount);
  final remaining = active.fold<double>(0, (sum, item) => sum + item.remainingAmount);
  if (active.length < 2) {
    return InstallmentsSummary(monthlyTotal: monthly, remainingTotal: remaining, activeCount: active.length);
  }
  final soonest = active.reduce((a, b) => a.remainingPayments <= b.remainingPayments ? a : b);
  final finishing = active.where((item) => item.remainingPayments == soonest.remainingPayments);
  final drop = finishing.fold<double>(0, (sum, item) => sum + item.monthlyAmount);
  return InstallmentsSummary(monthlyTotal: monthly, remainingTotal: remaining, activeCount: active.length, nextDropAmount: monthly - drop, nextDropMonths: soonest.remainingPayments);
}
