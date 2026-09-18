import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/core/export/csv_export.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/people/domain/person.dart';

List<String> _lines(String csv) => csv.split('\n').where((line) => line.isNotEmpty).toList();

void main() {
  group('buildTransactionsCsv', () {
    test('starts with a UTF-8 BOM so Excel renders Arabic correctly', () {
      final csv = buildTransactionsCsv(const FinanceSnapshot());
      expect(csv.startsWith('﻿'), isTrue);
    });

    test('includes a header row even with no transactions', () {
      final csv = buildTransactionsCsv(const FinanceSnapshot());
      final lines = _lines(csv);
      expect(lines, hasLength(1));
      expect(lines.first, contains('التاريخ'));
    });

    test('resolves category and account names instead of raw ids', () {
      final finance = FinanceSnapshot(
        accounts: const [Account(id: 'a1', name: 'المحفظة', type: AccountType.cash, currency: 'JOD', openingBalance: 0)],
        categories: const [FinanceCategory(id: 'c1', name: 'طعام', iconCode: 0, type: FinanceCategoryType.expense)],
        transactions: [FinanceTransaction(id: 't1', amount: 12.5, type: FinanceTransactionType.expense, categoryId: 'c1', accountId: 'a1', date: DateTime(2026, 1, 5), note: 'غداء')],
      );
      final csv = buildTransactionsCsv(finance);
      expect(csv, contains('المحفظة'));
      expect(csv, contains('طعام'));
      expect(csv, contains('غداء'));
    });

    test('falls back to the raw id when a category or account was deleted', () {
      final finance = FinanceSnapshot(
        transactions: [FinanceTransaction(id: 't1', amount: 5, type: FinanceTransactionType.expense, categoryId: 'missing-cat', accountId: 'missing-acct', date: DateTime(2026, 1, 5))],
      );
      final csv = buildTransactionsCsv(finance);
      expect(csv, contains('missing-cat'));
      expect(csv, contains('missing-acct'));
    });

    test('escapes a note containing a comma per RFC 4180', () {
      final finance = FinanceSnapshot(
        accounts: const [Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 0)],
        transactions: [FinanceTransaction(id: 't1', amount: 5, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 5), note: 'قهوة, حليب')],
      );
      final csv = buildTransactionsCsv(finance);
      expect(csv, contains('"قهوة, حليب"'));
    });

    test('escapes a note containing a double quote by doubling it', () {
      final finance = FinanceSnapshot(
        accounts: const [Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 0)],
        transactions: [FinanceTransaction(id: 't1', amount: 5, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 5), note: 'وصف "خاص"')],
      );
      final csv = buildTransactionsCsv(finance);
      expect(csv, contains('"وصف ""خاص"""'));
    });

    test('escapes a note containing a newline', () {
      final finance = FinanceSnapshot(
        accounts: const [Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 0)],
        transactions: [FinanceTransaction(id: 't1', amount: 5, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 5), note: 'سطر1\nسطر2')],
      );
      final csv = buildTransactionsCsv(finance);
      expect(csv, contains('"سطر1\nسطر2"'));
    });

    test('sorts rows newest first', () {
      final finance = FinanceSnapshot(
        accounts: const [Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 0)],
        transactions: [
          FinanceTransaction(id: 't1', amount: 1, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 1), note: 'قديم'),
          FinanceTransaction(id: 't2', amount: 2, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 6, 1), note: 'حديث'),
        ],
      );
      final lines = _lines(buildTransactionsCsv(finance));
      expect(lines[1], contains('حديث'));
      expect(lines[2], contains('قديم'));
    });

    test('a transfer includes the destination account name in its own column', () {
      final finance = FinanceSnapshot(
        accounts: const [
          Account(id: 'a1', name: 'من', type: AccountType.cash, currency: 'JOD', openingBalance: 0),
          Account(id: 'a2', name: 'إلى', type: AccountType.bank, currency: 'JOD', openingBalance: 0),
        ],
        transactions: [FinanceTransaction(id: 't1', amount: 20, type: FinanceTransactionType.transfer, categoryId: 'transfer', accountId: 'a1', toAccountId: 'a2', date: DateTime(2026, 1, 1))],
      );
      final csv = buildTransactionsCsv(finance);
      expect(csv, contains('من'));
      expect(csv, contains('إلى'));
    });
  });

  group('buildAccountStatementCsv', () {
    test('computes a running balance after each transaction, matching balanceFor at the end', () {
      final finance = FinanceSnapshot(
        accounts: const [Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 100)],
        transactions: [
          FinanceTransaction(id: 't1', amount: 50, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 1)),
          FinanceTransaction(id: 't2', amount: 30, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 2)),
        ],
      );
      final csv = buildAccountStatementCsv(finance, 'a1');
      final lines = _lines(csv);
      expect(lines, hasLength(3)); // header + 2 rows
      expect(lines.last, contains('120')); // 100 + 50 - 30
      expect(finance.balanceFor('a1'), 120);
    });

    test('an unknown account produces a header-only CSV, not an error', () {
      final csv = buildAccountStatementCsv(const FinanceSnapshot(), 'ghost');
      expect(_lines(csv), hasLength(1));
    });

    test('only includes transactions touching that account', () {
      final finance = FinanceSnapshot(
        accounts: const [
          Account(id: 'a1', name: 'واحد', type: AccountType.cash, currency: 'JOD', openingBalance: 0),
          Account(id: 'a2', name: 'اثنان', type: AccountType.cash, currency: 'JOD', openingBalance: 0),
        ],
        transactions: [
          FinanceTransaction(id: 't1', amount: 10, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 1)),
          FinanceTransaction(id: 't2', amount: 20, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a2', date: DateTime(2026, 1, 1)),
        ],
      );
      final lines = _lines(buildAccountStatementCsv(finance, 'a1'));
      expect(lines, hasLength(2)); // header + t1 only
    });
  });

  group('buildDebtStatementCsv', () {
    test('includes every person\'s every transaction with direction and kind', () {
      final people = [
        Person(id: 'p1', name: 'أحمد', initials: 'أ', colorValue: 0, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 50, date: DateTime(2026, 1, 1), direction: DebtDirection.owedToMe),
          DebtTransaction(id: 'd2', note: 'دفعة', amount: 20, date: DateTime(2026, 1, 2), direction: DebtDirection.owedToMe, kind: TransactionKind.payment),
        ]),
      ];
      final csv = buildDebtStatementCsv(people);
      final lines = _lines(csv);
      expect(lines, hasLength(3)); // header + 2 transactions
      expect(csv, contains('أحمد'));
      expect(csv, contains('دَين'));
      expect(csv, contains('دفعة'));
    });

    test('an empty people list produces a header-only CSV', () {
      final csv = buildDebtStatementCsv(const []);
      expect(_lines(csv), hasLength(1));
    });
  });
}
