/// الإيجارات — عقد إيجار واحد بجدول دفعات شهري يتولّد تلقائياً من
/// تاريخ البداية والنهاية. **لا دفتر منفصل**: كل دفعة تُسجَّل تصير
/// حركة عادية بـ«المال» (دخل للمؤجّر، مصروف للمستأجر) ويُحفظ معرّفها
/// هون بـ[RentPayment.transactionId] للربط بالاتجاهين.
enum RentRole { landlord, tenant }

enum PropertyType { apartment, house, office, shop, other }

enum RentPaymentMethod { cash, bankTransfer, cliq, cheque }

/// الحالة المعروضة للدفعة — تُشتق دائماً من التاريخ والحقول المخزّنة،
/// لا تُخزَّن هي نفسها (حتى "متأخر" يصير صحيحاً تلقائياً مع مرور الأيام).
enum RentPaymentStatus { paid, awaitingConfirmation, late, dueSoon, upcoming }

/// كم يوم قبل الاستحقاق تُعتبر الدفعة "مستحقة قريباً" بدل "قادمة".
const rentDueSoonWindowDays = 10;

class RentReminderSettings {
  const RentReminderSettings({this.beforeEnabled = true, this.beforeDays = 3, this.dueDayEnabled = true, this.lateEnabled = true, this.expiryEnabled = true, this.expiryDays = 30});
  final bool beforeEnabled;
  final int beforeDays;
  final bool dueDayEnabled;
  final bool lateEnabled;
  final bool expiryEnabled;
  final int expiryDays;

  RentReminderSettings copyWith({bool? beforeEnabled, int? beforeDays, bool? dueDayEnabled, bool? lateEnabled, bool? expiryEnabled, int? expiryDays}) => RentReminderSettings(
    beforeEnabled: beforeEnabled ?? this.beforeEnabled,
    beforeDays: beforeDays ?? this.beforeDays,
    dueDayEnabled: dueDayEnabled ?? this.dueDayEnabled,
    lateEnabled: lateEnabled ?? this.lateEnabled,
    expiryEnabled: expiryEnabled ?? this.expiryEnabled,
    expiryDays: expiryDays ?? this.expiryDays,
  );

  Map<String, dynamic> toJson() => {'beforeEnabled': beforeEnabled, 'beforeDays': beforeDays, 'dueDayEnabled': dueDayEnabled, 'lateEnabled': lateEnabled, 'expiryEnabled': expiryEnabled, 'expiryDays': expiryDays};
  factory RentReminderSettings.fromJson(Map<String, dynamic>? json) => json == null
      ? const RentReminderSettings()
      : RentReminderSettings(
          beforeEnabled: json['beforeEnabled'] as bool? ?? true,
          beforeDays: json['beforeDays'] as int? ?? 3,
          dueDayEnabled: json['dueDayEnabled'] as bool? ?? true,
          lateEnabled: json['lateEnabled'] as bool? ?? true,
          expiryEnabled: json['expiryEnabled'] as bool? ?? true,
          expiryDays: json['expiryDays'] as int? ?? 30,
        );
}

class RentPayment {
  const RentPayment({required this.id, required this.period, required this.dueDate, required this.amount, this.paidAmount, this.paidAt, this.method, this.reference = '', this.transactionId, this.receiptNumber, this.awaitingConfirmation = false, this.sharedPaymentId});

  final String id;

  /// أول يوم من الشهر اللي تغطيه الدفعة — مفتاح المطابقة مع الطرف
  /// الآخر بالعقد المشترك (لا [id] المحلي، لأنه مختلف بين الجهازين).
  final DateTime period;
  final DateTime dueDate;
  final double amount;
  final double? paidAmount;
  final DateTime? paidAt;
  final RentPaymentMethod? method;
  final String reference;

  /// معرّف الحركة المقابلة بـ«المال» — `null` لو ما انسجّلت بعد.
  final String? transactionId;
  final String? receiptNumber;

  /// المستأجر أبلغ بالدفع (عقد مشترك) وما أكّده المؤجّر بعد. المصروف
  /// مسجّل أصلاً عند المستأجر، والحالة تتحوّل لـ"مدفوع" عند التأكيد.
  final bool awaitingConfirmation;
  final String? sharedPaymentId;

  bool get isPaid => paidAt != null && !awaitingConfirmation;
  bool get isSettledLocally => paidAt != null;

  RentPaymentStatus statusAt(DateTime now) {
    if (awaitingConfirmation) return RentPaymentStatus.awaitingConfirmation;
    if (paidAt != null) return RentPaymentStatus.paid;
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    if (due.isBefore(today)) return RentPaymentStatus.late;
    if (due.difference(today).inDays <= rentDueSoonWindowDays) return RentPaymentStatus.dueSoon;
    return RentPaymentStatus.upcoming;
  }

  RentPayment copyWith({DateTime? dueDate, double? amount, double? paidAmount, DateTime? paidAt, RentPaymentMethod? method, String? reference, String? transactionId, String? receiptNumber, bool? awaitingConfirmation, String? sharedPaymentId, bool clearPaid = false}) => RentPayment(
    id: id,
    period: period,
    dueDate: dueDate ?? this.dueDate,
    amount: amount ?? this.amount,
    paidAmount: clearPaid ? null : (paidAmount ?? this.paidAmount),
    paidAt: clearPaid ? null : (paidAt ?? this.paidAt),
    method: clearPaid ? null : (method ?? this.method),
    reference: clearPaid ? '' : (reference ?? this.reference),
    transactionId: clearPaid ? null : (transactionId ?? this.transactionId),
    receiptNumber: clearPaid ? null : (receiptNumber ?? this.receiptNumber),
    awaitingConfirmation: clearPaid ? false : (awaitingConfirmation ?? this.awaitingConfirmation),
    sharedPaymentId: clearPaid ? null : (sharedPaymentId ?? this.sharedPaymentId),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'period': period.toIso8601String(),
    'dueDate': dueDate.toIso8601String(),
    'amount': amount,
    'paidAmount': paidAmount,
    'paidAt': paidAt?.toIso8601String(),
    'method': method?.name,
    'reference': reference,
    'transactionId': transactionId,
    'receiptNumber': receiptNumber,
    'awaitingConfirmation': awaitingConfirmation,
    'sharedPaymentId': sharedPaymentId,
  };

  factory RentPayment.fromJson(Map<String, dynamic> json) => RentPayment(
    id: json['id'] as String,
    period: DateTime.parse(json['period'] as String),
    dueDate: DateTime.parse(json['dueDate'] as String),
    amount: (json['amount'] as num).toDouble(),
    paidAmount: (json['paidAmount'] as num?)?.toDouble(),
    paidAt: json['paidAt'] == null ? null : DateTime.tryParse(json['paidAt'] as String),
    method: json['method'] == null ? null : RentPaymentMethod.values.byName(json['method'] as String),
    reference: json['reference'] as String? ?? '',
    transactionId: json['transactionId'] as String?,
    receiptNumber: json['receiptNumber'] as String?,
    awaitingConfirmation: json['awaitingConfirmation'] as bool? ?? false,
    sharedPaymentId: json['sharedPaymentId'] as String?,
  );
}

class RentContract {
  const RentContract({
    required this.id,
    required this.role,
    required this.propertyName,
    required this.propertyType,
    required this.counterpartyName,
    required this.monthlyRent,
    required this.startDate,
    required this.endDate,
    required this.dueDay,
    required this.payments,
    this.address = '',
    this.unit = '',
    this.photoPath,
    this.counterpartyPhone = '',
    this.deposit = 0,
    this.variableRent = false,
    this.contractFilePath,
    this.privateNotes = '',
    this.reminders = const RentReminderSettings(),
    this.accountId,
    this.sharedContractId,
    this.depositSettled = false,
    this.ended = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final RentRole role;
  final String propertyName;
  final PropertyType propertyType;
  final String address;
  final String unit;
  final String? photoPath;

  /// المستأجر لو كنت مؤجّراً، والمؤجّر لو كنت مستأجراً.
  final String counterpartyName;
  final String counterpartyPhone;
  final double monthlyRent;
  final DateTime startDate;
  final DateTime endDate;

  /// يوم الاستحقاق بالشهر (1–28) — أيام 29–31 ممنوعة عمداً حتى ما
  /// يصير الموعد يتنقّل بين الشهور القصيرة والطويلة.
  final int dueDay;
  final double deposit;
  final bool variableRent;
  final String? contractFilePath;
  final String privateNotes;
  final RentReminderSettings reminders;

  /// الحساب الافتراضي اللي تنسجّل عليه الدفعات بـ«المال».
  final String? accountId;

  /// معرّف العقد المشترك على الخادم لو هالعقد مربوط مع الطرف الآخر.
  final String? sharedContractId;
  final bool depositSettled;
  final bool ended;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isLandlord => role == RentRole.landlord;
  bool get isShared => sharedContractId != null;

  /// المدة بالأشهر — مشتقة من البداية والنهاية، لا حقل مستقل.
  int get durationMonths => monthsBetween(startDate, endDate);

  List<RentPayment> get sortedPayments => [...payments]..sort((a, b) => a.period.compareTo(b.period));

  RentPayment? nextUnpaid() => sortedPayments.where((item) => !item.isSettledLocally).firstOrNull;

  RentPayment? paymentFor(DateTime period) => payments.where((item) => item.period.year == period.year && item.period.month == period.month).firstOrNull;

  int get paidCount => payments.where((item) => item.isSettledLocally).length;

  /// أسوأ حالة حالية بالعقد — أساس الترتيب حسب الإلحاح بلوحة الإيجارات.
  RentPaymentStatus statusAt(DateTime now) {
    final statuses = payments.map((item) => item.statusAt(now)).toSet();
    for (final status in const [RentPaymentStatus.late, RentPaymentStatus.awaitingConfirmation, RentPaymentStatus.dueSoon, RentPaymentStatus.upcoming]) {
      if (statuses.contains(status)) return status;
    }
    return RentPaymentStatus.paid;
  }

  int lateDays(DateTime now) {
    final late = sortedPayments.where((item) => item.statusAt(now) == RentPaymentStatus.late).firstOrNull;
    if (late == null) return 0;
    return DateTime(now.year, now.month, now.day).difference(DateTime(late.dueDate.year, late.dueDate.month, late.dueDate.day)).inDays;
  }

  RentContract copyWith({
    String? propertyName,
    PropertyType? propertyType,
    String? address,
    String? unit,
    String? photoPath,
    String? counterpartyName,
    String? counterpartyPhone,
    double? monthlyRent,
    DateTime? startDate,
    DateTime? endDate,
    int? dueDay,
    double? deposit,
    bool? variableRent,
    String? contractFilePath,
    String? privateNotes,
    RentReminderSettings? reminders,
    String? accountId,
    String? sharedContractId,
    bool clearSharedContract = false,
    bool? depositSettled,
    bool? ended,
    List<RentPayment>? payments,
  }) => RentContract(
    id: id,
    role: role,
    propertyName: propertyName ?? this.propertyName,
    propertyType: propertyType ?? this.propertyType,
    address: address ?? this.address,
    unit: unit ?? this.unit,
    photoPath: photoPath ?? this.photoPath,
    counterpartyName: counterpartyName ?? this.counterpartyName,
    counterpartyPhone: counterpartyPhone ?? this.counterpartyPhone,
    monthlyRent: monthlyRent ?? this.monthlyRent,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    dueDay: dueDay ?? this.dueDay,
    deposit: deposit ?? this.deposit,
    variableRent: variableRent ?? this.variableRent,
    contractFilePath: contractFilePath ?? this.contractFilePath,
    privateNotes: privateNotes ?? this.privateNotes,
    reminders: reminders ?? this.reminders,
    accountId: accountId ?? this.accountId,
    sharedContractId: clearSharedContract ? null : (sharedContractId ?? this.sharedContractId),
    depositSettled: depositSettled ?? this.depositSettled,
    ended: ended ?? this.ended,
    payments: payments ?? this.payments,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
  );

  final List<RentPayment> payments;

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role.name,
    'propertyName': propertyName,
    'propertyType': propertyType.name,
    'address': address,
    'unit': unit,
    'photoPath': photoPath,
    'counterpartyName': counterpartyName,
    'counterpartyPhone': counterpartyPhone,
    'monthlyRent': monthlyRent,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'dueDay': dueDay,
    'deposit': deposit,
    'variableRent': variableRent,
    'contractFilePath': contractFilePath,
    'privateNotes': privateNotes,
    'reminders': reminders.toJson(),
    'accountId': accountId,
    'sharedContractId': sharedContractId,
    'depositSettled': depositSettled,
    'ended': ended,
    'payments': payments.map((item) => item.toJson()).toList(),
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory RentContract.fromJson(Map<String, dynamic> json) => RentContract(
    id: json['id'] as String,
    role: RentRole.values.byName(json['role'] as String),
    propertyName: json['propertyName'] as String,
    propertyType: PropertyType.values.byName(json['propertyType'] as String? ?? 'apartment'),
    address: json['address'] as String? ?? '',
    unit: json['unit'] as String? ?? '',
    photoPath: json['photoPath'] as String?,
    counterpartyName: json['counterpartyName'] as String? ?? '',
    counterpartyPhone: json['counterpartyPhone'] as String? ?? '',
    monthlyRent: (json['monthlyRent'] as num).toDouble(),
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    dueDay: json['dueDay'] as int? ?? 1,
    deposit: (json['deposit'] as num? ?? 0).toDouble(),
    variableRent: json['variableRent'] as bool? ?? false,
    contractFilePath: json['contractFilePath'] as String?,
    privateNotes: json['privateNotes'] as String? ?? '',
    reminders: RentReminderSettings.fromJson(json['reminders'] == null ? null : Map<String, dynamic>.from(json['reminders'] as Map)),
    accountId: json['accountId'] as String?,
    sharedContractId: json['sharedContractId'] as String?,
    depositSettled: json['depositSettled'] as bool? ?? false,
    ended: json['ended'] as bool? ?? false,
    payments: (json['payments'] as List<dynamic>? ?? const []).map((item) => RentPayment.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
    createdAt: json['createdAt'] == null ? null : DateTime.tryParse(json['createdAt'] as String),
    updatedAt: json['updatedAt'] == null ? null : DateTime.tryParse(json['updatedAt'] as String),
  );
}

/// عدد الأشهر المشمولة بين تاريخين (شامل الطرفين) — عقد من 1 ك2 حتى
/// 31 ك1 = 12 شهراً.
int monthsBetween(DateTime start, DateTime end) {
  if (end.isBefore(start)) return 0;
  return (end.year - start.year) * 12 + end.month - start.month + 1;
}

DateTime rentDueDate(DateTime period, int dueDay) {
  final lastDay = DateTime(period.year, period.month + 1, 0).day;
  return DateTime(period.year, period.month, dueDay.clamp(1, lastDay));
}

/// يولّد دفعة لكل شهر بين [start] و[end] — الدفعات الموجودة أصلاً
/// بـ[existing] (نفس الشهر) تبقى كما هي، حتى ما ينمحي تسجيل دفع سابق
/// لما يتعدّل العقد أو يتجدّد.
List<RentPayment> generateRentSchedule({required DateTime start, required DateTime end, required int dueDay, required double amount, required String Function() newId, List<RentPayment> existing = const []}) {
  final result = <RentPayment>[];
  final months = monthsBetween(start, end);
  for (var index = 0; index < months; index++) {
    final period = DateTime(start.year, start.month + index);
    final current = existing.where((item) => item.period.year == period.year && item.period.month == period.month).firstOrNull;
    if (current != null) {
      result.add(current.isSettledLocally ? current : current.copyWith(amount: amount, dueDate: rentDueDate(period, dueDay)));
    } else {
      result.add(RentPayment(id: newId(), period: period, dueDate: rentDueDate(period, dueDay), amount: amount));
    }
  }
  return result;
}

/// ملخّص لوحة الإيجارات (T2) لشهر معيّن.
class RentMonthSummary {
  const RentMonthSummary({required this.total, required this.paid, required this.due, required this.late});
  final double total;
  final double paid;
  final double due;
  final double late;

  static RentMonthSummary compute(Iterable<RentContract> contracts, DateTime now) {
    var total = 0.0, paid = 0.0, due = 0.0, late = 0.0;
    for (final contract in contracts) {
      for (final payment in contract.payments) {
        final status = payment.statusAt(now);
        final inMonth = payment.period.year == now.year && payment.period.month == now.month;
        if (inMonth) total += payment.amount;
        if (status == RentPaymentStatus.late) {
          late += payment.amount;
        } else if (inMonth && (status == RentPaymentStatus.paid)) {
          paid += payment.paidAmount ?? payment.amount;
        } else if (inMonth) {
          due += payment.amount;
        }
      }
    }
    return RentMonthSummary(total: total, paid: paid, due: due, late: late);
  }
}

/// إحصائيات سنة كاملة (T12).
class RentYearStats {
  const RentYearStats({required this.year, required this.collectedByMonth, required this.lateByMonth, required this.landlordIncome, required this.tenantExpense, required this.currentlyLate, required this.collectionRate, required this.monthlyAverage});
  final int year;
  final List<double> collectedByMonth;
  final List<double> lateByMonth;
  final double landlordIncome;
  final double tenantExpense;
  final double currentlyLate;
  final double collectionRate;
  final double monthlyAverage;
  double get net => landlordIncome - tenantExpense;

  static RentYearStats compute(Iterable<RentContract> contracts, int year, DateTime now) {
    final collected = List<double>.filled(12, 0);
    final lateBy = List<double>.filled(12, 0);
    var landlordIncome = 0.0, tenantExpense = 0.0, currentlyLate = 0.0, expectedToDate = 0.0, collectedToDate = 0.0;
    for (final contract in contracts) {
      for (final payment in contract.payments) {
        final status = payment.statusAt(now);
        if (contract.isLandlord && status == RentPaymentStatus.late) currentlyLate += payment.amount;
        if (payment.period.year != year) continue;
        final month = payment.period.month - 1;
        final paidValue = payment.isSettledLocally ? (payment.paidAmount ?? payment.amount) : 0.0;
        if (contract.isLandlord) {
          landlordIncome += paidValue;
          collected[month] += paidValue;
          if (status == RentPaymentStatus.late) lateBy[month] += payment.amount;
          if (!payment.dueDate.isAfter(now)) {
            expectedToDate += payment.amount;
            collectedToDate += paidValue;
          }
        } else {
          tenantExpense += paidValue;
        }
      }
    }
    final monthsWithIncome = collected.where((value) => value > 0).length;
    return RentYearStats(
      year: year,
      collectedByMonth: collected,
      lateByMonth: lateBy,
      landlordIncome: landlordIncome,
      tenantExpense: tenantExpense,
      currentlyLate: currentlyLate,
      collectionRate: expectedToDate <= 0 ? 1 : (collectedToDate / expectedToDate).clamp(0, 1),
      monthlyAverage: monthsWithIncome == 0 ? 0 : landlordIncome / monthsWithIncome,
    );
  }
}
