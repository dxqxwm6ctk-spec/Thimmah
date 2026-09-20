import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/settings/settings_controller.dart';
import '../data/customer_repository.dart';
import '../domain/customer.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) => CustomerRepository(ref.watch(sharedPreferencesProvider)));

final customerControllerProvider = StateNotifierProvider<CustomerController, AsyncValue<List<Customer>>>(
  (ref) => CustomerController(ref.watch(customerRepositoryProvider)),
);

const _avatarColors = [0xFFE3ECFF, 0xFFE2CFA8, 0xFFE4EFE7, 0xFFF7E6E1, 0xFFE5EBF2];

class CustomerController extends StateNotifier<AsyncValue<List<Customer>>> {
  CustomerController(this.repository) : super(const AsyncLoading()) {
    load();
  }
  final CustomerRepository repository;

  Future<void> load() async {
    try {
      final customers = await repository.load();
      state = AsyncData(customers);
    } catch (error, stack) {
      state = AsyncError(error, stack);
    }
  }

  List<Customer> get _customers => state.valueOrNull ?? const [];

  Future<Customer> addCustomer({required String name, required CustomerType type, String? taxId}) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw const FormatException('اكتب الاسم');
    final customer = Customer(
      id: newId(),
      name: cleanName,
      initials: String.fromCharCode(cleanName.runes.first),
      colorValue: _avatarColors[_customers.length % _avatarColors.length],
      type: type,
      taxId: (taxId?.trim().isEmpty ?? true) ? null : taxId!.trim(),
      updatedAt: DateTime.now(),
    );
    await repository.upsert(customer);
    state = AsyncData([..._customers, customer]);
    return customer;
  }

  Future<void> deleteCustomer(String id) async {
    await repository.delete(id);
    state = AsyncData(_customers.where((item) => item.id != id).toList());
  }

  Customer? byId(String id) => _customers.where((item) => item.id == id).firstOrNull;
}
