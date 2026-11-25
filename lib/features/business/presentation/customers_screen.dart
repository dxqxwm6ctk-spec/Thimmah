import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/customer.dart';
import '../domain/invoice.dart';
import 'company_controller.dart';
import 'customer_controller.dart';
import 'invoice_controller.dart';

enum _StatusFilter { all, overdue, settled }

/// شاشة "الذمم" — تحل محل تبويب الأشخاص بالوضع التجاري. تبويبان
/// (العملاء/الموردون) فوق نفس قائمة `Customer` مفلترة بحسب `type`.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});
  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  CustomerType _type = CustomerType.customer;
  final _searchController = TextEditingController();
  String _query = '';
  _StatusFilter _filter = _StatusFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    final customersState = ref.watch(customerControllerProvider);
    final invoicesState = ref.watch(invoiceControllerProvider);
    final company = ref.watch(companyControllerProvider).valueOrNull;
    final taxRate = company?.salesTaxRate ?? 0.16;

    return AppPage(
      title: l10n.receivablesTitle,
      subtitle: l10n.customersAndSuppliers,
      actions: [IconButton(onPressed: () => context.push('/business/aging-report'), icon: const Icon(Icons.bar_chart_rounded), tooltip: l10n.agingReport)],
      child: customersState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (allCustomers) {
          final invoices = invoicesState.valueOrNull ?? const <Invoice>[];
          final now = DateTime.now();
          final byType = allCustomers.where((item) => item.type == _type).toList();
          final normalizedQuery = _query.trim().toLowerCase();
          final filtered = byType.where((customer) {
            final matchesQuery = normalizedQuery.isEmpty || customer.name.toLowerCase().contains(normalizedQuery);
            if (!matchesQuery) return false;
            final customerInvoices = invoices.where((invoice) => invoice.customerId == customer.id);
            final hasOverdue = customerInvoices.any((invoice) => invoice.isOverdue(now));
            final allSettled = customerInvoices.isNotEmpty && customerInvoices.every((invoice) => invoice.status == InvoiceStatus.paid);
            return switch (_filter) {
              _StatusFilter.all => true,
              _StatusFilter.overdue => hasOverdue,
              _StatusFilter.settled => allSettled,
            };
          }).toList();

          return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
            SegmentedButton<CustomerType>(
              segments: [ButtonSegment(value: CustomerType.customer, label: Text(l10n.customersTab)), ButtonSegment(value: CustomerType.vendor, label: Text(l10n.suppliersTab))],
              selected: {_type},
              onSelectionChanged: (value) => setState(() => _type = value.first),
            ),
            const SizedBox(height: 14),
            TextField(controller: _searchController, onChanged: (value) => setState(() => _query = value), decoration: InputDecoration(hintText: l10n.searchByName, prefixIcon: Icon(Icons.search_rounded))),
            const SizedBox(height: 12),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [(_StatusFilter.all, l10n.all), (_StatusFilter.overdue, l10n.filterOverdue), (_StatusFilter.settled, l10n.filterSettledF)].map((item) => Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: ChoiceChip(label: Text(item.$2), selected: _filter == item.$1, onSelected: (_) => setState(() => _filter = item.$1)))).toList())),
            const SizedBox(height: 18),
            if (filtered.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(_type == CustomerType.customer ? l10n.noCustomersYet : l10n.noSuppliersYet))),
            ...filtered.map((customer) => _customerTile(context, brightness, customer, invoices.where((invoice) => invoice.customerId == customer.id).toList(), now, taxRate)),
          ]);
        },
      ),
    );
  }

  Widget _customerTile(BuildContext context, Brightness brightness, Customer customer, List<Invoice> customerInvoices, DateTime now, double taxRate) {
    final l10n = AppLocalizations.of(context);
    final openInvoices = customerInvoices.where((invoice) => invoice.status == InvoiceStatus.open).toList();
    final hasOverdue = openInvoices.any((invoice) => invoice.isOverdue(now));
    final allSettled = customerInvoices.isNotEmpty && customerInvoices.every((invoice) => invoice.status == InvoiceStatus.paid);
    final statusColor = hasOverdue ? AppTheme.negativeOn(brightness) : (allSettled ? AppTheme.textMutedOn(brightness) : AppTheme.positiveOn(brightness));
    final balance = openInvoices.fold(0.0, (sum, invoice) => sum + invoice.outstanding(taxRate));

    String subtitle;
    if (customerInvoices.isEmpty) {
      subtitle = l10n.noInvoicesYet;
    } else if (hasOverdue) {
      final worst = openInvoices.where((invoice) => invoice.isOverdue(now)).map((invoice) => invoice.daysOverdue(now)).reduce((a, b) => a > b ? a : b);
      subtitle = l10n.invCountOverdue('${customerInvoices.length}', '$worst');
    } else if (allSettled) {
      subtitle = l10n.invCountSettled('${customerInvoices.length}');
    } else if (openInvoices.isNotEmpty) {
      final soonest = openInvoices.reduce((a, b) => a.dueDate.isBefore(b.dueDate) ? a : b);
      subtitle = l10n.invCountDue('${customerInvoices.length}', formatDate(soonest.dueDate));
    } else {
      subtitle = l10n.invCount('${customerInvoices.length}');
    }

    return Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(
      onTap: () => context.push('/business/customers/${customer.id}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(backgroundColor: statusColor.withValues(alpha: .18), child: Text(customer.initials, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold))),
      title: Text(customer.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: AppTheme.labelStyle.copyWith(color: statusColor)),
      trailing: Text(formatMoney(balance), style: TextStyle(fontWeight: FontWeight.w700, color: statusColor)),
    ));
  }
}
