import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/financial_summary.dart';
import 'package:thimmah/features/people/domain/person.dart';

void main() {
  group('FinancialSummary', () {
    test('combines cash, receivables, and liabilities into one net position', () {
      final finance = FinanceSnapshot(accounts: const [
        Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 200),
      ]);
      final people = [
        Person(id: 'p1', name: 'أحمد', initials: 'أ', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 100, date: DateTime(2026, 1), direction: DebtDirection.owedToMe),
        ]),
        Person(id: 'p2', name: 'سارة', initials: 'س', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd2', note: 'دين', amount: 40, date: DateTime(2026, 1), direction: DebtDirection.owedByMe),
        ]),
      ];
      final debts = DebtSummary(people: people);
      final summary = FinancialSummary.from(finance: finance, debts: debts);

      expect(summary.cashBalance, 200);
      expect(summary.receivables, 100);
      expect(summary.liabilities, 40);
      expect(summary.netPosition, 260); // 200 + 100 - 40
    });

    test('a debt or payment never changes cash balance', () {
      final finance = FinanceSnapshot(accounts: const [
        Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 500),
      ]);
      final peopleBefore = <Person>[];
      final peopleAfter = [
        Person(id: 'p1', name: 'أحمد', initials: 'أ', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 300, date: DateTime(2026, 1), direction: DebtDirection.owedToMe),
        ]),
      ];

      final before = FinancialSummary.from(finance: finance, debts: DebtSummary(people: peopleBefore));
      final after = FinancialSummary.from(finance: finance, debts: DebtSummary(people: peopleAfter));

      expect(before.cashBalance, after.cashBalance,
          reason: 'debts/payments are a separate ledger and must not touch account cash balances');
      expect(after.netPosition, before.netPosition + 300);
    });

    test('net position with only liabilities can go negative', () {
      final finance = const FinanceSnapshot();
      final people = [
        Person(id: 'p1', name: 'خالد', initials: 'خ', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 150, date: DateTime(2026, 1), direction: DebtDirection.owedByMe),
        ]),
      ];
      final summary = FinancialSummary.from(finance: finance, debts: DebtSummary(people: people));
      expect(summary.cashBalance, 0);
      expect(summary.netPosition, -150);
    });

    test('netCashFlow mirrors income minus expenses for the month', () {
      final finance = FinanceSnapshot(accounts: const [
        Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 0),
      ], transactions: [
        FinanceTransaction(id: 't1', amount: 1000, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a1', date: DateTime.now()),
        FinanceTransaction(id: 't2', amount: 300, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime.now()),
      ]);
      final summary = FinancialSummary.from(finance: finance, debts: const DebtSummary(people: []));
      expect(summary.income, 1000);
      expect(summary.expenses, 300);
      expect(summary.netCashFlow, 700);
    });
  });
}
