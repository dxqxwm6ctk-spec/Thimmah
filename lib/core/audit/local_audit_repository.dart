import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'audit_entry.dart';
import 'audit_repository.dart';

/// سجل تدقيق محلي للضيف — أضعف من السحابي (بلا RLS تمنع التعديل)، لكن
/// أفضل من عدم وجود سجل إطلاقاً لمستخدم بلا حساب. سقف 500 سطر حتى لا
/// ينتفخ `SharedPreferences` بلا حدود على جهاز واحد بمرور الوقت.
class LocalAuditRepository implements AuditRepository {
  LocalAuditRepository(this.preferences);
  static const _storageKey = 'thimmah.audit.v1';
  static const _maxEntries = 500;
  final SharedPreferences preferences;

  @override
  Future<void> record(AuditEntry entry) async {
    final entries = await loadHistory();
    entries.insert(0, entry);
    if (entries.length > _maxEntries) entries.removeRange(_maxEntries, entries.length);
    await preferences.setString(_storageKey, jsonEncode(entries.map((item) => item.toJson()).toList()));
  }

  @override
  Future<List<AuditEntry>> loadHistory() async {
    final raw = preferences.getString(_storageKey);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((item) => AuditEntry.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    } catch (_) {
      return [];
    }
  }
}
