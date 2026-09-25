import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/rent_models.dart';

/// مستودع عقود الإيجار — محلي بحت، نفس بنية `CustomerRepository`.
/// الدفعات نفسها تنعكس بـ«المال» عبر `FinanceController` (اللي عنده
/// مزامنته السحابية الخاصة)، والعقد المشترك له مستودعه على Supabase
/// (`SupabaseSharedRentRepository`) — فهون بس بيانات العقد المحلية.
class RentRepository {
  RentRepository(this.preferences);
  static const _key = 'thimmah.rent.contracts.v1';
  static const _receiptSequenceKey = 'thimmah.rent.receiptSequence.v1';
  final SharedPreferences preferences;

  Future<List<RentContract>> load() async {
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((item) => RentContract.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveAll(List<RentContract> contracts) => preferences.setString(_key, jsonEncode(contracts.map((item) => item.toJson()).toList()));

  /// رقم إيصال متسلسل لكل سنة: RC-2026-0094.
  Future<String> nextReceiptNumber(DateTime date) async {
    final next = (preferences.getInt(_receiptSequenceKey) ?? 0) + 1;
    await preferences.setInt(_receiptSequenceKey, next);
    return 'RC-${date.year}-${next.toString().padLeft(4, '0')}';
  }

  /// ينسخ ملفاً مختاراً (صورة عقار، ملف عقد، إثبات دفع) لمجلد دائم —
  /// ملفات image_picker/file_picker مؤقتة وممكن النظام يمسحها.
  Future<String> storeFile(File source) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/rent_files');
    if (!await dir.exists()) await dir.create(recursive: true);
    final extension = source.path.contains('.') ? source.path.split('.').last.toLowerCase() : 'jpg';
    final destination = File('${dir.path}/${DateTime.now().microsecondsSinceEpoch}.$extension');
    await destination.writeAsBytes(await source.readAsBytes());
    return destination.path;
  }
}
