import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/invoice.dart';

/// مستودع فواتير محلي بحت — نفس بنية `CustomerRepository`.
class InvoiceRepository {
  InvoiceRepository(this.preferences);
  static const _key = 'thimmah.business.invoices.v1';
  final SharedPreferences preferences;

  Future<List<Invoice>> load() async {
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((item) => Invoice.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _save(List<Invoice> invoices) => preferences.setString(_key, jsonEncode(invoices.map((item) => item.toJson()).toList()));

  Future<void> upsert(Invoice invoice) async {
    final invoices = await load();
    final index = invoices.indexWhere((item) => item.id == invoice.id);
    if (index < 0) {
      await _save([invoice, ...invoices]);
    } else {
      final updated = [...invoices]..[index] = invoice;
      await _save(updated);
    }
  }

  Future<void> delete(String id) async {
    final invoices = await load();
    await _save(invoices.where((item) => item.id != id).toList());
  }
}
