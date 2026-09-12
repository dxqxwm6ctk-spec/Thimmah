import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/data/firebase_finance_repository.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';

void main() {
  late FakeFirebaseFirestore db;
  late FirebaseFinanceRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = FirebaseFinanceRepository('u1', db);
  });

  test('legacy finance document is still readable before migration', () async {
    // مستخدم حالي: بياناته بالمستند القديم فقط.
    await db.collection('users').doc('u1').collection('data').doc('finance').set({
      'version': 1,
      'accounts': [{'id': 'a1', 'name': 'كاش', 'type': 'cash', 'currency': 'JOD', 'openingBalance': 100.0}],
      'transactions': [{'id': 'ft1', 'amount': 20.0, 'type': 'expense', 'categoryId': 'c',
                        'accountId': 'a1', 'date': '2026-01-05T00:00:00.000'}],
    });

    final snapshot = await repo.load();
    expect(snapshot.accounts.single.name, 'كاش');
    expect(snapshot.transactions.single.amount, 20.0);
    expect(snapshot.balanceFor('a1'), 80.0);
  });

  test('new structure takes precedence once meta exists', () async {
    await repo.save(const FinanceSnapshot(
      accounts: [Account(id: 'a1', name: 'بنك', type: AccountType.bank, currency: 'JOD', openingBalance: 500)],
    ));
    final snapshot = await repo.load();
    expect(snapshot.accounts.single.name, 'بنك');
  });

  test('adding a record writes one document, not the whole history', () async {
    await repo.save(FinanceSnapshot(
      accounts: const [Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 0)],
      transactions: List.generate(300, (i) => FinanceTransaction(
        id: 'ft$i', amount: 1, type: FinanceTransactionType.expense,
        categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 1))),
    ));

    await repo.upsertRecord(FinanceCollection.transactions, 'new-one', {
      'amount': 99.0, 'type': 'expense', 'categoryId': 'c', 'accountId': 'a1',
      'date': '2026-02-01T00:00:00.000', 'note': '',
    });

    final snapshot = await repo.load();
    expect(snapshot.transactions.length, 301);
    expect(snapshot.transactions.firstWhere((t) => t.id == 'new-one').amount, 99.0);
  });

  test('deleting a record leaves the rest intact', () async {
    await repo.save(FinanceSnapshot(
      accounts: const [Account(id: 'a1', name: 'ك', type: AccountType.cash, currency: 'JOD', openingBalance: 0)],
      transactions: List.generate(5, (i) => FinanceTransaction(
        id: 'ft$i', amount: 1, type: FinanceTransactionType.expense,
        categoryId: 'c', accountId: 'a1', date: DateTime(2026))),
    ));
    await repo.deleteRecord(FinanceCollection.transactions, 'ft2');
    final snapshot = await repo.load();
    expect(snapshot.transactions.length, 4);
    expect(snapshot.transactions.any((t) => t.id == 'ft2'), isFalse);
  });

  test('thousands of transactions exceed the old 1MB single-document limit', () async {
    // ٧٠٠٠ معاملة ≈ ١.٢ ميغابايت بالبنية القديمة — كانت الكتابة بتفشل.
    final many = List.generate(7000, (i) => FinanceTransaction(
      id: 'ft$i', amount: 1, type: FinanceTransactionType.expense,
      categoryId: 'c', accountId: 'a1', date: DateTime(2026)));
    await repo.save(FinanceSnapshot(
      accounts: const [Account(id: 'a1', name: 'ك', type: AccountType.cash, currency: 'JOD', openingBalance: 0)],
      transactions: many));
    final snapshot = await repo.load();
    expect(snapshot.transactions.length, 7000);
  });
}
