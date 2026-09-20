import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/customer.dart';
import '../domain/invoice.dart';
import 'company_controller.dart';
import 'customer_controller.dart';
import 'invoice_controller.dart';
import 'invoice_form_sheet.dart';

/// الشاشة الرئيسية بالوضع التجاري — تحل محل `DashboardScreen` عند
/// `AccountMode.business` (شوف الشرط بـ`/home` بـapp_router.dart).
///
/// **حساب "صافي مركز المنشأة"**: هذا التطبيق محلي أولاً وما عنده نظام
/// حسابات نقدية فعلي بالوضع التجاري (بخلاف الوضع الفردي اللي عنده
/// `Account` model). فبدل اختلاق رقم "نقد" وهمي، منستعمل 0 كنقد
/// ونحسب الصافي كـ(ذمم العملاء المفتوحة − ذمم الموردين المفتوحة) فقط.
/// لو أُضيف لاحقاً نظام حسابات نقدية حقيقي للمنشأة، بيصير سهل ربطه هون.
class CompanyHomeScreen extends ConsumerWidget {
  const CompanyHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final hideAmounts = ref.watch(settingsControllerProvider).hideAmounts;
    final company = ref.watch(companyControllerProvider).valueOrNull;
    final customers = ref.watch(customerControllerProvider).valueOrNull ?? const <Customer>[];
    final invoices = ref.watch(invoiceControllerProvider).valueOrNull ?? const <Invoice>[];
    final taxRate = company?.salesTaxRate ?? 0.16;
    final now = DateTime.now();

    const cash = 0.0; // لا نظام حسابات نقدية مخصّص للوضع التجاري بعد — شوف التوثيق أعلاه.
    final receivables = invoices.where((invoice) => invoice.status == InvoiceStatus.open && _customerType(customers, invoice.customerId) == CustomerType.customer).fold(0.0, (sum, invoice) => sum + invoice.outstanding(taxRate));
    final payables = invoices.where((invoice) => invoice.status == InvoiceStatus.open && _customerType(customers, invoice.customerId) == CustomerType.vendor).fold(0.0, (sum, invoice) => sum + invoice.outstanding(taxRate));
    final netPosition = cash + receivables - payables;

    final overdueInvoices = invoices.where((invoice) => invoice.isOverdue(now)).toList();
    final overdueTotal = overdueInvoices.fold(0.0, (sum, invoice) => sum + invoice.outstanding(taxRate));

    final recentInvoices = [...invoices]..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showInvoiceFormSheet(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('فاتورة جديدة'),
      ),
      body: SafeArea(
        child: AppPage(
          title: company?.name ?? 'منشأتي',
          subtitle: 'الرئيسية',
          actions: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusPill), border: Border.all(color: AppTheme.proBorderOn(brightness))),
              child: Text('أعمال', style: AppTheme.labelStyle.copyWith(color: AppTheme.brassOn(brightness), fontWeight: FontWeight.w700, fontSize: 11)),
            ),
            IconButton(onPressed: () => ref.read(settingsControllerProvider.notifier).setHideAmounts(!hideAmounts), icon: Icon(hideAmounts ? Icons.visibility_off_outlined : Icons.visibility_outlined)),
            IconButton(onPressed: () => context.push('/settings'), icon: const Icon(Icons.settings_outlined)),
          ],
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 110), children: [
            _heroCard(brightness, netPosition, hideAmounts),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _statTile('النقد', cash, AppTheme.neutralOn(brightness), AppTheme.neutralBgOn(brightness), hideAmounts, Icons.account_balance_wallet_outlined, brightness)),
              const SizedBox(width: 12),
              Expanded(child: _statTile('مدينة', receivables, AppTheme.positiveOn(brightness), AppTheme.positiveBgOn(brightness), hideAmounts, Icons.arrow_downward_rounded, brightness)),
              const SizedBox(width: 12),
              Expanded(child: _statTile('دائنة', payables, AppTheme.negativeOn(brightness), AppTheme.negativeBgOn(brightness), hideAmounts, Icons.arrow_upward_rounded, brightness)),
            ]),
            if (overdueInvoices.isNotEmpty) ...[
              const SizedBox(height: 16),
              _overdueBanner(context, brightness, overdueInvoices.length, overdueTotal),
            ],
            const SizedBox(height: 20),
            Text('آخر الفواتير', style: AppTheme.sectionStyle),
            const SizedBox(height: 10),
            if (recentInvoices.isEmpty) Padding(padding: const EdgeInsets.all(20), child: Center(child: Text('لا توجد فواتير بعد — أنشئ أول فاتورة من الزر أدناه.', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))))),
            ...recentInvoices.take(6).map((invoice) => _invoiceTile(context, brightness, invoice, customers, taxRate)),
          ]),
        ),
      ),
    );
  }

  CustomerType? _customerType(List<Customer> customers, String customerId) => customers.where((item) => item.id == customerId).firstOrNull?.type;

  Widget _heroCard(Brightness brightness, double netPosition, bool hideAmounts) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('صافي مركز المنشأة', style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
      const SizedBox(height: 8),
      Text(formatMoney(netPosition, hide: hideAmounts), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 32)),
      const SizedBox(height: 6),
      Text('النقد، زائد ذمم العملاء، ناقص ذمم الموردين.', style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness), fontSize: 12)),
    ]),
  );

  Widget _statTile(String title, double value, Color color, Color tintBg, bool hideAmounts, IconData icon, Brightness brightness) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: tintBg, borderRadius: BorderRadius.circular(AppTheme.radiusInput)), child: Icon(icon, color: color, size: 18)),
    const SizedBox(height: 12),
    Text(title, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
    const SizedBox(height: 6),
    Text(formatMoney(value, hide: hideAmounts), style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
  ])));

  Widget _overdueBanner(BuildContext context, Brightness brightness, int count, double total) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppTheme.dangerBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard), border: Border.all(color: AppTheme.dangerBorderOn(brightness))),
    child: Row(children: [
      Icon(Icons.warning_amber_rounded, color: AppTheme.negativeOn(brightness)),
      const SizedBox(width: 10),
      Expanded(child: Text('$count فاتورة متأخرة بقيمة ${formatMoney(total)}', style: AppTheme.bodyStyle.copyWith(color: AppTheme.dangerTextSubtle, fontWeight: FontWeight.w600, fontSize: 13))),
      TextButton(onPressed: () => context.push('/business/aging-report'), child: const Text('عرض التقرير')),
    ]),
  );

  Widget _invoiceTile(BuildContext context, Brightness brightness, Invoice invoice, List<Customer> customers, double taxRate) {
    final customer = customers.where((item) => item.id == invoice.customerId).firstOrNull;
    final now = DateTime.now();
    final color = invoice.status == InvoiceStatus.paid ? AppTheme.textMutedOn(brightness) : (invoice.isOverdue(now) ? AppTheme.negativeOn(brightness) : AppTheme.neutralOn(brightness));
    return ListTile(
      onTap: () => context.push('/business/customers/${invoice.customerId}'),
      contentPadding: const EdgeInsets.symmetric(vertical: 2),
      leading: CircleAvatar(backgroundColor: color.withValues(alpha: .16), child: Icon(Icons.receipt_long_outlined, color: color)),
      title: Text(customer?.name ?? invoice.invoiceNumber, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${invoice.invoiceNumber} • ${formatDate(invoice.issuedAt)}'),
      trailing: Text(formatMoney(invoice.total(taxRate)), style: TextStyle(color: color, fontWeight: FontWeight.w700)),
    );
  }
}
