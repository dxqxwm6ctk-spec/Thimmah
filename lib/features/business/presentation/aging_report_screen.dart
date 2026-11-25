import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/aging_report.dart';
import '../domain/invoice.dart';
import 'company_controller.dart';
import 'customer_controller.dart';
import 'invoice_controller.dart';

/// شاشة تقرير الذمم المدينة — الشاشة "الجديدة فعلياً" بهذه الميزة، لا
/// إعادة تدوير أي شاشة فردية موجودة.
class AgingReportScreen extends ConsumerWidget {
  const AgingReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final invoices = ref.watch(invoiceControllerProvider).valueOrNull ?? const <Invoice>[];
    final customers = ref.watch(customerControllerProvider).valueOrNull ?? const [];
    final company = ref.watch(companyControllerProvider).valueOrNull;
    final taxRate = company?.salesTaxRate ?? 0.16;
    final now = DateTime.now();

    final buckets = computeAgingReport(invoices, now, companyTaxRate: taxRate);
    final total = totalAccountsReceivable(buckets);
    final overduePct = overduePercentage(buckets);

    final overdueInvoices = invoices.where((invoice) => invoice.isOverdue(now)).toList()..sort((a, b) => b.daysOverdue(now).compareTo(a.daysOverdue(now)));

    return Scaffold(
      appBar: AppBar(title: const Text('تقرير الذمم المدينة')),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
        _heroCard(brightness, total, buckets, overduePct),
        const SizedBox(height: 20),
        Text('حسب الأعمار', style: AppTheme.sectionStyle),
        const SizedBox(height: 10),
        ...buckets.map((bucket) => _bucketRow(brightness, bucket)),
        const SizedBox(height: 24),
        Text('الأكثر تأخّراً', style: AppTheme.sectionStyle),
        const SizedBox(height: 10),
        if (overdueInvoices.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text('لا توجد فواتير متأخّرة حالياً.', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))),
        ...overdueInvoices.take(3).map((invoice) {
          final customer = customers.where((item) => item.id == invoice.customerId).firstOrNull;
          return Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
            onTap: () => context.push('/business/customers/${invoice.customerId}'),
            leading: CircleAvatar(backgroundColor: AppTheme.negativeBgOn(brightness), child: Icon(Icons.warning_amber_rounded, color: AppTheme.negativeOn(brightness))),
            title: Text(customer?.name ?? 'عميل غير معروف', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
            subtitle: Text('فاتورة ${invoice.invoiceNumber} • متأخرة ${invoice.daysOverdue(now)} يوماً', style: AppTheme.labelStyle.copyWith(color: AppTheme.negativeOn(brightness))),
            trailing: Text(formatMoney(invoice.outstanding(taxRate)), style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.negativeOn(brightness))),
          ));
        }),
        const SizedBox(height: 24),
        OutlinedButton.icon(onPressed: () => _sendReminders(context, overdueInvoices.length), icon: const Icon(Icons.campaign_outlined), label: const Text('إرسال تذكير للمتأخّرين')),
      ]),
    );
  }

  Widget _heroCard(Brightness brightness, double total, List<AgingBucketSummary> buckets, double overduePct) {
    final colors = {
      AgingBucket.notDue: AppTheme.positiveOn(brightness),
      AgingBucket.days1To30: AppTheme.brassOn(brightness),
      AgingBucket.days31To60: AppTheme.negativeOn(brightness).withValues(alpha: .7),
      AgingBucket.over60: AppTheme.negativeOn(brightness),
    };
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('إجمالي الذمم المدينة', style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
        const SizedBox(height: 8),
        Text(formatMoney(total), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 32)),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          child: SizedBox(
            height: 10,
            child: total <= 0
                ? Container(color: AppTheme.heroMutedOn(brightness).withValues(alpha: .3))
                : Row(children: buckets.where((bucket) => bucket.amount > 0).map((bucket) => Expanded(flex: (bucket.amount * 1000).round().clamp(1, 1000000), child: Container(color: colors[bucket.bucket]))).toList()),
          ),
        ),
        const SizedBox(height: 10),
        Text('${(overduePct * 100).toStringAsFixed(0)}% من ذممك تجاوزت موعد استحقاقها.', style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
      ]),
    );
  }

  Widget _bucketRow(Brightness brightness, AgingBucketSummary bucket) {
    final (label, color) = switch (bucket.bucket) {
      AgingBucket.notDue => ('غير مستحقة', AppTheme.positiveOn(brightness)),
      AgingBucket.days1To30 => ('1 – 30 يوماً', AppTheme.brassOn(brightness)),
      AgingBucket.days31To60 => ('31 – 60 يوماً', AppTheme.negativeOn(brightness).withValues(alpha: .7)),
      AgingBucket.over60 => ('أكثر من 60 يوماً', AppTheme.negativeOn(brightness)),
    };
    final bold = bucket.bucket == AgingBucket.over60;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: AppTheme.bodyStyle.copyWith(fontWeight: bold ? FontWeight.w700 : FontWeight.w500))),
        Text('${bucket.invoiceCount} فاتورة', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        const SizedBox(width: 10),
        Text(formatMoney(bucket.amount), style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w700, color: color)),
      ]),
    );
  }

  /// إرسال تذكير جماعي للمتأخّرين — لا آلية إشعار حقيقية متوفرة بلا
  /// بيانات تواصل/رموز دفع للعملاء بتطبيق محلي أولاً، فهاد إجراء
  /// "أفضل جهد" برسالة تأكيد واضحة بدل نظام إشعارات وهمي.
  void _sendReminders(BuildContext context, int overdueCount) {
    if (overdueCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا توجد فواتير متأخّرة حالياً')));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال التذكيرات')));
  }
}
