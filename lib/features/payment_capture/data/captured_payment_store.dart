import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/captured_payment.dart';

/// تخزين محلي لصندوق «رسائل الدفع» — متعمّد ما ينزامن مع السحابة:
/// نص رسائل البنك حساس، والعملية المؤكّدة هي اللي بتنحفظ بالمال وتنزامن.
class CapturedPaymentStore {
  CapturedPaymentStore(this._preferences);
  final SharedPreferences _preferences;

  static const _pendingKey = 'payment_captures.pending.v1';
  static const _seenKey = 'payment_captures.seen.v1';
  static const _maxPending = 100;
  static const _maxSeen = 400;

  List<CapturedPayment> loadPending() {
    final raw = _preferences.getString(_pendingKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List;
      return [
        for (final item in list)
          if (item is Map<String, dynamic>) ?CapturedPayment.tryFromJson(item),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> savePending(List<CapturedPayment> items) async {
    final trimmed = items.length > _maxPending ? items.sublist(0, _maxPending) : items;
    await _preferences.setString(_pendingKey, jsonEncode([for (final item in trimmed) item.toJson()]));
  }

  /// Android: التقاط إشعارات تطبيقات البنوك والمحافظ كمان (مش بس SMS).
  /// الطرف الأصلي بيقرأ نفس المفتاح من FlutterSharedPreferences.
  static const enabledKey = 'payment_capture.enabled';
  Future<void> setEnabled(bool value) => _preferences.setBool(enabledKey, value);

  static const bankAppsKey = 'payment_capture.bank_apps';
  bool get bankApps => _preferences.getBool(bankAppsKey) ?? false;
  Future<void> setBankApps(bool value) => _preferences.setBool(bankAppsKey, value);

  /// بصمات كل الرسائل اللي مرّت (معلّقة، مؤكّدة، أو متجاهلة).
  Set<String> loadSeen() => (_preferences.getStringList(_seenKey) ?? const []).toSet();

  Future<void> markSeen(Iterable<String> fingerprints) async {
    final current = _preferences.getStringList(_seenKey) ?? <String>[];
    final merged = [...current, ...fingerprints.where((item) => !current.contains(item))];
    await _preferences.setStringList(_seenKey, merged.length > _maxSeen ? merged.sublist(merged.length - _maxSeen) : merged);
  }
}
