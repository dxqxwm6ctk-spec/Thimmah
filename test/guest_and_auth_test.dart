import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('guest user: people CRUD works fully on local storage', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = LocalPeopleRepository(prefs);

    final person = Person(id: 'p1', name: 'سالم', initials: 'س', colorValue: 1,
        transactions: [], updatedAt: DateTime(2026));
    await repo.upsertPerson(person);
    expect((await repo.loadPeople()).where((p) => p.id == 'p1').length, 1);

    await repo.upsertTransaction('p1', DebtTransaction(id: 't1', note: 'د',
        amount: 100, date: DateTime(2026), direction: DebtDirection.owedToMe));
    final loaded = (await repo.loadPeople()).firstWhere((p) => p.id == 'p1');
    expect(loaded.balance, 100);

    await repo.deleteTransaction('p1', 't1');
    expect((await repo.loadPeople()).firstWhere((p) => p.id == 'p1').transactions, isEmpty);

    await repo.deletePerson('p1');
    expect((await repo.loadPeople()).any((p) => p.id == 'p1'), isFalse);
  });

  test('guest user: finance CRUD works fully on local storage', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = LocalFinanceRepository(prefs);

    await repo.saveMeta(const FinanceSnapshot(accounts: [
      Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 50),
    ]));
    expect((await repo.load()).accounts.single.name, 'كاش');

    await repo.upsertRecord(FinanceCollection.transactions, 'ft1', {
      'id': 'ft1', 'amount': 20.0, 'type': 'expense', 'categoryId': 'c',
      'accountId': 'a1', 'date': '2026-01-01T00:00:00.000', 'note': '',
    });
    expect((await repo.load()).transactions.single.amount, 20.0);
    expect((await repo.load()).balanceFor('a1'), 30.0);

    await repo.deleteRecord(FinanceCollection.transactions, 'ft1');
    expect((await repo.load()).transactions, isEmpty);
  });

  test('guest data survives without any authentication', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = LocalPeopleRepository(prefs);
    await repo.upsertPerson(Person(id: 'x', name: 'ضيف', initials: 'ض',
        colorValue: 1, transactions: []));
    // مستودع جديد على نفس التخزين = محاكاة إعادة فتح التطبيق
    final reopened = LocalPeopleRepository(prefs);
    expect((await reopened.loadPeople()).any((p) => p.id == 'x'), isTrue);
  });
}
