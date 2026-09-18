import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/net_position_history.dart';
import 'package:thimmah/features/people/domain/person.dart';

void main() {
  group('buildNetPositionHistory', () {
    test('returns an empty list when there is no activity at all', () {
      final history = buildNetPositionHistory(finance: const FinanceSnapshot(), people: const []);
      expect(history, isEmpty);
    });

    test('one point per month from the earliest activity to the current month', () {
      final now = DateTime.now();
      final threeMonthsAgo = DateTime(now.year, now.month - 2);
      final finance = FinanceSnapshot(accounts: [
        const Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 0),
      ], transactions: [
        FinanceTransaction(id: 't1', amount: 100, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a1', date: threeMonthsAgo),
      ]);
      final history = buildNetPositionHistory(finance: finance, people: const []);
      expect(history, hasLength(3), reason: 'threeMonthsAgo through the current month inclusive is 3 months');
      expect(history.first.month, DateTime(threeMonthsAgo.year, threeMonthsAgo.month));
      expect(history.last.month, DateTime(now.year, now.month));
    });

    test('cash balance accumulates income and expenses up to each month-end', () {
      final finance = FinanceSnapshot(accounts: [
        const Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 100),
      ], transactions: [
        FinanceTransaction(id: 't1', amount: 200, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 6, 15)),
        FinanceTransaction(id: 't2', amount: 50, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 7, 10)),
      ]);
      // نبني بنطاق يشمل يونيو ويوليو صراحة عبر maxMonths كافٍ.
      final history = buildNetPositionHistory(finance: finance, people: const [], maxMonths: 24);
      final june = history.firstWhere((point) => point.month == DateTime(2026, 6));
      expect(june.cashBalance, 300, reason: 'opening 100 + income 200, expense not yet posted');
      final july = history.firstWhere((point) => point.month == DateTime(2026, 7));
      expect(july.cashBalance, 250, reason: '300 - expense 50');
    });

    test('receivables and liabilities reflect only debts recorded by each month-end', () {
      // شخصان منفصلان حتى الرصيد الصافي لكل شخص ما يتصافى مع الثاني —
      // نفس منطق DebtSummary (owedToMe/owedByMe بيصافي كل شخص لحاله قبل الجمع).
      final people = [
        Person(id: 'p1', name: 'أحمد', initials: 'أ', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 100, date: DateTime(2026, 6, 5), direction: DebtDirection.owedToMe),
        ]),
        Person(id: 'p2', name: 'سارة', initials: 'س', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd2', note: 'دين', amount: 40, date: DateTime(2026, 7, 5), direction: DebtDirection.owedByMe),
        ]),
      ];
      final history = buildNetPositionHistory(finance: const FinanceSnapshot(), people: people, maxMonths: 24);
      final june = history.firstWhere((point) => point.month == DateTime(2026, 6));
      expect(june.receivables, 100);
      expect(june.liabilities, 0, reason: 'the owedByMe debt has not happened yet as of June');
      final july = history.firstWhere((point) => point.month == DateTime(2026, 7));
      expect(july.receivables, 100);
      expect(july.liabilities, 40);
    });

    test('nets debts and payments to the same person before classifying as receivable or liability', () {
      final people = [
        Person(id: 'p1', name: 'أحمد', initials: 'أ', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 100, date: DateTime(2026, 6, 5), direction: DebtDirection.owedToMe),
          DebtTransaction(id: 'd2', note: 'دين لي', amount: 40, date: DateTime(2026, 7, 5), direction: DebtDirection.owedByMe),
        ]),
      ];
      final history = buildNetPositionHistory(finance: const FinanceSnapshot(), people: people, maxMonths: 24);
      final july = history.firstWhere((point) => point.month == DateTime(2026, 7));
      // نفس الشخص: 100 مستحق لي - 40 عليّ = صافي 60 مستحق لي، مش رقمان منفصلان.
      expect(july.receivables, 60);
      expect(july.liabilities, 0);
    });

    test('netPosition combines cash, receivables, and liabilities at each point', () {
      final people = [
        Person(id: 'p1', name: 'أحمد', initials: 'أ', colorValue: 0xFF000000, transactions: [
          DebtTransaction(id: 'd1', note: 'دين', amount: 30, date: DateTime.now(), direction: DebtDirection.owedToMe),
        ]),
      ];
      final finance = FinanceSnapshot(accounts: [
        const Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 50),
      ], transactions: [
        FinanceTransaction(id: 't1', amount: 10, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime.now()),
      ]);
      final history = buildNetPositionHistory(finance: finance, people: people);
      final point = history.last;
      expect(point.netPosition, point.cashBalance + point.receivables - point.liabilities);
      expect(point.netPosition, 70); // 40 cash + 30 receivable
    });

    test('caps the number of months returned at maxMonths, keeping the most recent ones', () {
      final now = DateTime.now();
      final farBack = DateTime(now.year - 2, now.month);
      final finance = FinanceSnapshot(accounts: [
        const Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 0),
      ], transactions: [
        FinanceTransaction(id: 't1', amount: 10, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a1', date: farBack),
      ]);
      final history = buildNetPositionHistory(finance: finance, people: const [], maxMonths: 6);
      expect(history, hasLength(6));
      expect(history.last.month, DateTime(now.year, now.month));
    });
  });
}
