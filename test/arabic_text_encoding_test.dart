import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/people/domain/person.dart';

void main() {
  test('no source file contains double-encoded Arabic', () {
    // عربي UTF-8 انقرا كـWindows-1252 (Ø/Ù) أو كـWindows-1256 (ط/ظ ورموز).
    final broken = RegExp(
      '[\u00D8\u00D9][\u0080-\u00FF\u0152-\u017E\u0192\u02C6\u02DC\u2013-\u2122]'
      '|(?:[\u0637\u0638][\u00A2-\u00AA\u00AC-\u00B9\u2020\u2021\u201E\u2026\u02C6]){2}|\uFFFD',
    );
    final hits = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart') && !file.path.endsWith('.arb')) continue;
      final lines = const LineSplitter().convert(file.readAsStringSync());
      for (var i = 0; i < lines.length; i++) {
        if (broken.hasMatch(lines[i])) hits.add('${file.path}:${i + 1}');
      }
    }
    expect(hits, isEmpty);
  });

  // نفس الخراب اللي صار بنسخة 1.0.7، مولّد من النص الأصلي.
  String mangle(String text) {
    const cp1252 = {0x84: 0x201E, 0x86: 0x2020, 0x88: 0x02C6, 0x8A: 0x0160};
    return String.fromCharCodes(utf8.encode(text).map((b) => cp1252[b] ?? b));
  }

  Map<String, dynamic> debt(String note) => {'id': 'd', 'note': note, 'amount': 5, 'date': '2026-11-10T00:00:00.000', 'direction': 'owedToMe'};
  Map<String, dynamic> finance(String note) => {'id': 'f', 'note': note, 'amount': 5, 'type': 'expense', 'categoryId': 'c', 'accountId': 'a', 'date': '2026-11-10T00:00:00.000'};

  test('default notes saved broken by 1.0.7 are read back correctly', () {
    for (final note in ['دفعة', 'دين جديد']) {
      expect(DebtTransaction.fromJson(debt(mangle(note))).note, note);
    }
    expect(FinanceTransaction.fromJson(finance(mangle('تسوية الحساب'))).note, 'تسوية الحساب');
  });

  test('notes written by the user are left untouched', () {
    for (final note in ['دفعة أولى', 'Øre 50', '', 'قهوة']) {
      expect(DebtTransaction.fromJson(debt(note)).note, note);
      expect(FinanceTransaction.fromJson(finance(note)).note, note);
    }
  });
}
