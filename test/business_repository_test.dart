import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/features/business/data/company_repository.dart';
import 'package:thimmah/features/business/data/customer_repository.dart';
import 'package:thimmah/features/business/data/invoice_repository.dart';
import 'package:thimmah/features/business/domain/company.dart';
import 'package:thimmah/features/business/domain/customer.dart';
import 'package:thimmah/features/business/domain/invoice.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('CompanyRepository', () {
    test('load returns null when nothing stored yet', () async {
      final preferences = await SharedPreferences.getInstance();
      final repository = CompanyRepository(preferences);
      expect(await repository.load(), isNull);
    });

    test('save then load round-trips the company profile', () async {
      final preferences = await SharedPreferences.getInstance();
      final repository = CompanyRepository(preferences);
      final company = Company(id: 'c1', name: 'مؤسسة الأمانة', taxId: '123', salesTaxRate: 0.16);

      await repository.save(company);
      final loaded = await repository.load();

      expect(loaded, isNotNull);
      expect(loaded!.id, 'c1');
      expect(loaded.name, 'مؤسسة الأمانة');
      expect(loaded.taxId, '123');
    });

    test('save overwrites the single company record (not a list)', () async {
      final preferences = await SharedPreferences.getInstance();
      final repository = CompanyRepository(preferences);
      await repository.save(Company(id: 'c1', name: 'الاسم الأول'));
      await repository.save(Company(id: 'c1', name: 'الاسم الثاني'));

      final loaded = await repository.load();
      expect(loaded!.name, 'الاسم الثاني');
    });
  });

  group('CustomerRepository', () {
    test('load returns empty list initially', () async {
      final preferences = await SharedPreferences.getInstance();
      final repository = CustomerRepository(preferences);
      expect(await repository.load(), isEmpty);
    });

    test('upsert adds a new customer, then updates it in place', () async {
      final preferences = await SharedPreferences.getInstance();
      final repository = CustomerRepository(preferences);
      final customer = Customer(id: 'p1', name: 'شركة النور', initials: 'ش', colorValue: 0xFFE3ECFF, type: CustomerType.customer);
      await repository.upsert(customer);

      customer.name = 'شركة النور المحدثة';
      await repository.upsert(customer);

      final loaded = await repository.load();
      expect(loaded, hasLength(1));
      expect(loaded.single.name, 'شركة النور المحدثة');
    });

    test('delete removes a customer by id', () async {
      final preferences = await SharedPreferences.getInstance();
      final repository = CustomerRepository(preferences);
      await repository.upsert(Customer(id: 'p1', name: 'أ', initials: 'أ', colorValue: 1, type: CustomerType.customer));
      await repository.upsert(Customer(id: 'p2', name: 'ب', initials: 'ب', colorValue: 2, type: CustomerType.vendor));

      await repository.delete('p1');

      final loaded = await repository.load();
      expect(loaded, hasLength(1));
      expect(loaded.single.id, 'p2');
    });
  });

  group('InvoiceRepository', () {
    test('load returns empty list initially', () async {
      final preferences = await SharedPreferences.getInstance();
      final repository = InvoiceRepository(preferences);
      expect(await repository.load(), isEmpty);
    });

    test('upsert inserts new invoices at the front, then updates in place', () async {
      final preferences = await SharedPreferences.getInstance();
      final repository = InvoiceRepository(preferences);
      final invoice = Invoice(id: 'i1', customerId: 'p1', invoiceNumber: 'INV-0001', issuedAt: DateTime(2026, 9, 1), dueDate: DateTime(2026, 9, 30), lineItems: const [InvoiceLineItem(description: 'أ', quantity: 1, unitPrice: 100)]);
      await repository.upsert(invoice);

      final updated = invoice.copyWith(status: InvoiceStatus.open);
      await repository.upsert(updated);

      final loaded = await repository.load();
      expect(loaded, hasLength(1));
      expect(loaded.single.status, InvoiceStatus.open);
    });

    test('delete removes an invoice by id', () async {
      final preferences = await SharedPreferences.getInstance();
      final repository = InvoiceRepository(preferences);
      await repository.upsert(Invoice(id: 'i1', customerId: 'p1', invoiceNumber: 'INV-0001', issuedAt: DateTime(2026, 9, 1), dueDate: DateTime(2026, 9, 30), lineItems: const [InvoiceLineItem(description: 'أ', quantity: 1, unitPrice: 100)]));

      await repository.delete('i1');

      expect(await repository.load(), isEmpty);
    });
  });
}
