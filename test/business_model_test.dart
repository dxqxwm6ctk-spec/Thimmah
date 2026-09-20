import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/business/domain/aging_report.dart';
import 'package:thimmah/features/business/domain/company.dart';
import 'package:thimmah/features/business/domain/customer.dart';
import 'package:thimmah/features/business/domain/invoice.dart';

void main() {
  group('Company toJson/fromJson', () {
    test('round-trips all fields', () {
      final company = Company(
        id: 'c1',
        name: 'مؤسسة الأمانة',
        logoPath: '/docs/company_logo/c1.jpg',
        taxId: '123456789',
        commercialRegistration: 'CR-9988',
        sector: 'تجارة تجزئة',
        currency: 'JOD',
        salesTaxRate: 0.16,
        nextInvoiceNumber: 42,
      );

      final restored = Company.fromJson(company.toJson());

      expect(restored.id, company.id);
      expect(restored.name, company.name);
      expect(restored.logoPath, company.logoPath);
      expect(restored.taxId, company.taxId);
      expect(restored.commercialRegistration, company.commercialRegistration);
      expect(restored.sector, company.sector);
      expect(restored.currency, company.currency);
      expect(restored.salesTaxRate, company.salesTaxRate);
      expect(restored.nextInvoiceNumber, company.nextInvoiceNumber);
    });

    test('round-trips with null optional fields and default currency/tax rate', () {
      final json = {'id': 'c2', 'name': 'منشأة بلا تفاصيل'};
      final restored = Company.fromJson(json);
      expect(restored.taxId, isNull);
      expect(restored.logoPath, isNull);
      expect(restored.currency, 'JOD');
      expect(restored.salesTaxRate, 0.16);
      expect(restored.nextInvoiceNumber, 1);
    });

    test('formatInvoiceNumber pads to 4 digits with INV- prefix', () {
      final company = Company(id: 'c1', name: 'x');
      expect(company.formatInvoiceNumber(1), 'INV-0001');
      expect(company.formatInvoiceNumber(412), 'INV-0412');
      expect(company.formatInvoiceNumber(12345), 'INV-12345');
    });

    test('copyWith clearTaxId removes the tax id without touching other fields', () {
      final company = Company(id: 'c1', name: 'x', taxId: '999');
      final cleared = company.copyWith(clearTaxId: true);
      expect(cleared.taxId, isNull);
      expect(cleared.name, 'x');
    });
  });

  group('Customer toJson/fromJson', () {
    test('round-trips a customer with tax id', () {
      final customer = Customer(id: 'p1', name: 'شركة النور', initials: 'ش', colorValue: 0xFFE3ECFF, type: CustomerType.customer, taxId: '55512', updatedAt: DateTime(2026, 9, 1));
      final restored = Customer.fromJson(customer.toJson());
      expect(restored.id, customer.id);
      expect(restored.name, customer.name);
      expect(restored.type, CustomerType.customer);
      expect(restored.taxId, '55512');
      expect(restored.updatedAt, customer.updatedAt);
    });

    test('round-trips a vendor with null tax id', () {
      final vendor = Customer(id: 'p2', name: 'مورّد الشرق', initials: 'م', colorValue: 0xFFE2CFA8, type: CustomerType.vendor);
      final restored = Customer.fromJson(vendor.toJson());
      expect(restored.type, CustomerType.vendor);
      expect(restored.taxId, isNull);
    });
  });

  group('InvoiceLineItem', () {
    test('lineTotal is computed, not stored', () {
      const item = InvoiceLineItem(description: 'خدمة استشارية', quantity: 3, unitPrice: 50);
      expect(item.lineTotal, 150);
      expect(item.toJson().containsKey('lineTotal'), isFalse);
    });

    test('round-trips via toJson/fromJson', () {
      const item = InvoiceLineItem(description: 'منتج أ', quantity: 2.5, unitPrice: 10);
      final restored = InvoiceLineItem.fromJson(item.toJson());
      expect(restored.description, item.description);
      expect(restored.quantity, item.quantity);
      expect(restored.unitPrice, item.unitPrice);
    });
  });

  group('Invoice totals computation', () {
    test('subtotal sums all line totals', () {
      final invoice = Invoice(
        id: 'i1',
        customerId: 'p1',
        invoiceNumber: 'INV-0001',
        issuedAt: DateTime(2026, 9, 1),
        dueDate: DateTime(2026, 9, 30),
        lineItems: const [InvoiceLineItem(description: 'أ', quantity: 2, unitPrice: 100), InvoiceLineItem(description: 'ب', quantity: 1, unitPrice: 50)],
      );
      expect(invoice.subtotal, 250);
    });

    test('taxAmount and total are derived from the company tax rate, not stored on the invoice', () {
      final invoice = Invoice(
        id: 'i1',
        customerId: 'p1',
        invoiceNumber: 'INV-0001',
        issuedAt: DateTime(2026, 9, 1),
        dueDate: DateTime(2026, 9, 30),
        lineItems: const [InvoiceLineItem(description: 'أ', quantity: 1, unitPrice: 200)],
      );
      expect(invoice.taxAmount(0.16), closeTo(32, 0.001));
      expect(invoice.total(0.16), closeTo(232, 0.001));
      // نفس الفاتورة بنسبة ضريبة مختلفة (تغيّرت بملف المنشأة لاحقاً) —
      // النتيجة تتغيّر لأن النسبة غير مخزَّنة بالفاتورة نفسها.
      expect(invoice.total(0.10), closeTo(220, 0.001));
      expect(invoice.toJson().containsKey('taxRate'), isFalse);
    });

    test('outstanding reflects payments made against the invoice', () {
      final invoice = Invoice(
        id: 'i1',
        customerId: 'p1',
        invoiceNumber: 'INV-0001',
        issuedAt: DateTime(2026, 9, 1),
        dueDate: DateTime(2026, 9, 30),
        lineItems: const [InvoiceLineItem(description: 'أ', quantity: 1, unitPrice: 100)],
        payments: [PaymentRecord(id: 'pay1', amount: 40, collectedAt: DateTime(2026, 9, 5))],
      );
      // subtotal 100 + 16% tax = 116, minus 40 paid = 76
      expect(invoice.outstanding(0.16), closeTo(76, 0.001));
    });

    test('round-trips full invoice including payments list', () {
      final invoice = Invoice(
        id: 'i1',
        customerId: 'p1',
        invoiceNumber: 'INV-0007',
        issuedAt: DateTime(2026, 8, 1),
        dueDate: DateTime(2026, 8, 20),
        lineItems: const [InvoiceLineItem(description: 'خدمة', quantity: 1, unitPrice: 500)],
        status: InvoiceStatus.paid,
        reminderEnabled: true,
        paidAt: DateTime(2026, 8, 15),
        payments: [PaymentRecord(id: 'pay1', amount: 580, collectedAt: DateTime(2026, 8, 15), note: 'حوالة بنكية')],
      );
      final restored = Invoice.fromJson(invoice.toJson());
      expect(restored.status, InvoiceStatus.paid);
      expect(restored.reminderEnabled, isTrue);
      expect(restored.paidAt, invoice.paidAt);
      expect(restored.payments, hasLength(1));
      expect(restored.payments.single.note, 'حوالة بنكية');
    });
  });

  group('Invoice.isOverdue / daysOverdue', () {
    test('an open invoice past its due date is overdue', () {
      final invoice = Invoice(id: 'i1', customerId: 'p1', invoiceNumber: 'INV-0001', issuedAt: DateTime(2026, 8, 1), dueDate: DateTime(2026, 9, 1), lineItems: const [InvoiceLineItem(description: 'أ', quantity: 1, unitPrice: 10)], status: InvoiceStatus.open);
      final now = DateTime(2026, 9, 15);
      expect(invoice.isOverdue(now), isTrue);
      expect(invoice.daysOverdue(now), 14);
    });

    test('a draft invoice is never overdue regardless of due date', () {
      final invoice = Invoice(id: 'i1', customerId: 'p1', invoiceNumber: 'INV-0001', issuedAt: DateTime(2026, 8, 1), dueDate: DateTime(2026, 1, 1), lineItems: const [InvoiceLineItem(description: 'أ', quantity: 1, unitPrice: 10)], status: InvoiceStatus.draft);
      expect(invoice.isOverdue(DateTime(2026, 9, 20)), isFalse);
    });

    test('a paid invoice is never overdue even if paid late', () {
      final invoice = Invoice(id: 'i1', customerId: 'p1', invoiceNumber: 'INV-0001', issuedAt: DateTime(2026, 8, 1), dueDate: DateTime(2026, 8, 5), lineItems: const [InvoiceLineItem(description: 'أ', quantity: 1, unitPrice: 10)], status: InvoiceStatus.paid);
      expect(invoice.isOverdue(DateTime(2026, 9, 20)), isFalse);
    });

    test('an open invoice not yet due is not overdue', () {
      final invoice = Invoice(id: 'i1', customerId: 'p1', invoiceNumber: 'INV-0001', issuedAt: DateTime(2026, 9, 1), dueDate: DateTime(2026, 12, 1), lineItems: const [InvoiceLineItem(description: 'أ', quantity: 1, unitPrice: 10)], status: InvoiceStatus.open);
      expect(invoice.isOverdue(DateTime(2026, 9, 20)), isFalse);
    });
  });

  group('classifyAging (pure bucket function, fixed now)', () {
    final now = DateTime(2026, 9, 20);

    test('due today or in the future => notDue', () {
      expect(classifyAging(DateTime(2026, 9, 20), now), AgingBucket.notDue);
      expect(classifyAging(DateTime(2026, 10, 1), now), AgingBucket.notDue);
    });

    test('1 to 30 days past due => days1To30', () {
      expect(classifyAging(DateTime(2026, 9, 19), now), AgingBucket.days1To30); // 1 day
      expect(classifyAging(DateTime(2026, 8, 21), now), AgingBucket.days1To30); // 30 days
    });

    test('31 to 60 days past due => days31To60', () {
      expect(classifyAging(DateTime(2026, 8, 20), now), AgingBucket.days31To60); // 31 days
      expect(classifyAging(DateTime(2026, 7, 22), now), AgingBucket.days31To60); // 60 days
    });

    test('more than 60 days past due => over60', () {
      expect(classifyAging(DateTime(2026, 7, 21), now), AgingBucket.over60); // 61 days
      expect(classifyAging(DateTime(2025, 1, 1), now), AgingBucket.over60);
    });
  });

  group('computeAgingReport', () {
    final now = DateTime(2026, 9, 20);

    Invoice openInvoice(String id, DateTime dueDate, double unitPrice) => Invoice(
      id: id,
      customerId: 'cust-$id',
      invoiceNumber: 'INV-$id',
      issuedAt: dueDate.subtract(const Duration(days: 30)),
      dueDate: dueDate,
      lineItems: [InvoiceLineItem(description: 'بند', quantity: 1, unitPrice: unitPrice)],
      status: InvoiceStatus.open,
    );

    test('always returns exactly 4 buckets in fixed order, even when empty', () {
      final buckets = computeAgingReport([], now, companyTaxRate: 0.16);
      expect(buckets, hasLength(4));
      expect(buckets.map((item) => item.bucket).toList(), [AgingBucket.notDue, AgingBucket.days1To30, AgingBucket.days31To60, AgingBucket.over60]);
      expect(buckets.every((item) => item.amount == 0 && item.invoiceCount == 0), isTrue);
    });

    test('buckets invoices correctly by days overdue and sums amounts including tax', () {
      final invoices = [
        openInvoice('a', DateTime(2026, 10, 1), 100), // not due
        openInvoice('b', DateTime(2026, 9, 10), 100), // 10 days => 1-30
        openInvoice('c', DateTime(2026, 8, 15), 100), // 36 days => 31-60
        openInvoice('d', DateTime(2026, 6, 1), 100), // >60 days => over60
      ];
      final buckets = computeAgingReport(invoices, now, companyTaxRate: 0.16);
      final byBucket = {for (final item in buckets) item.bucket: item};

      expect(byBucket[AgingBucket.notDue]!.invoiceCount, 1);
      expect(byBucket[AgingBucket.notDue]!.amount, closeTo(116, 0.001));
      expect(byBucket[AgingBucket.days1To30]!.invoiceCount, 1);
      expect(byBucket[AgingBucket.days31To60]!.invoiceCount, 1);
      expect(byBucket[AgingBucket.over60]!.invoiceCount, 1);
    });

    test('draft and paid invoices are excluded from the aging report entirely', () {
      final invoices = [
        openInvoice('a', DateTime(2026, 6, 1), 100).copyWith(status: InvoiceStatus.draft),
        openInvoice('b', DateTime(2026, 6, 1), 100).copyWith(status: InvoiceStatus.paid),
      ];
      final buckets = computeAgingReport(invoices, now, companyTaxRate: 0.16);
      expect(totalAccountsReceivable(buckets), 0);
    });

    test('totalAccountsReceivable sums all buckets', () {
      final invoices = [openInvoice('a', DateTime(2026, 9, 10), 100), openInvoice('b', DateTime(2026, 6, 1), 200)];
      final buckets = computeAgingReport(invoices, now, companyTaxRate: 0.16);
      expect(totalAccountsReceivable(buckets), closeTo(300 * 1.16, 0.001));
    });

    test('overduePercentage is 0 when there is no AR at all', () {
      expect(overduePercentage(computeAgingReport([], now, companyTaxRate: 0.16)), 0);
    });

    test('overduePercentage reflects the share of overdue (non-notDue) buckets', () {
      final invoices = [
        openInvoice('a', DateTime(2026, 10, 1), 100), // not due: 116
        openInvoice('b', DateTime(2026, 6, 1), 100), // overdue: 116
      ];
      final buckets = computeAgingReport(invoices, now, companyTaxRate: 0.16);
      expect(overduePercentage(buckets), closeTo(0.5, 0.001));
    });
  });
}
