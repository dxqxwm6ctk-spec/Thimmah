import 'invoice.dart';

/// تصنيف عمر فاتورة مفتوحة واحدة — أربع فئات فقط حسب فرق الأيام بين
/// موعد الاستحقاق واليوم (`now`)، لا حسب تاريخ الإصدار.
enum AgingBucket { notDue, days1To30, days31To60, over60 }

class AgingBucketSummary {
  const AgingBucketSummary({required this.bucket, required this.invoiceCount, required this.amount});
  final AgingBucket bucket;
  final int invoiceCount;
  final double amount;
}

/// يصنّف فاتورة مفتوحة واحدة لفئة عمرها بناءً على `dueDate` مقابل
/// `now`. فواتير المسودة والمسدَّدة لا تدخل تقرير الذمم المدينة أصلاً
/// (يُفترض أنها استُبعدت قبل الاستدعاء — شوف [computeAgingReport]).
AgingBucket classifyAging(DateTime dueDate, DateTime now) {
  final daysPastDue = now.difference(dueDate).inDays;
  if (daysPastDue <= 0) return AgingBucket.notDue;
  if (daysPastDue <= 30) return AgingBucket.days1To30;
  if (daysPastDue <= 60) return AgingBucket.days31To60;
  return AgingBucket.over60;
}

/// يبني تقرير الذمم المدينة كاملاً: أربع فئات مرتّبة دائماً بنفس
/// الترتيب (غير مستحقة ← 1-30 ← 31-60 ← أكثر من 60)، حتى لو فئة ما
/// فيها ولا فاتورة (مجموعها صفر). دالة نقيّة — بلا أي قراءة زمن أو
/// حالة، فقط `invoices` و`now` معطاة، لسهولة الاختبار بزمن ثابت.
///
/// [companyTaxRate] يُستعمل لحساب المبلغ الإجمالي (شامل الضريبة) لكل
/// فاتورة — نفس نسبة المنشأة الحالية، مطابقةً لبقية حسابات الفاتورة.
/// الفواتير المُستبعدة: `draft` (لسا ما صدرت) و`paid` (مسدَّدة بالكامل).
List<AgingBucketSummary> computeAgingReport(List<Invoice> invoices, DateTime now, {required double companyTaxRate}) {
  final open = invoices.where((invoice) => invoice.status == InvoiceStatus.open);
  final totals = {for (final bucket in AgingBucket.values) bucket: 0.0};
  final counts = {for (final bucket in AgingBucket.values) bucket: 0};

  for (final invoice in open) {
    final bucket = classifyAging(invoice.dueDate, now);
    totals[bucket] = totals[bucket]! + invoice.outstanding(companyTaxRate);
    counts[bucket] = counts[bucket]! + 1;
  }

  return AgingBucket.values
      .map((bucket) => AgingBucketSummary(bucket: bucket, invoiceCount: counts[bucket]!, amount: totals[bucket]!))
      .toList();
}

/// إجمالي الذمم المدينة (كل الفواتير المفتوحة غير المسدَّدة).
double totalAccountsReceivable(List<AgingBucketSummary> buckets) => buckets.fold(0, (sum, item) => sum + item.amount);

/// نسبة الذمم المتأخّرة (تجاوزت موعد الاستحقاق) من الإجمالي — 0 لو ما
/// في أي ذمم مدينة أصلاً (بدل قسمة على صفر).
double overduePercentage(List<AgingBucketSummary> buckets) {
  final total = totalAccountsReceivable(buckets);
  if (total <= 0) return 0;
  final overdue = buckets.where((item) => item.bucket != AgingBucket.notDue).fold(0.0, (sum, item) => sum + item.amount);
  return overdue / total;
}
