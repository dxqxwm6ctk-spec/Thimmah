import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/features/people/domain/person.dart';

void main() {
  test('calculates debt, payment, and settlement balances', () {
    final person = Person(id: '1', name: 'أحمد', initials: 'أ', colorValue: 0xFFE3ECFF, transactions: [
      DebtTransaction(id: 'd1', note: 'دين', amount: 150, date: DateTime(2026, 9, 1), direction: DebtDirection.owedToMe),
      DebtTransaction(id: 'p1', note: 'دفعة', amount: 50, date: DateTime(2026, 9, 2), direction: DebtDirection.owedToMe, kind: TransactionKind.payment),
    ]);

    expect(person.totalDebt, 150);
    expect(person.totalPaid, 50);
    expect(person.balance, 100);
    expect(person.remainingBalance, 100);
    expect(person.isSettled, isFalse);
  });

  test('payment from a person who owes me settles the balance', () {
    final person = Person(id: '1', name: 'أحمد', initials: 'أ', colorValue: 0xFFE3ECFF, transactions: [
      DebtTransaction(id: 'd1', note: 'دين', amount: 100, date: DateTime(2026, 9, 1), direction: DebtDirection.owedToMe),
      DebtTransaction(id: 'p1', note: 'دفعة', amount: 100, date: DateTime(2026, 9, 2), direction: DebtDirection.owedToMe, kind: TransactionKind.payment),
    ]);

    expect(person.balance, 0);
    expect(person.isSettled, isTrue);
  });

  test('summary exposes real statistics', () {
    final people = [
      Person(id: '1', name: 'أحمد', initials: 'أ', colorValue: 0xFFE3ECFF, transactions: [
        DebtTransaction(id: 'd1', note: 'دين', amount: 100, date: DateTime(2026, 9, 1), direction: DebtDirection.owedToMe),
        DebtTransaction(id: 'p1', note: 'دفعة', amount: 25, date: DateTime(2026, 9, 2), direction: DebtDirection.owedToMe, kind: TransactionKind.payment),
      ]),
    ];
    final summary = DebtSummary(people: people);
    expect(summary.totalDebt, 100);
    expect(summary.totalPaid, 25);
    expect(summary.owedToMe, 75);
    expect(summary.netBalance, 75);
    expect(summary.people.length, 1);
  });
}