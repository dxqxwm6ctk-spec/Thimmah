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
  /// إصدار صيغة النسخة الاحتياطية اللي بنكتبها.
  static const version = 2;

  /// أقدم إصدار بنقدر نقرأه.
  ///
  /// المنطق القديم كان `decoded['version'] != version` — يعني أول ما
  /// نطلع إصداراً جديداً، كل النسخ المحفوظة عند المستخدمين بتصير غير
  /// قابلة للاستيراد. هلق منقبل أي إصدار ضمن المدى وبنرقّيه عند القراءة.
  static const minimumSupportedVersion = 1;

  @override
  Future<void> exportData({required List<Person> people, required FinanceSnapshot finance}) async {
    final payload = jsonEncode({'version': version, 'exportedAt': DateTime.now().toIso8601String(), 'people': people.map((person) => person.toJson()).toList(), 'finance': finance.toJson()});
    await Share.shareXFiles([XFile.fromData(Uint8List.fromList(utf8.encode(payload)), name: 'thimmah-backup.json', mimeType: 'application/json')]);
  }

  @override
  Future<BackupData> importData() async {
    final result = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom, allowedExtensions: ['json']);
    if (result == null || result.files.single.bytes == null) throw const BackupException('لم يتم اختيار ملف');
    return parseBackup(utf8.decode(result.files.single.bytes!));
  }

  /// تحليل محتوى النسخة والتحقق منه — مفصول عن اختيار الملف حتى يكون
  /// قابلاً للاختبار مباشرة.
  BackupData parseBackup(String contents) {
    try {
      final decoded = jsonDecode(contents) as Map<String, dynamic>;
      final fileVersion = decoded['version'];
      if (fileVersion is! int) throw const BackupException('ملف النسخة الاحتياطية غير صالح');
      if (fileVersion < minimumSupportedVersion) {
        throw const BackupException('إصدار النسخة الاحتياطية قديم جداً وغير مدعوم');
      }
      if (fileVersion > version) {
        // ملف من إصدار أحدث من التطبيق: بنرفضه بوضوح بدل ما نقرأ
        // حقولاً ما منعرفها ونفقد جزءاً من البيانات بصمت.
        throw const BackupException('هذه النسخة من إصدار أحدث، حدّث التطبيق أولاً');
      }

      final rawPeople = decoded['people'];
      if (rawPeople is! List) throw const BackupException('ملف النسخة الاحتياطية غير صالح');
      final rawFinance = decoded['finance'];
      if (rawFinance is! Map) throw const BackupException('ملف النسخة الاحتياطية غير صالح');

      // نحلّل **كل** السجلات قبل ما نرجّع أي إشي. لو انكسر سجل واحد
      // بترتمي BackupException وما بينكتب ولا سجل — بدل ما نستورد نصف
      // البيانات ونترك المستخدم بحالة مبتورة.
      final people = <Person>[];
      for (var index = 0; index < rawPeople.length; index++) {
        final item = rawPeople[index];
        if (item is! Map) throw BackupException('سجل الشخص رقم ${index + 1} غير صالح');
        try {
          people.add(Person.fromJson(Map<String, dynamic>.from(item)));
        } catch (_) {
          throw BackupException('سجل الشخص رقم ${index + 1} غير صالح');
        }
      }

      _validate(people);

      final finance = FinanceSnapshot.fromJson(Map<String, dynamic>.from(rawFinance));
      return BackupData(people: people, finance: finance);
    } on BackupException {
      rethrow;
    } catch (_) {
      throw const BackupException('ملف النسخة الاحتياطية غير صالح');
    }
  }

  /// فحوصات سلامة قبل أي كتابة.
  ///
  /// أهمها كشف المعرّفات المكرّرة: المولّد القديم كان مبنياً على الطابع
  /// الزمني وبيتصادم بكثرة داخل الحلقات السريعة، فممكن تكون في نسخ
  /// قديمة عند المستخدمين فيها معرّفات مكرّرة. استيرادها بلا فحص
  /// بيخلّي سجلاً يكتب فوق الثاني ويختفي دَين.
  void _validate(List<Person> people) {
    final personIds = <String>{};
    for (final person in people) {
      if (person.id.isEmpty) throw const BackupException('ملف النسخة الاحتياطية غير صالح');
      if (!personIds.add(person.id)) {
        throw BackupException('النسخة فيها أشخاص بمعرّف مكرّر (${person.name})');
      }
      final transactionIds = <String>{};
      for (final transaction in person.transactions) {
        if (transaction.id.isEmpty) throw const BackupException('ملف النسخة الاحتياطية غير صالح');
        if (!transactionIds.add(transaction.id)) {
          throw BackupException('النسخة فيها عمليات بمعرّف مكرّر عند ${person.name}');
        }
        if (transaction.amount <= 0) {
          throw BackupException('النسخة فيها مبلغ غير صالح عند ${person.name}');
        }
      }
    }
  }
}
