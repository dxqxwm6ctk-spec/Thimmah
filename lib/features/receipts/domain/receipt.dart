/// بيانات فاتورة مصوَّرة — الصورة نفسها ملف على القرص، هون بس البيانات
/// الوصفية (metadata). لا تضع بايتات الصورة بـJSON أبداً؛ `imagePath`
/// مجرد مسار نصّي لملف JPEG محفوظ عبر `path_provider`.
class Receipt {
  const Receipt({
    required this.id,
    required this.imagePath,
    required this.capturedAt,
    required this.fileSizeBytes,
    this.transactionId,
    this.merchantName,
  });

  final String id;

  /// مسار الملف محلياً — `<appDocs>/receipts/<id>.jpg`.
  final String imagePath;

  /// `null` يعني فاتورة "غير مربوطة" بأي عملية بعد — الحذف من عملية
  /// بيفكّ الربط، مش بيحذف الفاتورة (تصفّح الفواتير غير المربوطة
  /// سلوك مقصود بشاشة الأرشيف).
  final String? transactionId;

  final DateTime capturedAt;

  /// اسم التاجر المستخرج من القراءة الضوئية — قد يكون فارغاً لو
  /// القراءة فشلت أو المستخدم دخل البيانات يدوياً.
  final String? merchantName;

  final int fileSizeBytes;

  Receipt copyWith({String? transactionId, bool clearTransactionId = false, String? merchantName}) => Receipt(
    id: id,
    imagePath: imagePath,
    capturedAt: capturedAt,
    fileSizeBytes: fileSizeBytes,
    transactionId: clearTransactionId ? null : (transactionId ?? this.transactionId),
    merchantName: merchantName ?? this.merchantName,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'imagePath': imagePath,
    'transactionId': transactionId,
    'capturedAt': capturedAt.toIso8601String(),
    'merchantName': merchantName,
    'fileSizeBytes': fileSizeBytes,
  };

  factory Receipt.fromJson(Map<String, dynamic> json) => Receipt(
    id: json['id'] as String,
    imagePath: json['imagePath'] as String,
    transactionId: json['transactionId'] as String?,
    capturedAt: DateTime.parse(json['capturedAt'] as String),
    merchantName: json['merchantName'] as String?,
    fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
  );
}
