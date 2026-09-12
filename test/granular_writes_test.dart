import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/people/domain/people_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';

/// مستودع يسجّل **كل** عملية ليثبت إن التعديل الواحد بيلمس سجلاً واحداً.
class RecordingRepository implements PeopleRepository {
  RecordingRepository(this.people);
  List<Person> people;
  final List<String> ops = [];

  @override
  Future<List<Person>> loadPeople() async => people;
  @override
  Future<void> savePeople(List<Person> p) async { ops.add('savePeople(${p.length})'); people = p; }
  @override
  Future<void> upsertPerson(Person person) async {
    ops.add('upsertPerson(${person.id})');
    final i = people.indexWhere((x) => x.id == person.id);
    if (i < 0) { people = [...people, person]; } else { people[i].name = person.name; }
  }
  @override
  Future<void> deletePerson(String id) async { ops.add('deletePerson($id)'); people = people.where((x) => x.id != id).toList(); }
  @override
  Future<void> upsertTransaction(String pid, DebtTransaction t, {DateTime? expectedUpdatedAt}) async {
    ops.add('upsertTransaction($pid/${t.id})');
    final person = people.firstWhere((x) => x.id == pid);
    final i = person.transactions.indexWhere((x) => x.id == t.id);
    if (i < 0) { person.transactions.insert(0, t); } else { person.transactions[i] = t; }
  }
  @override
  Future<void> deleteTransaction(String pid, String tid) async {
    ops.add('deleteTransaction($pid/$tid)');
    people.firstWhere((x) => x.id == pid).transactions.removeWhere((x) => x.id == tid);
  }
}

Person _p(String id, String name, int txCount) => Person(
  id: id, name: name, initials: name.substring(0, 1), colorValue: 1,
  transactions: List.generate(txCount, (i) => DebtTransaction(
    id: '$id-tx$i', note: 'د', amount: 10, date: DateTime(2026, 1, 1),
    direction: DebtDirection.owedToMe)),
);

void main() {
  late RecordingRepository repo;
  late PeopleController controller;

  Future<void> setUpWith(List<Person> people) async {
    repo = RecordingRepository(people);
    controller = PeopleController(repo);
    await controller.load();
    repo.ops.clear();
  }

  test('adding a person writes exactly one person document', () async {
    await setUpWith([_p('1', 'سالم', 50), _p('2', 'ليلى', 50)]);
    await controller.addPerson('خالد');
    expect(repo.ops.length, 1);
    expect(repo.ops.single, startsWith('upsertPerson('));
    expect(repo.ops.any((o) => o.startsWith('savePeople')), isFalse,
        reason: 'ممنوع إعادة كتابة الشجرة');
  });

  test('renaming a person does not touch other people or transactions', () async {
    await setUpWith([_p('1', 'سالم', 100), _p('2', 'ليلى', 100)]);
    await controller.updatePerson('1', 'سالم محمد');
    expect(repo.ops, ['upsertPerson(1)']);
    // ليلى ومعاملاتها ما انلمسوا إطلاقاً
    expect(repo.people.firstWhere((p) => p.id == '2').transactions.length, 100);
  });

  test('adding a debt writes one transaction, not the whole history', () async {
    await setUpWith([_p('1', 'سالم', 1000)]);
    await controller.addDebt(personId: '1', amount: 25, direction: DebtDirection.owedToMe);
    expect(repo.ops.length, 1);
    expect(repo.ops.single, startsWith('upsertTransaction(1/'));
  });

  test('editing a transaction schedule writes only that transaction', () async {
    await setUpWith([_p('1', 'سالم', 500)]);
    await controller.updateTransactionSchedule(
      personId: '1', transactionId: '1-tx7', dueDate: DateTime(2026, 12, 1));
    expect(repo.ops, ['upsertTransaction(1/1-tx7)']);
  });

  test('deleting a person issues a single delete', () async {
    await setUpWith([_p('1', 'سالم', 200), _p('2', 'ليلى', 200)]);
    await controller.deletePerson('1');
    expect(repo.ops, ['deletePerson(1)']);
    expect(repo.people.length, 1);
  });

  test('large dataset: one edit stays O(1) in writes', () async {
    await setUpWith(List.generate(50, (i) => _p('p$i', 'شخص$i', 100)));
    await controller.addDebt(personId: 'p25', amount: 5, direction: DebtDirection.owedByMe);
    // قبل الإصلاح: 51 قراءة + 1050 حذف + 1050 كتابة. هلق: كتابة وحدة.
    expect(repo.ops.length, 1);
  });

  test('generated ids are unique across a bulk import loop', () async {
    await setUpWith([]);
    for (var i = 0; i < 300; i++) {
      await controller.addPerson('شخص رقم $i');
    }
    final ids = repo.people.map((p) => p.id).toSet();
    expect(ids.length, 300, reason: 'ما في معرّفات مكرّرة');
  });
}
