/// استخراج بنود فاتورة من نص OCR خام (راجع S7 «تقسيم حسب الفاتورة») —
/// نفس فلسفة `parseReceiptText` بميزة الفواتير: أنماط نصّية شائعة بلا
/// أي نموذج تعلّم آلي، قد يخطئ، ولهذا كل بند يضل قابلاً للتعديل اليدوي
/// (حذف/تعديل مبلغ) بالشاشة قبل التأكيد — لا يُعتمد عليه بلا مراجعة.
class ParsedReceiptItem {
  const ParsedReceiptItem({required this.label, required this.amount});
  final String label;
  final double amount;
}

class ParsedReceiptItems {
  const ParsedReceiptItems({this.items = const [], this.taxAndService, this.total});
  final List<ParsedReceiptItem> items;
  final double? taxAndService;
  final double? total;
}

final _amountAtEndRegex = RegExp(r'([\d]+[.,]\d{1,2})\s*$');
final _skipKeywords = ['المجموع', 'الإجمالي', 'اجمالي', 'الاجمالي', 'total', 'subtotal', 'grand total', 'شكراً', 'thank', 'تاريخ', 'date', 'فاتورة', 'invoice', 'receipt', 'رقم', 'no.', 'table', 'طاولة', 'cashier', 'كاشير'];
final _taxKeywords = ['ضريبة', 'خدمة', 'tax', 'vat', 'service'];
final _totalKeywords = ['المجموع', 'الإجمالي', 'اجمالي', 'الاجمالي', 'total', 'grand total'];

/// يحلّل نص OCR خام ويرجّع بنوداً مرشَّحة + ضريبة/خدمة + المجموع لو
/// انقرأوا. سطر بصيغة "نص ... رقم.رقمان" يُعتبر بنداً محتملاً، إلا لو
/// طابق كلمة مفتاحية معروفة (مجموع، ضريبة، تاريخ...).
ParsedReceiptItems parseReceiptItems(String rawText) {
  final lines = rawText.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty).toList();
  final items = <ParsedReceiptItem>[];
  double? tax;
  double? total;

  for (final line in lines) {
    final match = _amountAtEndRegex.firstMatch(line);
    if (match == null) continue;
    final amount = double.tryParse(match.group(1)!.replaceAll(',', '.'));
    if (amount == null || amount <= 0) continue;
    final label = line.substring(0, match.start).trim();
    if (label.isEmpty) continue;
    final lower = line.toLowerCase();

    if (_totalKeywords.any((keyword) => lower.contains(keyword))) {
      total ??= amount;
      continue;
    }
    if (_taxKeywords.any((keyword) => lower.contains(keyword))) {
      tax = (tax ?? 0) + amount;
      continue;
    }
    if (_skipKeywords.any((keyword) => lower.contains(keyword))) continue;
    // بند حقيقي محتمل: نص فيه حروف حقيقية (مش أرقام/رموز بس)، ومبلغ
    // معقول (أقل من المجموع النهائي لو انعرف، حتى ما ناخد المجموع
    // نفسه غلطاً كبند).
    final lettersOnly = label.replaceAll(RegExp(r'[\d\s.,\-/()]'), '');
    if (lettersOnly.length < 2) continue;
    if (total != null && amount >= total) continue;
    items.add(ParsedReceiptItem(label: label, amount: amount));
  }

  return ParsedReceiptItems(items: items, taxAndService: tax, total: total);
}
