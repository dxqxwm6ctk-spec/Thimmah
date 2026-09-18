import 'finance_models.dart';

/// يقترح تصنيفاً لعملية جديدة بناءً على عمليات سابقة بنفس النوع لها
/// نفس ملاحظة نصياً — لا اتصال خارجي، لا نموذج تعلّم آلي، فقط تطابق نصوص
/// محلي. الاقتراح قابل للتجاهل دايماً؛ المستخدم يقدر يختار تصنيفاً غيره.
///
/// المطابقة: نطبّع الملاحظة (نزيل المسافات الزائدة، نوحّد حالة الأحرف)
/// ونعتبرها "نفس الوصف" لو تطابقت حرفياً بعد التطبيع. هذا متعمّد أبسط من
/// مطابقة ضبابية (fuzzy) — أي التباس بمطابقة تقريبية أخطر من عدم اقتراح شي.
String? suggestCategoryFor({required String note, required FinanceTransactionType type, required List<FinanceTransaction> history, int minOccurrences = 2}) {
  final normalized = _normalize(note);
  if (normalized.isEmpty) return null;

  final counts = <String, int>{};
  for (final transaction in history) {
    if (transaction.type != type) continue;
    if (_normalize(transaction.note) != normalized) continue;
    counts.update(transaction.categoryId, (value) => value + 1, ifAbsent: () => 1);
  }
  if (counts.isEmpty) return null;

  final sorted = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  final best = sorted.first;
  return best.value >= minOccurrences ? best.key : null;
}

String _normalize(String value) => value.trim().toLowerCase();
