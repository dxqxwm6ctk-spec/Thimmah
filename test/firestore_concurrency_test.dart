import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/people/data/firebase_people_repository.dart';
import 'package:thimmah/features/people/domain/people_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';

Person _p(String id, String name, {List<DebtTransaction> tx = const []}) =>
    Person(id: id, name: name, initials: name.substring(0, 1), colorValue: 1,
        transactions: [...tx], updatedAt: DateTime(2026, 1, 1));

DebtTransaction _tx(String id, double amount, {DateTime? updatedAt}) =>
    DebtTransaction(id: id, note: 'دين', amount: amount, date: DateTime(2026, 1, 1),
        direction: DebtDirection.owedToMe, updatedAt: updatedAt);

/// يتأكد إن العملية غير المتزامنة بترمي [ConcurrentModificationConflict].
///
/// مكتوب يدوياً بدل `expectLater(..., throwsA(...))` لأن تمرير Future
/// جاهز للمُطابِق غير موثوق: العملية بتبلش قبل ما يلتقط المطابِق الخطأ.
Future<void> expectConflict(Future<void> Function() operation) async {
  try {
    await operation();
    fail('كان المفروض ترمي ConcurrentModificationConflict');
  } on ConcurrentModificationConflict {
    // المتوقّع.
  }
}

void main() {
  late FakeFirebaseFirestore db;
  // جهازان يشتغلان على **نفس** قاعدة البيانات — هيك بالضبط الواقع.
  late FirebasePeopleRepository deviceA;
  late FirebasePeopleRepository deviceB;

  setUp(() {
    db = FakeFirebaseFirestore();
    deviceA = FirebasePeopleRepository('u1', db);
    deviceB = FirebasePeopleRepository('u1', db);
  });

  test('THE CORE TEST: A edits Person A while B edits Person B — both survive', () async {
    await deviceA.savePeople([_p('1', 'سالم'), _p('2', 'ليلى')]);

    // الجهازان قرآ نفس اللقطة، ثم عدّل كل واحد شخصاً مختلفاً.
    await deviceA.upsertPerson(_p('1', 'سالم محمد'));
    await deviceB.upsertPerson(_p('2', 'ليلى أحمد'));

    final result = await deviceA.loadPeople();
    expect(result.firstWhere((p) => p.id == '1').name, 'سالم محمد',
        reason: 'تعديل الجهاز A ضاع — هذا هو العطل الأصلي');
    expect(result.firstWhere((p) => p.id == '2').name, 'ليلى أحمد');
  });

  test('concurrent transaction adds on the same person both survive', () async {
    await deviceA.savePeople([_p('1', 'سالم')]);
    await deviceA.upsertTransaction('1', _tx('txA', 100));
    await deviceB.upsertTransaction('1', _tx('txB', 200));

    final person = (await deviceA.loadPeople()).single;
    expect(person.transactions.map((t) => t.id).toSet(), {'txA', 'txB'});
    expect(person.balance, 300, reason: 'ولا دَين ضاع');
  });

  test('editing one transaction leaves siblings untouched', () async {
    await deviceA.savePeople([
      _p('1', 'سالم', tx: [_tx('t1', 10), _tx('t2', 20), _tx('t3', 30)])
    ]);
    await deviceA.upsertTransaction('1', _tx('t2', 25));

    final person = (await deviceA.loadPeople()).single;
    expect(person.transactions.length, 3);
    expect(person.transactions.firstWhere((t) => t.id == 't2').amount, 25);
    expect(person.transactions.firstWhere((t) => t.id == 't1').amount, 10);
    expect(person.transactions.firstWhere((t) => t.id == 't3').amount, 30);
  });

  test('duplicate requests are idempotent — no duplicate records', () async {
    await deviceA.savePeople([_p('1', 'سالم')]);
    final tx = _tx('same-id', 50);
    await deviceA.upsertTransaction('1', tx);
    await deviceA.upsertTransaction('1', tx); // إعادة إرسال
    await deviceA.upsertTransaction('1', tx); // وثالثة

    final person = (await deviceA.loadPeople()).single;
    expect(person.transactions.length, 1, reason: 'المعرّف الثابت يمنع التكرار');
    expect(person.balance, 50);
  });

  test('deleting a person removes its transactions too', () async {
    await deviceA.savePeople([
      _p('1', 'سالم', tx: [_tx('t1', 10), _tx('t2', 20)]),
      _p('2', 'ليلى', tx: [_tx('t3', 30)]),
    ]);
    await deviceA.deletePerson('1');

    final people = await deviceA.loadPeople();
    expect(people.length, 1);
    expect(people.single.id, '2');
    final orphans = await db.collection('users').doc('u1')
        .collection('people').doc('1').collection('transactions').get();
    expect(orphans.docs, isEmpty, reason: 'ما في معاملات يتيمة');
  });

  test('savePeople only deletes records that were actually removed', () async {
    await deviceA.savePeople([_p('1', 'سالم'), _p('2', 'ليلى'), _p('3', 'خالد')]);
    await deviceA.savePeople([_p('1', 'سالم'), _p('3', 'خالد')]);
    final people = await deviceA.loadPeople();
    expect(people.map((p) => p.id).toSet(), {'1', '3'});
  });

  test('optimistic concurrency: stale edit is rejected, not silently applied', () async {
    await deviceA.savePeople([_p('1', 'سالم', tx: [_tx('t1', 100)])]);

    // الجهازان قرآ نفس النسخة.
    final asRead = (await deviceA.loadPeople()).single.transactions.single;
    final staleStamp = asRead.updatedAt;

    // الجهاز B عدّل أولاً ونجح.
    await deviceB.upsertTransaction('1', _tx('t1', 200), expectedUpdatedAt: staleStamp);

    // الجهاز A يحاول بنفس الطابع القديم → لازم يُرفض بوضوح.
    await expectConflict(() => deviceA.upsertTransaction('1', _tx('t1', 999), expectedUpdatedAt: staleStamp));

    // وتعديل B محفوظ، وتعديل A ما انكتب.
    final amount = (await deviceA.loadPeople()).single.transactions.single.amount;
    expect(amount, 200, reason: 'ما انكتب فوق تعديل الجهاز الآخر');
  });

  test('update after delete fails loudly instead of resurrecting the record', () async {
    await deviceA.savePeople([_p('1', 'سالم', tx: [_tx('t1', 100)])]);
    final asRead = (await deviceA.loadPeople()).single.transactions.single;

    await deviceB.deleteTransaction('1', 't1');

    await expectConflict(() => deviceA.upsertTransaction('1', _tx('t1', 500), expectedUpdatedAt: asRead.updatedAt));
    expect((await deviceA.loadPeople()).single.transactions, isEmpty);
  });

  test('retry after a conflict succeeds once the fresh value is re-read', () async {
    await deviceA.savePeople([_p('1', 'سالم', tx: [_tx('t1', 100)])]);
    final stale = (await deviceA.loadPeople()).single.transactions.single.updatedAt;
    await deviceB.upsertTransaction('1', _tx('t1', 200), expectedUpdatedAt: stale);

    // المحاولة بالطابع القديم بتفشل...
    await expectConflict(() => deviceA.upsertTransaction('1', _tx('t1', 300), expectedUpdatedAt: stale));
    // ...وبعد إعادة القراءة بتنجح. هذا هو مسار الاسترداد الصحيح.
    final fresh = (await deviceA.loadPeople()).single.transactions.single.updatedAt;
    await deviceA.upsertTransaction('1', _tx('t1', 300), expectedUpdatedAt: fresh);
    expect((await deviceA.loadPeople()).single.transactions.single.amount, 300);
  });

  test('large dataset round-trips without hitting batch limits', () async {
    // ١٢٠٠ معاملة: فوق سقف الدفعة (٥٠٠) بكتير. الكود القديم كان يفشل هون.
    final many = List.generate(1200, (i) => _tx('t$i', 1));
    await deviceA.savePeople([_p('1', 'سالم', tx: many)]);
    final person = (await deviceA.loadPeople()).single;
    expect(person.transactions.length, 1200);
    expect(person.balance, 1200);
  });
}
