import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/receipt.dart';

/// مستودع فواتير محلي بحت — بلا نسخة Supabase مقابلة. الفواتير ملفات
/// صور على القرص، وربطها بالسحابة معناه رفع صور، وهذا خارج نطاق
/// ميزة v1. البيانات الوصفية (metadata) فقط بتنخزّن بـSharedPreferences،
/// والصورة الفعلية بملف JPEG مستقل تحت مجلد مستندات التطبيق.
class ReceiptRepository {
  ReceiptRepository(this.preferences);
  static const _key = 'thimmah.receipts.v1';
  final SharedPreferences preferences;

  Future<List<Receipt>> load() async {
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((item) => Receipt.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _save(List<Receipt> receipts) =>
      preferences.setString(_key, jsonEncode(receipts.map((item) => item.toJson()).toList()));

  /// مجلد الفواتير — بينشئه لو مش موجود.
  Future<Directory> receiptsDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/receipts');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// ينسخ صورة ملتقطة (من الكاميرا أو المعرض) لمجلد الفواتير الدائم
  /// باسم معرّف الفاتورة، ويرجّع المسار الجديد وحجم الملف.
  Future<({String path, int sizeBytes})> storeImage(File sourceFile, String receiptId) async {
    final dir = await receiptsDirectory();
    final destination = File('${dir.path}/$receiptId.jpg');
    final bytes = await sourceFile.readAsBytes();
    await destination.writeAsBytes(bytes);
    return (path: destination.path, sizeBytes: bytes.length);
  }

  Future<void> add(Receipt receipt) async {
    final receipts = await load();
    await _save([receipt, ...receipts]);
  }

  Future<void> update(Receipt receipt) async {
    final receipts = await load();
    final index = receipts.indexWhere((item) => item.id == receipt.id);
    if (index < 0) return;
    final updated = [...receipts]..[index] = receipt;
    await _save(updated);
  }

  /// يحذف فاتورة **وملفها على القرص** — أي حذف يدوي من الأرشيف أو
  /// العارض لازم يمرّ من هون حتى ما تتسرّب ملفات يتيمة.
  Future<void> delete(String id) async {
    final receipts = await load();
    final target = receipts.where((item) => item.id == id).firstOrNull;
    await _save(receipts.where((item) => item.id != id).toList());
    if (target == null) return;
    final file = File(target.imagePath);
    if (await file.exists()) {
      try {
        await file.delete();
      } catch (_) {
        // فشل حذف الملف الفعلي ما لازم يوقف حذف السجل — ملف يتيم
        // أهون من استثناء غير معالج بمنتصف عملية حذف.
      }
    }
  }

  /// يفكّ ربط كل فواتير عملية محذوفة (`transactionId = null`) بدل
  /// حذفها — الأرشيف يدعم تصفّح الفواتير غير المربوطة بتصميم مقصود.
  Future<void> unlinkTransaction(String transactionId) async {
    final receipts = await load();
    var changed = false;
    final updated = receipts.map((item) {
      if (item.transactionId != transactionId) return item;
      changed = true;
      return item.copyWith(clearTransactionId: true);
    }).toList();
    if (changed) await _save(updated);
  }
}
