import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/people/domain/person.dart';
import '../../features/finance/domain/finance_models.dart';

final backupServiceProvider = Provider<BackupService>((ref) => LocalBackupService());

class BackupException implements Exception {
  const BackupException(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract interface class BackupService {
  Future<void> exportData({required List<Person> people, required FinanceSnapshot finance});
  Future<BackupData> importData();
}

class BackupData {
  const BackupData({required this.people, required this.finance});
  final List<Person> people;
  final FinanceSnapshot finance;
}

class LocalBackupService implements BackupService {
  static const version = 1;

  @override
  Future<void> exportData({required List<Person> people, required FinanceSnapshot finance}) async {
    final payload = jsonEncode({'version': version, 'exportedAt': DateTime.now().toIso8601String(), 'people': people.map((person) => person.toJson()).toList(), 'finance': finance.toJson()});
    await Share.shareXFiles([XFile.fromData(Uint8List.fromList(utf8.encode(payload)), name: 'thimmah-backup.json', mimeType: 'application/json')]);
  }

  @override
  Future<BackupData> importData() async {
    final result = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom, allowedExtensions: ['json']);
    if (result == null || result.files.single.bytes == null) throw const BackupException('لم يتم اختيار ملف');
    try {
      final decoded = jsonDecode(utf8.decode(result.files.single.bytes!)) as Map<String, dynamic>;
      if (decoded['version'] != version) throw const BackupException('إصدار النسخة الاحتياطية غير مدعوم');
      final rawPeople = decoded['people'];
      if (rawPeople is! List) throw const BackupException('ملف النسخة الاحتياطية غير صالح');
      final people = rawPeople.map((item) => Person.fromJson(Map<String, dynamic>.from(item as Map))).toList();
      final rawFinance = decoded['finance'];
      if (rawFinance is! Map) throw const BackupException('ملف النسخة الاحتياطية غير صالح');
      return BackupData(people: people, finance: FinanceSnapshot.fromJson(Map<String, dynamic>.from(rawFinance)));
    } on BackupException {
      rethrow;
    } catch (_) {
      throw const BackupException('ملف النسخة الاحتياطية غير صالح');
    }
  }
}
