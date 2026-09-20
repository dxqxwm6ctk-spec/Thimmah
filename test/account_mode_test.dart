import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/settings/account_mode.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/features/business/data/company_repository.dart';
import 'package:thimmah/features/business/data/customer_repository.dart';
import 'package:thimmah/features/business/data/invoice_repository.dart';
import 'package:thimmah/features/business/domain/company.dart';
import 'package:thimmah/features/business/domain/customer.dart';
import 'package:thimmah/features/business/domain/invoice.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('accountModeProvider defaults', () {
    test('defaults to individual when nothing was ever stored (new AND already-onboarded users)', () async {
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(preferences)]);
      addTearDown(container.dispose);

      expect(container.read(accountModeProvider), AccountMode.individual);
    });

    test('reads a previously persisted business mode back', () async {
      SharedPreferences.setMockInitialValues({accountModeKey: 'business'});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(preferences)]);
      addTearDown(container.dispose);

      expect(container.read(accountModeProvider), AccountMode.business);
    });

    test('an unrecognized stored value falls back to individual rather than throwing', () async {
      SharedPreferences.setMockInitialValues({accountModeKey: 'garbage'});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(preferences)]);
      addTearDown(container.dispose);

      expect(container.read(accountModeProvider), AccountMode.individual);
    });
  });

  group('switching account mode does not touch the other mode\'s data', () {
    test('individual-mode People data survives a round trip to business mode and back', () async {
      final preferences = await SharedPreferences.getInstance();
      final peopleRepository = LocalPeopleRepository(preferences);
      final person = Person(id: 'p1', name: 'أحمد', initials: 'أ', colorValue: 0xFFE3ECFF, transactions: []);
      await peopleRepository.upsertPerson(person);

      final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(preferences)]);
      addTearDown(container.dispose);

      // فرد ← منشأة ← فرد: بيانات People لازم تضل موجودة بكل خطوة.
      container.read(accountModeProvider.notifier).state = AccountMode.business;
      await preferences.setString(accountModeKey, AccountMode.business.name);
      expect(await peopleRepository.loadPeople(), hasLength(1));

      container.read(accountModeProvider.notifier).state = AccountMode.individual;
      await preferences.setString(accountModeKey, AccountMode.individual.name);
      final peopleAfter = await peopleRepository.loadPeople();
      expect(peopleAfter, hasLength(1));
      expect(peopleAfter.single.name, 'أحمد');
    });

    test('business-mode company/customer/invoice data survives switching to individual and back', () async {
      final preferences = await SharedPreferences.getInstance();
      final companyRepository = CompanyRepository(preferences);
      final customerRepository = CustomerRepository(preferences);
      final invoiceRepository = InvoiceRepository(preferences);

      await companyRepository.save(Company(id: 'c1', name: 'مؤسسة الأمانة', taxId: '123'));
      await customerRepository.upsert(Customer(id: 'p1', name: 'عميل أ', initials: 'ع', colorValue: 0xFFE3ECFF, type: CustomerType.customer));
      await invoiceRepository.upsert(Invoice(id: 'i1', customerId: 'p1', invoiceNumber: 'INV-0001', issuedAt: DateTime(2026, 9, 1), dueDate: DateTime(2026, 9, 30), lineItems: const [InvoiceLineItem(description: 'خدمة', quantity: 1, unitPrice: 100)]));

      final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(preferences)]);
      addTearDown(container.dispose);

      // منشأة ← فرد ← منشأة: بيانات الشركة/العملاء/الفواتير لازم تضل موجودة.
      container.read(accountModeProvider.notifier).state = AccountMode.individual;
      await preferences.setString(accountModeKey, AccountMode.individual.name);
      expect(await companyRepository.load(), isNotNull);
      expect(await customerRepository.load(), hasLength(1));
      expect(await invoiceRepository.load(), hasLength(1));

      container.read(accountModeProvider.notifier).state = AccountMode.business;
      await preferences.setString(accountModeKey, AccountMode.business.name);
      final company = await companyRepository.load();
      final customers = await customerRepository.load();
      final invoices = await invoiceRepository.load();
      expect(company!.name, 'مؤسسة الأمانة');
      expect(customers.single.name, 'عميل أ');
      expect(invoices.single.invoiceNumber, 'INV-0001');
    });

    test('switching modes multiple times keeps both datasets fully intact and independent', () async {
      final preferences = await SharedPreferences.getInstance();
      final peopleRepository = LocalPeopleRepository(preferences);
      final customerRepository = CustomerRepository(preferences);

      await peopleRepository.upsertPerson(Person(id: 'p1', name: 'شخص فردي', initials: 'ش', colorValue: 1, transactions: []));
      await customerRepository.upsert(Customer(id: 'c1', name: 'عميل منشأة', initials: 'ع', colorValue: 2, type: CustomerType.customer));

      final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(preferences)]);
      addTearDown(container.dispose);

      for (final mode in [AccountMode.business, AccountMode.individual, AccountMode.business, AccountMode.individual]) {
        container.read(accountModeProvider.notifier).state = mode;
        await preferences.setString(accountModeKey, mode.name);
      }

      final people = await peopleRepository.loadPeople();
      final customers = await customerRepository.load();
      expect(people, hasLength(1));
      expect(customers, hasLength(1));
      expect(people.single.name, 'شخص فردي');
      expect(customers.single.name, 'عميل منشأة');
    });
  });
}
