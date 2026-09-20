import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/customer.dart';

/// مستودع عملاء/موردين محلي بحت — نفس بنية `LocalPeopleRepository` بس
/// بلا واجهة Supabase مقابلة (خارج نطاق هذه الدفعة).
class CustomerRepository {
  CustomerRepository(this.preferences);
  static const _key = 'thimmah.business.customers.v1';
  final SharedPreferences preferences;

  Future<List<Customer>> load() async {
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((item) => Customer.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _save(List<Customer> customers) => preferences.setString(_key, jsonEncode(customers.map((item) => item.toJson()).toList()));

  Future<void> upsert(Customer customer) async {
    final customers = await load();
    final index = customers.indexWhere((item) => item.id == customer.id);
    if (index < 0) {
      await _save([...customers, customer]);
    } else {
      final updated = [...customers]..[index] = customer;
      await _save(updated);
    }
  }

  Future<void> delete(String id) async {
    final customers = await load();
    await _save(customers.where((item) => item.id != id).toList());
  }
}
