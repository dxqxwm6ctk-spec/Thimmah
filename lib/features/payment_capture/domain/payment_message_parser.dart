/// تحليل رسائل البنوك/المحافظ (SMS أو إشعار) لعملية دفع أو إيداع — بلا
/// أي نموذج تعلّم آلي ولا اتصال خارجي، أنماط نصّية شائعة بالرسائل
/// العربية والإنجليزية بس. ممكن يخطئ، ولهيك النتيجة ما بتنسجّل مباشرة:
/// بتروح لصندوق «رسائل الدفع» والمستخدم بيأكّدها أو بيعدّلها.
library;

enum PaymentDirection { expense, income }

class ParsedPaymentMessage {
  const ParsedPaymentMessage({
    required this.amount,
    required this.direction,
    this.currency,
    this.merchant,
    this.looksLikeBill = false,
  });

  final double amount;
  final PaymentDirection direction;

  /// رمز ISO لو عرفناه (JOD، SAR…) — للعرض فقط، ما في تحويل عملات.
  final String? currency;
  final String? merchant;

  /// الرسالة فيها كلمات فواتير (كهرباء، مياه، eFAWATEERcom…) — بيرفع
  /// أولوية مطابقة فاتورة غير مدفوعة.
  final bool looksLikeBill;
}

/// يرجّع `null` لو الرسالة مش عملية مالية مؤكدة (رمز تحقق، عرض ترويجي،
/// عملية مرفوضة، أو ما فيها مبلغ واضح).
ParsedPaymentMessage? parsePaymentMessage(String raw) {
  final text = normalizePaymentText(raw);
  if (text.trim().isEmpty) return null;
  if (_otp.hasMatch(text) || _failed.hasMatch(text)) return null;

  final direction = _direction(text);
  final looksLikeBill = _bill.hasMatch(text);
  if (direction == null && !looksLikeBill) return null;

  final amount = _amount(text);
  if (amount == null) return null;

  return ParsedPaymentMessage(
    amount: amount.value,
    currency: amount.currency,
    direction: direction ?? PaymentDirection.expense,
    merchant: _merchant(text),
    looksLikeBill: looksLikeBill,
  );
}

/// أرقام هندية/فارسية → لاتينية، والفاصلة العشرية العربية → نقطة.
String normalizePaymentText(String raw) {
  final buffer = StringBuffer();
  for (final rune in raw.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + rune - 0x0660);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + rune - 0x06F0);
    } else if (rune == 0x066B) {
      buffer.write('.');
    } else if (rune == 0x066C) {
      buffer.write(',');
    } else if (rune == 0x00A0 || rune == 0x200F || rune == 0x200E) {
      buffer.write(' ');
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

final _otp = RegExp(
  r'\bOTP\b|one[- ]?time\s*(pass|code)|verification\s*code|activation\s*code|passcode|رمز\s*(ال)?تحقق|رمز\s*(ال)?تفعيل|كلمة\s*(ال)?مرور\s*لمرة|رمز\s*لمرة|الرمز\s*السري\s*المؤقت|رمز\s*التأكيد',
  caseSensitive: false,
);

final _failed = RegExp(
  r'\bdeclined\b|\bfailed\b|unsuccessful|insufficient|مرفوض|رُفضت|رفضت|تم\s*رفض|فشل|لم\s*تتم|غير\s*ناجح|رصيد\s*غير\s*كاف',
  caseSensitive: false,
);

final _debit = RegExp(
  r'\bdebit(ed)?\b|\bpurchase[ds]?\b|\bspent\b|\bpaid\b|\bpayment\b|\bwithdraw(n|al)?\b|\bPOS\b|\btransfer(red)?\s+to\b|\bcharged\b|شراء|مشتريات|خصم|سحب|دفع|مدفوع|مدين|تسديد|سداد|حوالة\s*صادرة|تحويل\s*(صادر|إلى|الى)|حولت',
  caseSensitive: false,
);

final _credit = RegExp(
  r'\bcredit(ed)?\b|\bdeposit(ed)?\b|\breceived\b|\brefund(ed)?\b|\bsalary\b|\btransfer(red)?\s+from\b|إيداع|ايداع|أودع|اودع|دائن|حوالة\s*واردة|تحويل\s*وارد|استلام|استلمت|استرداد|مرتجع|راتب',
  caseSensitive: false,
);

final _bill = RegExp(
  r'فاتور|كهرباء|مياه|مياة|الماء|إنترنت|انترنت|اتصالات|efawateer|fawateer|sadad|\bbills?\b|\butility\b',
  caseSensitive: false,
);

PaymentDirection? _direction(String text) {
  final debit = _debit.firstMatch(text);
  final credit = _credit.firstMatch(text);
  if (debit == null && credit == null) return null;
  if (credit == null) return PaymentDirection.expense;
  if (debit == null) return PaymentDirection.income;
  // الاثنين موجودين (مثلاً «تم خصم… الرصيد الدائن») — الأسبق بالنص هو الفعل.
  return debit.start <= credit.start ? PaymentDirection.expense : PaymentDirection.income;
}

/// كل رمز عملة مع رمز ISO المقابل. الترتيب مهم: الأطول قبل الأقصر.
const _currencyTokens = <String, String>{
  'JOD': 'JOD', 'SAR': 'SAR', 'AED': 'AED', 'KWD': 'KWD', 'QAR': 'QAR',
  'BHD': 'BHD', 'OMR': 'OMR', 'EGP': 'EGP', 'USD': 'USD', 'EUR': 'EUR',
  'GBP': 'GBP', 'ILS': 'ILS', 'NIS': 'ILS', 'IQD': 'IQD', 'LBP': 'LBP',
  'SYP': 'SYP', 'TRY': 'TRY', 'MAD': 'MAD', 'TND': 'TND', 'DZD': 'DZD',
  'LYD': 'LYD', 'YER': 'YER',
  'دينار أردني': 'JOD', 'دينار كويتي': 'KWD', 'دينار بحريني': 'BHD',
  'ريال سعودي': 'SAR', 'ريال قطري': 'QAR', 'ريال عماني': 'OMR',
  'درهم إماراتي': 'AED', 'جنيه مصري': 'EGP',
  'دينار': '', 'ريال': '', 'درهم': 'AED', 'جنيه': 'EGP', 'دولار': 'USD',
  'شيكل': 'ILS', 'شيقل': 'ILS', 'ليرة': '', 'يورو': 'EUR',
  'د.أ': 'JOD', 'د.ا': 'JOD', 'ر.س': 'SAR', 'د.إ': 'AED', 'د.ك': 'KWD',
  'ر.ق': 'QAR', 'ر.ع': 'OMR', 'د.ب': 'BHD', 'ج.م': 'EGP',
  r'$': 'USD', '€': 'EUR', '£': 'GBP', '₪': 'ILS',
};

final _currencyPattern = _currencyTokens.keys
    .map(RegExp.escape)
    .map((token) => RegExp(r'^[A-Z]+$').hasMatch(token) ? '\\b$token\\b' : token)
    .join('|');

const _number = r'(\d{1,3}(?:,\d{3})+(?:\.\d+)?|\d+(?:\.\d+)?)';

final _amountAfterCurrency = RegExp('($_currencyPattern)\\s*:?\\s*$_number', caseSensitive: false);
final _amountBeforeCurrency = RegExp('$_number\\s*($_currencyPattern)', caseSensitive: false);
final _amountAfterKeyword = RegExp(r'(?:بمبلغ|مبلغ|بقيمة|قيمة|amount|amt)\s*:?\s*' + _number, caseSensitive: false);

final _balanceContext = RegExp(r'رصيد|الرصيد|المتاح|متاح|balance|avail|limit|الحد', caseSensitive: false);
final _amountContext = RegExp(r'مبلغ|بقيمة|قيمة|amount|amt|\bof\b|شراء|خصم|سحب|دفع|إيداع|ايداع|purchase|debited|credited|paid|spent', caseSensitive: false);

class _AmountCandidate {
  _AmountCandidate(this.value, this.currency, this.start);
  final double value;
  final String? currency;
  final int start;
}

_AmountCandidate? _amount(String text) {
  final candidates = <_AmountCandidate>[];
  void add(String number, String? currencyToken, int start) {
    final value = double.tryParse(number.replaceAll(',', ''));
    if (value == null || value <= 0) return;
    String? code;
    if (currencyToken != null) {
      final key = _currencyTokens.keys.firstWhere((token) => token.toLowerCase() == currencyToken.toLowerCase(), orElse: () => '');
      final mapped = _currencyTokens[key];
      code = mapped == null || mapped.isEmpty ? null : mapped;
    }
    if (candidates.any((item) => item.start == start)) return;
    candidates.add(_AmountCandidate(value, code, start));
  }

  for (final match in _amountAfterCurrency.allMatches(text)) {
    add(match.group(2)!, match.group(1), match.start);
  }
  for (final match in _amountBeforeCurrency.allMatches(text)) {
    add(match.group(1)!, match.group(2), match.start);
  }
  if (candidates.isEmpty) {
    for (final match in _amountAfterKeyword.allMatches(text)) {
      add(match.group(1)!, null, match.start);
    }
  }
  if (candidates.isEmpty) return null;
  candidates.sort((a, b) => a.start.compareTo(b.start));

  String before(_AmountCandidate candidate) {
    final from = (candidate.start - 25).clamp(0, text.length);
    return text.substring(from, candidate.start);
  }

  final notBalance = candidates.where((item) => !_balanceContext.hasMatch(before(item))).toList();
  if (notBalance.isEmpty) return null;
  return notBalance.firstWhere((item) => _amountContext.hasMatch(before(item)), orElse: () => notBalance.first);
}

// `\b` بـDart بيعرف الأحرف اللاتينية بس، فحدود الكلمات العربية بالمسافات صراحة.
// الالتقاط داخل lookahead حتى ما تبلع المطابقة باقي السطر وتفوّت كلمة أدق بعدها
// («من بطاقتك … لدى كارفور»).
final _merchantArabic = RegExp(r'(?:^|\s)(?:لدى|لدي|عند|لصالح|للتاجر|التاجر|إلى|الى|في|من)\s*:?\s+(?=([^\n,،؛;:]+))');
final _merchantEnglish = RegExp(r'\b(?:at|to|from|merchant)\s*:?\s+(?=([^\n,;:]+))', caseSensitive: false);
final _merchantStop = RegExp(
  r'\s+(?:بتاريخ|تاريخ|يوم|بمبلغ|بقيمة|مبلغ|الرصيد|رصيدك|رصيد|بواسطة|ببطاقة|بطاقة|عبر|on|using|with|via|card|ref|avl|bal|balance)(?:\s|$).*$|\s+\d{1,2}[/\-.]\d{1,2}.*$|\.\s.*$',
  caseSensitive: false,
);
final _merchantRejected = RegExp(
  r'^(?:حساب|حسابك|الحساب|بطاقة|بطاقتك|البطاقة|رصيد|الرصيد|تاريخ|card|account|your|a/c|ac\b|\*|x{2,}|\d)',
  caseSensitive: false,
);

String? _merchant(String text) {
  for (final pattern in [_merchantArabic, _merchantEnglish]) {
    for (final match in pattern.allMatches(text)) {
      var candidate = match.group(1)!.replaceFirst(_merchantStop, '').trim();
      candidate = candidate.replaceAll(RegExp(r'\s+'), ' ').replaceAll(RegExp(r'[.\-]+$'), '').trim();
      if (candidate.length < 2 || _merchantRejected.hasMatch(candidate)) continue;
      final letters = candidate.replaceAll(RegExp(r'[\d\s.,\-/*#]'), '');
      if (letters.length < 2) continue;
      if (RegExp('^(?:$_currencyPattern)\$', caseSensitive: false).hasMatch(candidate)) continue;
      return candidate.length > 40 ? candidate.substring(0, 40).trim() : candidate;
    }
  }
  return null;
}
