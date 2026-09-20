import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/company.dart';

/// مستودع ملف المنشأة — محلي بحت (بلا نسخة Supabase مقابلة)، سجل واحد
/// فقط لكل تنصيب. نفس أسلوب `ReceiptRepository`: البيانات الوصفية
/// بـSharedPreferences، وملف الشعار الفعلي (لو وُجد) على القرص.
class CompanyRepository {
  CompanyRepository(this.preferences);
  static const _key = 'thimmah.company.v1';
  final SharedPreferences preferences;

  Future<Company?> load() async {
    final raw = preferences.getString(_key);
    if (raw == null) return null;
    try {
      return Company.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return null;
    }
  }

  Future<void> save(Company company) => preferences.setString(_key, jsonEncode(company.toJson()));

  /// مجلد شعارات المنشأة — بينشئه لو مش موجود.
  Future<Directory> logosDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/company_logo');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// ينسخ صورة شعار مختارة لمجلد دائم ويرجّع مسارها الجديد.
  Future<String> storeLogo(File sourceFile, String companyId) async {
    final dir = await logosDirectory();
    final destination = File('${dir.path}/$companyId.jpg');
    final bytes = await sourceFile.readAsBytes();
    await destination.writeAsBytes(bytes);
    return destination.path;
  }
}
