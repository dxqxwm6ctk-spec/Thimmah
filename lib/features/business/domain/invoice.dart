/// بند واحد بفاتورة ضريبية — المجموع الفرعي للبند محسوب دائماً
/// (كمية × سعر الوحدة)، لا يُخزَّن كحقل مستقل.
class InvoiceLineItem {
  const InvoiceLineItem({required this.description, required this.quantity, required this.unitPrice});

  final String description;
  final double quantity;
  final double unitPrice;

  double get lineTotal => quantity * unitPrice;

  Map<String, dynamic> toJson() => {'description': description, 'quantity': quantity, 'unitPrice': unitPrice};

  factory InvoiceLineItem.fromJson(Map<String, dynamic> json) => InvoiceLineItem(
    description: json['description'] as String? ?? '',
    quantity: (json['quantity'] as num? ?? 0).toDouble(),
    unitPrice: (json['unitPrice'] as num? ?? 0).toDouble(),
  );
}

/// دفعة محصَّلة مقابل فاتورة واحدة — جزئية أو كاملة. مرتبطة بفاتورة
/// محدّدة عمداً (لا بالعميل مباشرة)، حتى يبقى واضح أي فاتورة انسدّدت
/// وأيها لسا مفتوحة، مطابقةً لبنية `DebtTransaction` (مبلغ + ملاحظة +
/// تاريخ) بالوضع الفردي.
class PaymentRecord {
  const PaymentRecord({required this.id, required this.amount, required this.collectedAt, this.note = ''});

  final String id;
  final double amount;
  final DateTime collectedAt;
  final String note;

  Map<String, dynamic> toJson() => {'id': id, 'amount': amount, 'collectedAt': collectedAt.toIso8601String(), 'note': note};

  factory PaymentRecord.fromJson(Map<String, dynamic> json) => PaymentRecord(
    id: json['id'] as String,
    amount: (json['amount'] as num? ?? 0).toDouble(),
    collectedAt: DateTime.tryParse(json['collectedAt'] as String? ?? '') ?? DateTime.now(),
    note: json['note'] as String? ?? '',
  );
}

enum InvoiceStatus { draft, open, paid }

class Invoice {
  Invoice({
    required this.id,
    required this.customerId,
    required this.invoiceNumber,
    required this.issuedAt,
    required this.dueDate,
    required this.lineItems,
    this.status = InvoiceStatus.draft,
    this.reminderEnabled = false,
    this.paidAt,
    List<PaymentRecord>? payments,
  }) : payments = payments ?? [];

  final String id;
  final String customerId;
  final String invoiceNumber;
  final DateTime issuedAt;
  final DateTime dueDate;
  final List<InvoiceLineItem> lineItems;
  InvoiceStatus status;
  bool reminderEnabled;

  /// وقت التسديد الكامل — `null` طول ما الفاتورة مفتوحة أو مسودة.
  DateTime? paidAt;

  /// دفعات محصَّلة (جزئية أو مؤدية للتسديد الكامل) مقابل هذه الفاتورة.
  final List<PaymentRecord> payments;

  double get subtotal => lineItems.fold(0, (sum, item) => sum + item.lineTotal);

  /// **لا تُخزَّن نسبة الضريبة على مستوى الفاتورة إطلاقاً** — تُمرَّر
  /// دائماً من نسبة ضريبة المبيعات المسجّلة بملف المنشأة وقت الحساب.
  double taxAmount(double companyTaxRate) => subtotal * companyTaxRate;
  double total(double companyTaxRate) => subtotal + taxAmount(companyTaxRate);

  double get paidAmount => payments.fold(0, (sum, payment) => sum + payment.amount);

  /// المتبقي غير المحصَّل — يعتمد على نسبة الضريبة الحالية للمنشأة
  /// (لا نسبة وقت الإصدار)، تماشياً مع كون الضريبة غير مخزّنة بالفاتورة.
  double outstanding(double companyTaxRate) => (total(companyTaxRate) - paidAmount).clamp(0, double.infinity);

  bool get isFullySettled => status == InvoiceStatus.paid;

  /// متأخّرة: مفتوحة (ليست مسودة ولا مسدَّدة) وتجاوز موعد استحقاقها
  /// اليوم — محسوبة حيّاً من `dueDate` مقابل `now`، لا عَلَمًا مخزَّناً.
  bool isOverdue(DateTime now) => status == InvoiceStatus.open && dueDate.isBefore(now);

  int daysOverdue(DateTime now) => isOverdue(now) ? now.difference(dueDate).inDays : 0;

  Invoice copyWith({InvoiceStatus? status, bool? reminderEnabled, DateTime? paidAt, bool clearPaidAt = false, List<PaymentRecord>? payments}) => Invoice(
    id: id,
    customerId: customerId,
    invoiceNumber: invoiceNumber,
    issuedAt: issuedAt,
    dueDate: dueDate,
    lineItems: lineItems,
    status: status ?? this.status,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
    payments: payments ?? this.payments,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'customerId': customerId,
    'invoiceNumber': invoiceNumber,
    'issuedAt': issuedAt.toIso8601String(),
    'dueDate': dueDate.toIso8601String(),
    'lineItems': lineItems.map((item) => item.toJson()).toList(),
    'status': status.name,
    'reminderEnabled': reminderEnabled,
    'paidAt': paidAt?.toIso8601String(),
    'payments': payments.map((item) => item.toJson()).toList(),
  };

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
    id: json['id'] as String,
    customerId: json['customerId'] as String,
    invoiceNumber: json['invoiceNumber'] as String? ?? '',
    issuedAt: DateTime.tryParse(json['issuedAt'] as String? ?? '') ?? DateTime.now(),
    dueDate: DateTime.tryParse(json['dueDate'] as String? ?? '') ?? DateTime.now(),
    lineItems: (json['lineItems'] as List<dynamic>? ?? const [])
        .map((item) => InvoiceLineItem.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList(),
    status: InvoiceStatus.values.byName(json['status'] as String? ?? 'draft'),
    reminderEnabled: json['reminderEnabled'] as bool? ?? false,
    paidAt: json['paidAt'] == null ? null : DateTime.tryParse(json['paidAt'] as String),
    payments: (json['payments'] as List<dynamic>? ?? const [])
        .map((item) => PaymentRecord.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList(),
  );
}
