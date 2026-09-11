import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/finance_models.dart';
import '../domain/finance_repository.dart';

class LocalFinanceRepository implements FinanceRepository {
  LocalFinanceRepository(this.preferences);
  static const key = 'thimmah.finance.v1';
  final SharedPreferences preferences;
  @override
  Future<FinanceSnapshot> load() async {
    final raw = preferences.getString(key);
    if (raw == null) return const FinanceSnapshot();
    try { return FinanceSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>); } catch (_) { return const FinanceSnapshot(); }
  }
  @override
  Future<void> save(FinanceSnapshot snapshot) async => preferences.setString(key, jsonEncode(snapshot.toJson()));
}
