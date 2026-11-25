import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/invoice.dart';
import 'company_controller.dart';
import 'customer_controller.dart';
import 'invoice_controller.dart';
import 'invoice_form_sheet.dart';

enum _InvoiceFilter { all, draft, open, overdue, paid }

/// شاشة "الفواتير" — تحل محل تبويب الخطط بالوضع التجاري: قائمة كل
/// الفواتير مع فلترة بالحالة.
class InvoicesScreen extends ConsumerStatefulWidget {
  const InvoicesScreen({super.key});
  @override
  ConsumerState<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends ConsumerState<InvoicesScreen> {
  _InvoiceFilter _filter = _InvoiceFilter.all;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    final invoicesState = ref.watch(invoiceControllerProvider);
    final customers = ref.watch(customerControllerProvider).valueOrNull ?? const [];
    final company = ref.watch(companyControllerProvider).valueOrNull;
    final taxRate = company?.salesTaxRate ?? 0.16;
    final now = DateTime.now();

    return AppPage(
      title: l10n.invoicesTitle,
      subtitle: l10n.allCompanyInvoices,
      actions: [IconButton(onPressed: () => showInvoiceFormSheet(context, ref), icon: const Icon(Icons.add_rounded))],
      child: invoicesState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (invoices) {
          final sorted = [...invoices]..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
          final visible = sorted.where((invoice) => switch (_filter) {
            _InvoiceFilter.all => true,
            _InvoiceFilter.draft => invoice.status == InvoiceStatus.draft,
            _InvoiceFilter.open => invoice.status == InvoiceStatus.open && !invoice.isOverdue(now),
            _InvoiceFilter.overdue => invoice.isOverdue(now),
            _InvoiceFilter.paid => invoice.status == InvoiceStatus.paid,
          }).toList();

          return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                (_InvoiceFilter.all, l10n.all),
                (_InvoiceFilter.draft, l10n.filterDrafts),
                (_InvoiceFilter.open, l10n.filterOpen),
                (_InvoiceFilter.overdue, l10n.filterOverdue),
                (_InvoiceFilter.paid, l10n.filterPaid),
              ].map((item) => Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: ChoiceChip(label: Text(item.$2), selected: _filter == item.$1, onSelected: (_) => setState(() => _filter = item.$1)))).toList()),
            ),
            const SizedBox(height: 16),
            if (visible.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l10n.noInvoicesForFilter))),
            ...visible.map((invoice) => _invoiceTile(context, brightness, invoice, customers, taxRate, now)),
          ]);
        },
      ),
    );
  }

  Widget _invoiceTile(BuildContext context, Brightness brightness, Invoice invoice, List customers, double taxRate, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final customer = customers.where((item) => item.id == invoice.customerId).firstOrNull;
    final overdue = invoice.isOverdue(now);
    final color = invoice.status == InvoiceStatus.paid
        ? AppTheme.textMutedOn(brightness)
        : invoice.status == InvoiceStatus.draft
            ? AppTheme.textMutedOn(brightness)
            : overdue
                ? AppTheme.negativeOn(brightness)
                : AppTheme.neutralOn(brightness);
    final statusLabel = switch (invoice.status) {
      InvoiceStatus.draft => l10n.statusDraft,
      InvoiceStatus.paid => l10n.filterPaid,
      InvoiceStatus.open => overdue ? l10n.statusOverdueDays('${invoice.daysOverdue(now)}') : l10n.filterOpen,
    };
    return Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(
      onTap: () => context.push('/business/customers/${invoice.customerId}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(backgroundColor: color.withValues(alpha: .16), child: Icon(Icons.receipt_long_outlined, color: color)),
      title: Text(customer?.name ?? invoice.invoiceNumber, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
      subtitle: Text('${invoice.invoiceNumber} • $statusLabel', style: AppTheme.labelStyle.copyWith(color: color)),
      trailing: Text(formatMoney(invoice.total(taxRate)), style: TextStyle(fontWeight: FontWeight.w700, color: color)),
    ));
  }
}
