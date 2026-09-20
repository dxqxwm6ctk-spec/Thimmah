import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/settings/settings_controller.dart';
import '../data/company_repository.dart';
import '../domain/company.dart';

final companyRepositoryProvider = Provider<CompanyRepository>((ref) => CompanyRepository(ref.watch(sharedPreferencesProvider)));

final companyControllerProvider = StateNotifierProvider<CompanyController, AsyncValue<Company?>>(
  (ref) => CompanyController(ref.watch(companyRepositoryProvider)),
);

class CompanyController extends StateNotifier<AsyncValue<Company?>> {
  CompanyController(this.repository) : super(const AsyncLoading()) {
    load();
  }
  final CompanyRepository repository;

  Future<void> load() async {
    try {
      final company = await repository.load();
      state = AsyncData(company);
    } catch (error, stack) {
      state = AsyncError(error, stack);
    }
  }

  Future<Company> saveProfile({
    required String name,
    String? logoPath,
    String? taxId,
    String? commercialRegistration,
    String? sector,
    String currency = 'JOD',
    double salesTaxRate = 0.16,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw const FormatException('اكتب اسم المنشأة');
    final existing = state.valueOrNull;
    final company = (existing ?? Company(id: newId(), name: cleanName)).copyWith(
      name: cleanName,
      logoPath: logoPath,
      taxId: taxId,
      clearTaxId: taxId == null,
      commercialRegistration: commercialRegistration,
      clearCommercialRegistration: commercialRegistration == null,
      sector: sector,
      clearSector: sector == null,
      currency: currency,
      salesTaxRate: salesTaxRate,
    );
    await repository.save(company);
    state = AsyncData(company);
    return company;
  }

  Future<String> storeLogo(File file) async {
    final company = state.valueOrNull;
    final id = company?.id ?? newId();
    return repository.storeLogo(file, id);
  }

  /// يحجز رقم الفاتورة التالي ويتزايد العدّاد فوراً — يُستدعى عند
  /// إنشاء فاتورة جديدة (مسودة أو مصدرة على حدّ سواء).
  Future<String> reserveNextInvoiceNumber() async {
    var company = state.valueOrNull;
    company ??= Company(id: newId(), name: 'منشأتي');
    final number = company.formatInvoiceNumber(company.nextInvoiceNumber);
    final updated = company.copyWith(nextInvoiceNumber: company.nextInvoiceNumber + 1);
    await repository.save(updated);
    state = AsyncData(updated);
    return number;
  }
}
