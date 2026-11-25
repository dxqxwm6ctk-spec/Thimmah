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

/// يفتح ورقة إنشاء فاتورة ضريبية جديدة — نفس زخرفة الأوراق السفلية
/// الحالية بالتطبيق (مقبض سحب + عنوان + حقول + أزرار تذييل).
/// [initialCustomerId] لو انفتحت من شاشة تفاصيل عميل محدّد مسبقاً.
Future<void> showInvoiceFormSheet(BuildContext context, WidgetRef ref, {String? initialCustomerId}) async {
  final company = ref.read(companyControllerProvider).valueOrNull;
  final taxRate = company?.salesTaxRate ?? 0.16;
  final customers = ref.read(customerControllerProvider).valueOrNull?.where((item) => item.type == CustomerType.customer).toList() ?? [];
  final reservedNumber = await ref.read(companyControllerProvider.notifier).reserveNextInvoiceNumber();

  String? customerId = initialCustomerId ?? (customers.isNotEmpty ? customers.first.id : null);
  DateTime dueDate = DateTime.now().add(const Duration(days: 30));
  var reminderEnabled = false;
  final lineItems = <_LineItemDraft>[_LineItemDraft()];

  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) {
      final brightness = Theme.of(context).brightness;
      double subtotal = 0;
      for (final item in lineItems) {
        final qty = double.tryParse(item.quantityController.text) ?? 0;
        final price = double.tryParse(item.priceController.text) ?? 0;
        subtotal += qty * price;
      }
      final taxAmount = subtotal * taxRate;
      final total = subtotal + taxAmount;

      return Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('فاتورة ضريبية', style: AppTheme.sectionStyle.copyWith(fontSize: 22)),
            const SizedBox(height: 2),
            Text(reservedNumber, style: AppTheme.labelStyle.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: customerId,
              decoration: const InputDecoration(labelText: 'العميل'),
              items: customers.map((customer) => DropdownMenuItem(value: customer.id, child: Text(customer.name))).toList(),
              onChanged: (value) => setSheetState(() => customerId = value),
            ),
            if (customers.isEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text('أضف عميلاً أولاً من شاشة الذمم.', style: AppTheme.labelStyle.copyWith(color: AppTheme.negativeOn(brightness)))),
            const SizedBox(height: 16),
            Text('البنود', style: AppTheme.sectionStyle.copyWith(fontSize: 16)),
            const SizedBox(height: 8),
            ...lineItems.asMap().entries.map((entry) => _lineItemRow(context, brightness, entry.value, lineItems.length > 1 ? () => setSheetState(() => lineItems.removeAt(entry.key)) : null, () => setSheetState(() {}))),
            TextButton.icon(onPressed: () => setSheetState(() => lineItems.add(_LineItemDraft())), icon: const Icon(Icons.add_rounded), label: const Text('إضافة بند')),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.cardBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard), border: Border.all(color: AppTheme.cardBorderOn(brightness))),
              child: Column(children: [
                _totalsRow('المجموع الفرعي', subtotal, brightness),
                const SizedBox(height: 6),
                _totalsRow('ضريبة المبيعات ${(taxRate * 100).toStringAsFixed(0)}%', taxAmount, brightness),
                const Divider(height: 20),
                _totalsRow('الإجمالي', total, brightness, emphasized: true),
              ]),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text('تاريخ الاستحقاق: ${formatDate(dueDate)}'),
              onTap: () async {
                final picked = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 3650)), initialDate: dueDate);
                if (picked != null) setSheetState(() => dueDate = picked);
              },
            ),
            SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('تذكير قبل الاستحقاق'), value: reminderEnabled, onChanged: (value) => setSheetState(() => reminderEnabled = value)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: customerId == null ? null : () => _save(context, ref, sheetContext, customerId: customerId!, invoiceNumber: reservedNumber, dueDate: dueDate, lineItems: lineItems, status: InvoiceStatus.draft, reminderEnabled: reminderEnabled),
                  child: const Text('حفظ كمسودة'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: customerId == null ? null : () => _save(context, ref, sheetContext, customerId: customerId!, invoiceNumber: reservedNumber, dueDate: dueDate, lineItems: lineItems, status: InvoiceStatus.open, reminderEnabled: reminderEnabled, shareAfterSave: true),
                  child: const Text('إصدار وإرسال'),
                ),
              ),
            ]),
          ]),
        ),
      );
    }),
  );
}

Widget _totalsRow(String label, double amount, Brightness brightness, {bool emphasized = false}) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
  Text(label, style: emphasized ? AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700) : AppTheme.labelStyle),
  Text(formatMoney(amount), style: emphasized ? AppTheme.sectionStyle.copyWith(fontSize: 18, color: AppTheme.brassOn(brightness)) : AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
]);

Widget _lineItemRow(BuildContext context, Brightness brightness, _LineItemDraft draft, VoidCallback? onRemove, VoidCallback onChanged) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: AppTheme.cardBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusInput), border: Border.all(color: AppTheme.cardBorderOn(brightness))),
    child: Column(children: [
      Row(children: [
        Expanded(child: TextField(controller: draft.descriptionController, decoration: const InputDecoration(hintText: 'وصف البند', isDense: true))),
        if (onRemove != null) IconButton(onPressed: onRemove, icon: const Icon(Icons.close_rounded, size: 18)),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: TextField(controller: draft.quantityController, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => onChanged(), decoration: const InputDecoration(hintText: 'الكمية', isDense: true))),
        const SizedBox(width: 8),
        Expanded(child: TextField(controller: draft.priceController, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => onChanged(), decoration: const InputDecoration(hintText: 'سعر الوحدة', isDense: true))),
        const SizedBox(width: 8),
        Expanded(child: Text(formatMoney((double.tryParse(draft.quantityController.text) ?? 0) * (double.tryParse(draft.priceController.text) ?? 0)), textAlign: TextAlign.end, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w700))),
      ]),
    ]),
  ),
);

Future<void> _save(
  BuildContext context,
  WidgetRef ref,
  BuildContext sheetContext, {
  required String customerId,
  required String invoiceNumber,
  required DateTime dueDate,
  required List<_LineItemDraft> lineItems,
  required InvoiceStatus status,
  required bool reminderEnabled,
  bool shareAfterSave = false,
}) async {
  try {
    final items = lineItems.map((draft) => InvoiceLineItem(description: draft.descriptionController.text.trim().isEmpty ? 'بند' : draft.descriptionController.text.trim(), quantity: double.tryParse(draft.quantityController.text) ?? 0, unitPrice: double.tryParse(draft.priceController.text) ?? 0)).toList();
    final invoice = await ref.read(invoiceControllerProvider.notifier).createInvoice(customerId: customerId, invoiceNumber: invoiceNumber, dueDate: dueDate, lineItems: items, status: status, reminderEnabled: reminderEnabled);
    if (sheetContext.mounted) Navigator.pop(sheetContext);
    if (shareAfterSave) {
      final company = ref.read(companyControllerProvider).valueOrNull;
      final customer = ref.read(customerControllerProvider.notifier).byId(customerId);
      final taxRate = company?.salesTaxRate ?? 0.16;
      final summary = 'فاتورة ${invoice.invoiceNumber}\n'
          'العميل: ${customer?.name ?? ''}\n'
          'الإجمالي: ${formatMoney(invoice.total(taxRate))}\n'
          'تاريخ الاستحقاق: ${formatDate(invoice.dueDate)}';
      await Share.share(summary);
    }
  } on FormatException catch (error) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
  } catch (_) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حدث خطأ، حاول مرة أخرى')));
  }
}

class _LineItemDraft {
  final descriptionController = TextEditingController();
  final quantityController = TextEditingController(text: '1');
  final priceController = TextEditingController();
}
