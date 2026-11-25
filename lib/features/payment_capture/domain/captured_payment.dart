import '../../finance/domain/finance_models.dart';
import 'payment_message_parser.dart';

/// عملية دفع/إيداع اكتُشفت من رسالة وتنتظر تأكيد المستخدم بصندوق
/// «رسائل الدفع». محفوظة على الجهاز فقط — نص الرسالة ما بيطلع لأي خادم.
class CapturedPayment {
  const CapturedPayment({
    required this.id,
    required this.fingerprint,
    required this.rawText,
    required this.receivedAt,
    required this.amount,
    required this.direction,
    this.sender,
    this.currency,
    this.merchant,
    this.looksLikeBill = false,
  });

  final String id;

  /// بصمة نص الرسالة — لمنع تكرار نفس الرسالة (الإشعار بينعاد نشره،
  /// أو أتمتة الاختصارات بتشتغل مرتين).
  final String fingerprint;
  final String rawText;
  final DateTime receivedAt;
  final double amount;
  final PaymentDirection direction;
  final String? sender;
  final String? currency;
  final String? merchant;
  final bool looksLikeBill;

  /// اسم مناسب للملاحظة/العرض: التاجر، وإلا المرسل (اسم البنك).
  String get title => (merchant?.isNotEmpty ?? false) ? merchant! : ((sender?.isNotEmpty ?? false) ? sender! : 'عملية من رسالة');

  Map<String, dynamic> toJson() => {
    'id': id,
    'fingerprint': fingerprint,
    'rawText': rawText,
    'receivedAt': receivedAt.toIso8601String(),
    'amount': amount,
    'direction': direction.name,
    'sender': sender,
    'currency': currency,
    'merchant': merchant,
    'looksLikeBill': looksLikeBill,
  };

  static CapturedPayment? tryFromJson(Map<String, dynamic> json) {
    try {
      return CapturedPayment(
        id: json['id'] as String,
        fingerprint: json['fingerprint'] as String,
        rawText: json['rawText'] as String,
        receivedAt: DateTime.parse(json['receivedAt'] as String),
        amount: (json['amount'] as num).toDouble(),
        direction: PaymentDirection.values.byName(json['direction'] as String),
        sender: json['sender'] as String?,
        currency: json['currency'] as String?,
        merchant: json['merchant'] as String?,
        looksLikeBill: json['looksLikeBill'] as bool? ?? false,
      );
    } catch (_) {
      return null;
    }
  }
}

/// بصمة ثابتة بين التشغيلات (مش `String.hashCode` اللي ممكن يتغيّر):
/// FNV-1a على النص بعد توحيد المسافات.
String paymentFingerprint(String rawText) {
  final normalized = normalizePaymentText(rawText).replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();
  var hash = 0x811c9dc5;
  for (final unit in normalized.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return '${hash.toRadixString(16)}-${normalized.length}';
}

/// أقرب فاتورة غير مدفوعة لهالعملية — بالمبلغ (هامش 1%) أو باسم الفاتورة
/// داخل نص الرسالة، مع أفضلية لتاريخ استحقاق قريب. `null` لو ما في
/// تطابق مقنع؛ المستخدم بيقدر يختار فاتورة يدوياً بكل الأحوال.
Bill? matchUnpaidBill(CapturedPayment payment, List<Bill> bills) {
  if (payment.direction != PaymentDirection.expense) return null;
  final text = normalizePaymentText(payment.rawText).toLowerCase();
  Bill? best;
  var bestScore = 0;
  for (final bill in bills) {
    if (bill.paid) continue;
    var score = 0;
    final tolerance = bill.amount * 0.01 < 0.01 ? 0.01 : bill.amount * 0.01;
    final amountMatches = (bill.amount - payment.amount).abs() <= tolerance;
    if (amountMatches) score += 3;
    final nameTokens = bill.name.toLowerCase().split(RegExp(r'\s+')).where((token) => token.length >= 3);
    final nameMatches = nameTokens.any(text.contains);
    if (nameMatches) score += 2;
    if (!amountMatches && !nameMatches) continue;
    if (payment.looksLikeBill) score += 1;
    final days = bill.dueDate.difference(payment.receivedAt).inDays.abs();
    if (days <= 20) score += 1;
    if (score > bestScore) {
      bestScore = score;
      best = bill;
    }
  }
  return bestScore >= 3 ? best : null;
}
