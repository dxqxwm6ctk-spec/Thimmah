import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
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
    final customersState = ref.watch(customerControllerProvider);
    final invoicesState = ref.watch(invoiceControllerProvider);
    final company = ref.watch(companyControllerProvider).valueOrNull;
    final taxRate = company?.salesTaxRate ?? 0.16;

    return AppPage(
      title: 'الذمم',
      subtitle: 'العملاء والموردون',
      actions: [IconButton(onPressed: () => context.push('/business/aging-report'), icon: const Icon(Icons.bar_chart_rounded), tooltip: 'تقرير الذمم')],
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
              segments: const [ButtonSegment(value: CustomerType.customer, label: Text('العملاء')), ButtonSegment(value: CustomerType.vendor, label: Text('الموردون'))],
              selected: {_type},
              onSelectionChanged: (value) => setState(() => _type = value.first),
            ),
            const SizedBox(height: 14),
            TextField(controller: _searchController, onChanged: (value) => setState(() => _query = value), decoration: const InputDecoration(hintText: 'ابحث بالاسم', prefixIcon: Icon(Icons.search_rounded))),
            const SizedBox(height: 12),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [(_StatusFilter.all, 'الكل'), (_StatusFilter.overdue, 'متأخرة'), (_StatusFilter.settled, 'مُسوّاة')].map((item) => Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: ChoiceChip(label: Text(item.$2), selected: _filter == item.$1, onSelected: (_) => setState(() => _filter = item.$1)))).toList())),
            const SizedBox(height: 18),
            if (filtered.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(_type == CustomerType.customer ? 'لا يوجد عملاء بعد' : 'لا يوجد موردون بعد'))),
            ...filtered.map((customer) => _customerTile(context, brightness, customer, invoices.where((invoice) => invoice.customerId == customer.id).toList(), now, taxRate)),
          ]);
        },
      ),
    );
  }

  Widget _customerTile(BuildContext context, Brightness brightness, Customer customer, List<Invoice> customerInvoices, DateTime now, double taxRate) {
    final openInvoices = customerInvoices.where((invoice) => invoice.status == InvoiceStatus.open).toList();
    final hasOverdue = openInvoices.any((invoice) => invoice.isOverdue(now));
    final allSettled = customerInvoices.isNotEmpty && customerInvoices.every((invoice) => invoice.status == InvoiceStatus.paid);
    final statusColor = hasOverdue ? AppTheme.negativeOn(brightness) : (allSettled ? AppTheme.textMutedOn(brightness) : AppTheme.positiveOn(brightness));
    final balance = openInvoices.fold(0.0, (sum, invoice) => sum + invoice.outstanding(taxRate));

    String subtitle;
    if (customerInvoices.isEmpty) {
      subtitle = 'لا توجد فواتير بعد';
    } else if (hasOverdue) {
      final worst = openInvoices.where((invoice) => invoice.isOverdue(now)).map((invoice) => invoice.daysOverdue(now)).reduce((a, b) => a > b ? a : b);
      subtitle = '${customerInvoices.length} فاتورة • متأخرة $worst يوماً';
    } else if (allSettled) {
      subtitle = '${customerInvoices.length} فاتورة • مُسوّى';
    } else if (openInvoices.isNotEmpty) {
      final soonest = openInvoices.reduce((a, b) => a.dueDate.isBefore(b.dueDate) ? a : b);
      subtitle = '${customerInvoices.length} فاتورة • يستحق ${formatDate(soonest.dueDate)}';
    } else {
      subtitle = '${customerInvoices.length} فاتورة';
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
