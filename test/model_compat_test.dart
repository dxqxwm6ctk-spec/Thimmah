import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/people/domain/person.dart';

void main() {
  test('legacy records without updatedAt still load', () {
    // هيك بالضبط شكل السجلات المخزّنة عند المستخدمين الحاليين.
    final legacy = {
      'id': '1757612345678901',
      'name': 'سالم',
      'initials': 'س',
      'colorValue': 0xFFE3ECFF,
      'transactions': [
        {'id': '1757612345678902', 'note': 'دين', 'amount': 100.0,
         'date': '2026-09-01T10:00:00.000', 'direction': 'owedToMe', 'kind': 'debt'},
      ],
    };
    final person = Person.fromJson(Map<String, dynamic>.from(legacy));
    expect(person.name, 'سالم');
    expect(person.updatedAt, isNull);
    expect(person.transactions.single.updatedAt, isNull);
    expect(person.balance, 100.0);
  });

  test('round-trip preserves updatedAt', () {
    final at = DateTime(2026, 9, 12, 10, 30);
    final person = Person(id: 'p1', name: 'ليلى', initials: 'ل', colorValue: 1,
        updatedAt: at, transactions: [
          DebtTransaction(id: 't1', note: 'د', amount: 5, date: at,
              direction: DebtDirection.owedByMe, updatedAt: at),
        ]);
    final back = Person.fromJson(person.toJson());
    expect(back.updatedAt, at);
    expect(back.transactions.single.updatedAt, at);
  });

  test('copyWith preserves untouched fields and updates amount/note', () {
    final tx = DebtTransaction(id: 't1', note: 'أصلي', amount: 10,
        date: DateTime(2026), direction: DebtDirection.owedToMe);
    final edited = tx.copyWith(note: 'معدّل', amount: 20, updatedAt: DateTime(2026, 2));
    expect(edited.id, 't1');
    expect(edited.note, 'معدّل');
    expect(edited.amount, 20);
    expect(edited.direction, DebtDirection.owedToMe);
    expect(edited.updatedAt, DateTime(2026, 2));
  });
}
