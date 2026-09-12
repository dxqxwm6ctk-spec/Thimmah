import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/core/backup/backup_service.dart';

String _backup({int version = 2, List<Map<String, dynamic>>? people, Map<String, dynamic>? finance}) =>
    jsonEncode({
      'version': version,
      'exportedAt': '2026-09-12T10:00:00.000',
      'people': people ?? [
        {'id': 'p1', 'name': 'سالم', 'initials': 'س', 'colorValue': 1, 'transactions': [
          {'id': 't1', 'note': 'د', 'amount': 100.0, 'date': '2026-01-01T00:00:00.000',
           'direction': 'owedToMe', 'kind': 'debt'}]},
      ],
      'finance': finance ?? {'version': 1},
    });

void main() {
  final service = LocalBackupService();

  test('reads a current-version backup', () {
    final data = service.parseBackup(_backup());
    expect(data.people.single.name, 'سالم');
    expect(data.people.single.balance, 100);
  });

  test('still reads an older supported version (forward compatibility)', () {
    // هذا هو العطل اللي كان: `version != version` كان يرفض كل نسخة أقدم.
    final data = service.parseBackup(_backup(version: 1));
    expect(data.people.single.name, 'سالم');
  });

  test('rejects a newer version instead of silently dropping fields', () {
    expect(() => service.parseBackup(_backup(version: 99)), throwsA(isA<BackupException>()));
  });

  test('rejects corrupted json', () {
    expect(() => service.parseBackup('{ليس json'), throwsA(isA<BackupException>()));
  });

  test('rejects truncated json', () {
    final full = _backup();
    expect(() => service.parseBackup(full.substring(0, full.length ~/ 2)),
        throwsA(isA<BackupException>()));
  });

  test('rejects duplicate person ids — would overwrite a record', () {
    expect(() => service.parseBackup(_backup(people: [
      {'id': 'dup', 'name': 'أ', 'initials': 'أ', 'colorValue': 1, 'transactions': []},
      {'id': 'dup', 'name': 'ب', 'initials': 'ب', 'colorValue': 1, 'transactions': []},
    ])), throwsA(isA<BackupException>()));
  });

  test('rejects duplicate transaction ids within a person', () {
    expect(() => service.parseBackup(_backup(people: [
      {'id': 'p1', 'name': 'س', 'initials': 'س', 'colorValue': 1, 'transactions': [
        {'id': 'same', 'note': 'د', 'amount': 10.0, 'date': '2026-01-01T00:00:00.000', 'direction': 'owedToMe', 'kind': 'debt'},
        {'id': 'same', 'note': 'د', 'amount': 20.0, 'date': '2026-01-01T00:00:00.000', 'direction': 'owedToMe', 'kind': 'debt'},
      ]},
    ])), throwsA(isA<BackupException>()));
  });

  test('rejects non-positive amounts', () {
    expect(() => service.parseBackup(_backup(people: [
      {'id': 'p1', 'name': 'س', 'initials': 'س', 'colorValue': 1, 'transactions': [
        {'id': 't1', 'note': 'د', 'amount': -5.0, 'date': '2026-01-01T00:00:00.000', 'direction': 'owedToMe', 'kind': 'debt'},
      ]},
    ])), throwsA(isA<BackupException>()));
  });

  test('one bad record aborts the whole import — no partial state', () {
    expect(() => service.parseBackup(_backup(people: [
      {'id': 'p1', 'name': 'سليم', 'initials': 'س', 'colorValue': 1, 'transactions': []},
      {'id': 'p2', 'name': 'مكسور'}, // ناقص حقول إلزامية
    ])), throwsA(isA<BackupException>()));
  });

  test('round-trips a large dataset', () {
    final many = List.generate(2000, (i) => {
      'id': 'p$i', 'name': 'شخص$i', 'initials': 'ش', 'colorValue': 1,
      'transactions': [{'id': 'p$i-t', 'note': 'د', 'amount': 1.0,
        'date': '2026-01-01T00:00:00.000', 'direction': 'owedToMe', 'kind': 'debt'}],
    });
    final data = service.parseBackup(_backup(people: many));
    expect(data.people.length, 2000);
  });
}
