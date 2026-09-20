/// استخراج بسيط للحقول (تاجر/تاريخ/مجموع) من نص خام رجعه ML Kit —
/// بلا أي نموذج تعلّم آلي، فقط أنماط نصّية شائعة بإيصالات عربية/إنجليزية.
/// أفضل ما نقدر عليه من نص مسطّح بلا تخطيط (layout) — قد يخطئ، ولهذا
/// كل حقل يضل قابلاً للتعديل اليدوي بشاشة المراجعة.
class ParsedReceipt {
  const ParsedReceipt({this.merchantName, this.total, this.date});
  final String? merchantName;
  final double? total;
  final DateTime? date;

  /// عدد الحقول اللي انقرأت من أصل 5 (تاجر/تاريخ/مجموع/ضريبة/فئة) —
  /// الضريبة والفئة دايماً غير مقروءتين هون (بينضافوا بشاشة المراجعة
  /// من منطق منفصل)، فهاد العدّاد الجزء اللي مصدره القراءة الضوئية فقط.
  int get fieldsRead => (merchantName != null && merchantName!.isNotEmpty ? 1 : 0) + (total != null ? 1 : 0) + (date != null ? 1 : 0);
}

final _totalKeywords = ['المجموع', 'الإجمالي', 'اجمالي', 'الاجمالي', 'total', 'grand total', 'amount due'];
final _totalLineRegex = RegExp(r'([\d]+[.,]?\d{0,2})\s*$');
final _dateRegex = RegExp(r'(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})');

/// يحلّل نص OCR الخام ويرجّع أفضل تخمين للحقول الأساسية.
ParsedReceipt parseReceiptText(String rawText) {
  final lines = rawText.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty).toList();
  if (lines.isEmpty) return const ParsedReceipt();

  final merchant = _guessMerchant(lines);
  final total = _guessTotal(lines);
  final date = _guessDate(lines);
  return ParsedReceipt(merchantName: merchant, total: total, date: date);
}

/// التاجر غالباً أوّل سطر فيه نص حقيقي (مو أرقام بس) بأعلى الإيصال —
/// العنوان أو رقم الهاتف عادة بيجي بعده.
String? _guessMerchant(List<String> lines) {
  for (final line in lines.take(5)) {
    final lettersOnly = line.replaceAll(RegExp(r'[\d\s.,\-/]'), '');
    if (lettersOnly.length >= 2) return line;
  }
  return null;
}

double? _guessTotal(List<String> lines) {
  for (final line in lines.reversed) {
    final lower = line.toLowerCase();
    if (_totalKeywords.any((keyword) => lower.contains(keyword))) {
      final match = _totalLineRegex.firstMatch(line);
      if (match != null) {
        final value = double.tryParse(match.group(1)!.replaceAll(',', '.'));
        if (value != null && value > 0) return value;
      }
    }
  }
  return null;
}

DateTime? _guessDate(List<String> lines) {
  for (final line in lines) {
    final match = _dateRegex.firstMatch(line);
    if (match == null) continue;
    final a = int.tryParse(match.group(1)!);
    final b = int.tryParse(match.group(2)!);
    var year = int.tryParse(match.group(3)!);
    if (a == null || b == null || year == null) continue;
    if (year < 100) year += 2000;
    // نفترض يوم/شهر (الشائع محلياً) — لو الشهر أكبر من 12 نعكس الترتيب.
    var day = a;
    var month = b;
    if (month > 12 && day <= 12) {
      final swap = day;
      day = month;
      month = swap;
    }
    if (month < 1 || month > 12 || day < 1 || day > 31) continue;
    try {
      return DateTime(year, month, day);
    } catch (_) {
      continue;
    }
  }
  return null;
}
