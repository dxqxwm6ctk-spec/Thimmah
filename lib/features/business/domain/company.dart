/// ملف تعريف المنشأة — سجل واحد فقط لكل تنصيب محلي (الوضع التجاري
/// بيفترض منشأة واحدة، لا قائمة منشآت). يظهر هالسجل على كل فاتورة
/// ضريبية وكشف حساب يُصدَر.
class Company {
  Company({
    required this.id,
    required this.name,
    this.logoPath,
    this.taxId,
    this.commercialRegistration,
    this.sector,
    this.currency = 'JOD',
    this.salesTaxRate = 0.16,
    this.nextInvoiceNumber = 1,
  });

  final String id;
  String name;

  /// مسار ملف الشعار محلياً — نفس أسلوب `Receipt.imagePath`، لا صورة
  /// مضمّنة بالـJSON.
  String? logoPath;

  /// الرقم الضريبي الخاص بالمنشأة نفسها — منفصل عن الرقم الضريبي
  /// الخاص بكل عميل/مورّد على حدة (`Customer.taxId`).
  String? taxId;
  String? commercialRegistration;
  String? sector;
  String currency;

  /// نسبة ضريبة المبيعات — تُسحب دائماً من هون عند حساب أي فاتورة،
  /// وليست قابلة للتعديل على مستوى الفاتورة نفسها.
  double salesTaxRate;

  /// عدّاد بسيط متصاعد لترقيم الفواتير تلقائياً (INV-0001، INV-0002...).
  int nextInvoiceNumber;

  Company copyWith({
    String? name,
    String? logoPath,
    bool clearLogoPath = false,
    String? taxId,
    bool clearTaxId = false,
    String? commercialRegistration,
    bool clearCommercialRegistration = false,
    String? sector,
    bool clearSector = false,
    String? currency,
    double? salesTaxRate,
    int? nextInvoiceNumber,
  }) => Company(
    id: id,
    name: name ?? this.name,
    logoPath: clearLogoPath ? null : (logoPath ?? this.logoPath),
    taxId: clearTaxId ? null : (taxId ?? this.taxId),
    commercialRegistration: clearCommercialRegistration ? null : (commercialRegistration ?? this.commercialRegistration),
    sector: clearSector ? null : (sector ?? this.sector),
    currency: currency ?? this.currency,
    salesTaxRate: salesTaxRate ?? this.salesTaxRate,
    nextInvoiceNumber: nextInvoiceNumber ?? this.nextInvoiceNumber,
  );

  /// رقم الفاتورة التالي كنص جاهز (مثال: "INV-0412")، بلا تعديل العدّاد.
  String formatInvoiceNumber(int number) => 'INV-${number.toString().padLeft(4, '0')}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'logoPath': logoPath,
    'taxId': taxId,
    'commercialRegistration': commercialRegistration,
    'sector': sector,
    'currency': currency,
    'salesTaxRate': salesTaxRate,
    'nextInvoiceNumber': nextInvoiceNumber,
  };

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    id: json['id'] as String,
    name: json['name'] as String,
    logoPath: json['logoPath'] as String?,
    taxId: json['taxId'] as String?,
    commercialRegistration: json['commercialRegistration'] as String?,
    sector: json['sector'] as String?,
    currency: json['currency'] as String? ?? 'JOD',
    salesTaxRate: (json['salesTaxRate'] as num? ?? 0.16).toDouble(),
    nextInvoiceNumber: json['nextInvoiceNumber'] as int? ?? 1,
  );
}
