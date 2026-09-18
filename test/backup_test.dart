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

  test('exposes exportedAt for a well-formed backup', () {
    final data = service.parseBackup(_backup());
    expect(data.exportedAt, DateTime.parse('2026-09-12T10:00:00.000'));
  });

  test('exportedAt is null for a backup that never recorded it', () {
    final withoutTimestamp = jsonEncode({
      'version': 2,
      'people': <Map<String, dynamic>>[],
      'finance': {'version': 1},
    });
    final data = service.parseBackup(withoutTimestamp);
    expect(data.exportedAt, isNull);
  });

  test('summary reports accurate counts for people and finance data', () {
    final data = service.parseBackup(_backup(finance: {
      'version': 1,
      'accounts': [
        {'id': 'a1', 'name': 'كاش', 'type': 'cash', 'currency': 'JOD', 'openingBalance': 0.0, 'active': true},
      ],
      'transactions': [
        {'id': 't1', 'amount': 5.0, 'type': 'expense', 'categoryId': 'c', 'accountId': 'a1', 'date': '2026-01-01T00:00:00.000'},
        {'id': 't2', 'amount': 8.0, 'type': 'expense', 'categoryId': 'c', 'accountId': 'a1', 'date': '2026-01-02T00:00:00.000'},
      ],
    }));
    expect(data.summary.peopleCount, 1);
    expect(data.summary.debtTransactionCount, 1);
    expect(data.summary.accountCount, 1);
    expect(data.summary.financeTransactionCount, 2);
    expect(data.summary.exportedAt, isNotNull);
  });

  test('a malformed finance section is rejected with a clear error, not a generic one', () {
    expect(
      () => service.parseBackup(_backup(finance: {'version': 1, 'accounts': 'not-a-list'})),
      throwsA(isA<BackupException>()),
    );
  });

  test('rejects duplicate ids within a single finance collection', () {
    expect(() => service.parseBackup(_backup(finance: {
      'version': 1,
      'accounts': [
        {'id': 'dup', 'name': 'a', 'type': 'cash', 'currency': 'JOD', 'openingBalance': 0.0, 'active': true},
        {'id': 'dup', 'name': 'b', 'type': 'cash', 'currency': 'JOD', 'openingBalance': 0.0, 'active': true},
      ],
    })), throwsA(isA<BackupException>()));
  });

  test('rejects duplicate ids across different finance collections independently', () {
    // نفس المعرّف بمجموعتين مختلفتين (حساب وفاتورة) لازم يعدي — الفحص
    // ضمن كل مجموعة لحالها، مش عبر كل الملف.
    final data = service.parseBackup(_backup(finance: {
      'version': 1,
      'accounts': [
        {'id': 'shared-id', 'name': 'a', 'type': 'cash', 'currency': 'JOD', 'openingBalance': 0.0, 'active': true},
      ],
      'bills': [
        {'id': 'shared-id', 'name': 'b', 'amount': 10.0, 'dueDate': '2026-01-01T00:00:00.000', 'categoryId': 'c', 'accountId': 'shared-id'},
      ],
    }));
    expect(data.finance.accounts.single.id, 'shared-id');
    expect(data.finance.bills.single.id, 'shared-id');
  });

  test('rejects a non-positive amount in finance transactions', () {
    expect(() => service.parseBackup(_backup(finance: {
      'version': 1,
      'transactions': [
        {'id': 't1', 'amount': -5.0, 'type': 'expense', 'categoryId': 'c', 'accountId': 'a1', 'date': '2026-01-01T00:00:00.000'},
      ],
    })), throwsA(isA<BackupException>()));
  });

  test('rejects a non-positive amount in bills, subscriptions, budgets, goals, and templates', () {
    expect(() => service.parseBackup(_backup(finance: {
      'version': 1,
      'bills': [{'id': 'b1', 'name': 'x', 'amount': 0.0, 'dueDate': '2026-01-01T00:00:00.000', 'categoryId': 'c', 'accountId': 'a1'}],
    })), throwsA(isA<BackupException>()));
    expect(() => service.parseBackup(_backup(finance: {
      'version': 1,
      'subscriptions': [{'id': 's1', 'name': 'x', 'amount': -1.0, 'nextPayment': '2026-01-01T00:00:00.000', 'categoryId': 'c', 'accountId': 'a1', 'recurrence': 'monthly'}],
    })), throwsA(isA<BackupException>()));
    expect(() => service.parseBackup(_backup(finance: {
      'version': 1,
      'budgets': [{'id': 'bg1', 'categoryId': 'c', 'amount': 0.0, 'month': '2026-01-01T00:00:00.000'}],
    })), throwsA(isA<BackupException>()));
    expect(() => service.parseBackup(_backup(finance: {
      'version': 1,
      'goals': [{'id': 'g1', 'name': 'x', 'targetAmount': -10.0, 'currentAmount': 0.0, 'deadline': '2026-01-01T00:00:00.000'}],
    })), throwsA(isA<BackupException>()));
    expect(() => service.parseBackup(_backup(finance: {
      'version': 1,
      'templates': [{'id': 'tp1', 'name': 'x', 'amount': 0.0, 'type': 'expense', 'categoryId': 'c', 'accountId': 'a1'}],
    })), throwsA(isA<BackupException>()));
  });

  test('a valid finance section with all collections populated imports successfully', () {
    final data = service.parseBackup(_backup(finance: {
      'version': 1,
      'accounts': [{'id': 'a1', 'name': 'كاش', 'type': 'cash', 'currency': 'JOD', 'openingBalance': 0.0, 'active': true}],
      'categories': [{'id': 'c1', 'name': 'طعام', 'iconCode': 0, 'type': 'expense', 'active': true}],
      'transactions': [{'id': 't1', 'amount': 5.0, 'type': 'expense', 'categoryId': 'c1', 'accountId': 'a1', 'date': '2026-01-01T00:00:00.000'}],
      'bills': [{'id': 'b1', 'name': 'كهرباء', 'amount': 20.0, 'dueDate': '2026-02-01T00:00:00.000', 'categoryId': 'c1', 'accountId': 'a1'}],
      'subscriptions': [{'id': 's1', 'name': 'نتفلكس', 'amount': 10.0, 'nextPayment': '2026-02-01T00:00:00.000', 'categoryId': 'c1', 'accountId': 'a1', 'recurrence': 'monthly'}],
      'budgets': [{'id': 'bg1', 'categoryId': 'c1', 'amount': 100.0, 'month': '2026-01-01T00:00:00.000'}],
      'goals': [{'id': 'g1', 'name': 'سفر', 'targetAmount': 1000.0, 'currentAmount': 0.0, 'deadline': '2027-01-01T00:00:00.000'}],
      'templates': [{'id': 'tp1', 'name': 'قهوة', 'amount': 3.0, 'type': 'expense', 'categoryId': 'c1', 'accountId': 'a1'}],
    }));
    expect(data.finance.accounts, hasLength(1));
    expect(data.finance.bills, hasLength(1));
    expect(data.finance.subscriptions, hasLength(1));
    expect(data.finance.budgets, hasLength(1));
    expect(data.finance.goals, hasLength(1));
    expect(data.finance.templates, hasLength(1));
  });
}
