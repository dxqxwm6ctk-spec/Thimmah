import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart' show Share;

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/customer.dart';
import '../domain/invoice.dart';
import 'company_controller.dart';
import 'customer_controller.dart';
import 'invoice_controller.dart';
import 'invoice_form_sheet.dart';

/// عنصر موحّد لعرض الفاتورة/الدفعة معاً بترتيب زمني واحد بالكشف السفلي.
class _LedgerEntry {
  _LedgerEntry.invoice(this.invoice) : payment = null, date = invoice.issuedAt;
  _LedgerEntry.payment(this.payment, this.invoice) : date = payment!.collectedAt;
  final Invoice invoice;
  final PaymentRecord? payment;
  final DateTime date;
}

class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final customer = ref.watch(customerControllerProvider).valueOrNull?.where((item) => item.id == customerId).firstOrNull;
    final invoices = ref.watch(invoiceControllerProvider).valueOrNull?.where((item) => item.customerId == customerId).toList() ?? [];
    final company = ref.watch(companyControllerProvider).valueOrNull;
    final taxRate = company?.salesTaxRate ?? 0.16;

    if (customer == null) return const Scaffold(body: Center(child: Text('العميل غير موجود')));

    final openTotal = invoices.where((invoice) => invoice.status == InvoiceStatus.open).fold(0.0, (sum, invoice) => sum + invoice.outstanding(taxRate));
    final paidInvoices = invoices.where((invoice) => invoice.status == InvoiceStatus.paid && invoice.paidAt != null).toList();
    final avgCollectionDays = paidInvoices.isEmpty
        ? null
        : paidInvoices.fold(0, (sum, invoice) => sum + invoice.paidAt!.difference(invoice.issuedAt).inDays) / paidInvoices.length;

    final entries = <_LedgerEntry>[
      for (final invoice in invoices) _LedgerEntry.invoice(invoice),
      for (final invoice in invoices)
        for (final payment in invoice.payments) _LedgerEntry.payment(payment, invoice),
    ]..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(title: Text(customer.name)),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 40), children: [
        _header(context, brightness, customer),
        const SizedBox(height: 18),
        _balanceHero(brightness, openTotal, avgCollectionDays),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: FilledButton.icon(onPressed: () => showInvoiceFormSheet(context, ref, initialCustomerId: customer.id), icon: const Icon(Icons.receipt_long_outlined), label: const Text('فاتورة'))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton.icon(onPressed: openTotal <= 0 ? null : () => _collectPaymentSheet(context, ref, customer, taxRate), icon: const Icon(Icons.payments_outlined), label: const Text('تحصيل دفعة'))),
        ]),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: () => _sendStatement(context, customer, invoices, taxRate), icon: const Icon(Icons.ios_share_outlined), label: const Text('إرسال كشف حساب')),
        const SizedBox(height: 24),
        Text('السجل', style: AppTheme.sectionStyle),
        const SizedBox(height: 10),
        if (entries.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('لا توجد فواتير أو دفعات بعد'))),
        ...entries.map((entry) => _ledgerTile(context, brightness, entry, taxRate)),
      ]),
    );
  }

  Widget _header(BuildContext context, Brightness brightness, Customer customer) => Column(children: [
    CircleAvatar(radius: 34, backgroundColor: customer.color, child: Text(customer.initials, style: TextStyle(fontSize: 24, color: AppTheme.textPrimaryOn(brightness), fontWeight: FontWeight.bold))),
    const SizedBox(height: 10),
    Text(customer.name, style: AppTheme.sectionStyle.copyWith(fontSize: 22)),
    const SizedBox(height: 4),
    Text('${customer.taxId ?? 'بلا رقم ضريبي'} · ${customer.type == CustomerType.customer ? 'عميل' : 'مورّد'}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
  ]);

  Widget _balanceHero(Brightness brightness, double openTotal, double? avgCollectionDays) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('الرصيد المستحق', style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
      const SizedBox(height: 8),
      Text(formatMoney(openTotal), style: AppTheme.figureStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontSize: 32)),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('متوسط أيام التحصيل', style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness), fontSize: 12)),
        Text(avgCollectionDays == null ? '—' : '${avgCollectionDays.round()} يوماً', style: AppTheme.bodyStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontWeight: FontWeight.w600)),
      ]),
    ]),
  );

  Widget _ledgerTile(BuildContext context, Brightness brightness, _LedgerEntry entry, double taxRate) {
    if (entry.payment != null) {
      final payment = entry.payment!;
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(backgroundColor: AppTheme.positiveBgOn(brightness), child: Icon(Icons.check_rounded, color: AppTheme.positiveOn(brightness))),
        title: Text('دفعة محصّلة${payment.note.isEmpty ? '' : ' — ${payment.note}'}', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text('${formatDate(payment.collectedAt)} • فاتورة ${entry.invoice.invoiceNumber}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        trailing: Text('+${formatMoney(payment.amount)}', style: TextStyle(color: AppTheme.positiveOn(brightness), fontWeight: FontWeight.bold)),
      );
    }
    final invoice = entry.invoice;
    final now = DateTime.now();
    final statusColor = invoice.status == InvoiceStatus.paid
        ? AppTheme.textMutedOn(brightness)
        : invoice.isOverdue(now)
            ? AppTheme.negativeOn(brightness)
            : AppTheme.neutralOn(brightness);
    final statusLabel = switch (invoice.status) {
      InvoiceStatus.draft => 'مسودة',
      InvoiceStatus.paid => 'مسدَّدة',
      InvoiceStatus.open => invoice.isOverdue(now) ? 'متأخرة ${invoice.daysOverdue(now)} يوماً' : 'مفتوحة',
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(backgroundColor: statusColor.withValues(alpha: .16), child: Icon(Icons.receipt_long_outlined, color: statusColor)),
      title: Text('فاتورة ${invoice.invoiceNumber}', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text('${formatDate(invoice.issuedAt)} • $statusLabel', style: AppTheme.labelStyle.copyWith(color: statusColor)),
      trailing: Text(formatMoney(invoice.total(taxRate)), style: TextStyle(fontWeight: FontWeight.bold, color: statusColor)),
    );
  }

  Future<void> _collectPaymentSheet(BuildContext context, WidgetRef ref, Customer customer, double taxRate) async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    var date = DateTime.now();
    await showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) => Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('تحصيل دفعة', style: AppTheme.sectionStyle.copyWith(fontSize: 20)),
        const SizedBox(height: 14),
        TextField(controller: amountController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'المبلغ')),
        const SizedBox(height: 10),
        TextField(controller: noteController, decoration: const InputDecoration(labelText: 'ملاحظة', hintText: 'مثال: حوالة بنكية / نقداً')),
        const SizedBox(height: 10),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.event_outlined), title: Text('التاريخ: ${formatDate(date)}'), onTap: () async {
          final picked = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now(), initialDate: date);
          if (picked != null) setSheetState(() => date = picked);
        }),
        const SizedBox(height: 14),
        FilledButton(onPressed: () async {
          try {
            final amount = double.tryParse(amountController.text);
            if (amount == null || amount <= 0) throw const FormatException('أدخل مبلغاً صحيحاً');
            await ref.read(invoiceControllerProvider.notifier).collectPaymentForOldestOpenInvoice(customerId: customer.id, amount: amount, collectedAt: date, note: noteController.text, companyTaxRate: taxRate);
            if (sheetContext.mounted) Navigator.pop(sheetContext);
          } on FormatException catch (error) {
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
          }
        }, child: const Padding(padding: EdgeInsets.all(14), child: Text('تسجيل الدفعة'))),
      ]),
    )));
  }

  /// إرسال كشف حساب — يُشارك ملخّص نصّي عبر ورقة المشاركة (بديل بسيط
  /// عن توليد PDF كامل لكشف الحساب، لتفادي إضافة نطاق كبير هذه الدفعة).
  Future<void> _sendStatement(BuildContext context, Customer customer, List<Invoice> invoices, double taxRate) async {
    final buffer = StringBuffer('كشف حساب: ${customer.name}\n\n');
    for (final invoice in invoices) {
      buffer.writeln('فاتورة ${invoice.invoiceNumber} — ${formatMoney(invoice.total(taxRate))} — ${formatDate(invoice.issuedAt)}');
    }
    final openTotal = invoices.where((invoice) => invoice.status == InvoiceStatus.open).fold(0.0, (sum, invoice) => sum + invoice.outstanding(taxRate));
    buffer.writeln('\nالرصيد المستحق: ${formatMoney(openTotal)}');
    await Share.share(buffer.toString());
  }
}
