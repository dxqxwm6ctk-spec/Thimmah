import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/recurring_transaction_engine.dart';

RecurringTransaction _rule({
  String id = 'r1',
  double amount = 10,
  FinanceTransactionType type = FinanceTransactionType.expense,
  Recurrence recurrence = Recurrence.monthly,
  required DateTime startDate,
  DateTime? endDate,
  bool active = true,
}) => RecurringTransaction(id: id, name: 'قاعدة', amount: amount, type: type, categoryId: 'c', accountId: 'a', recurrence: recurrence, startDate: startDate, endDate: endDate, active: active);

void main() {
  group('occurrenceId', () {
    test('is deterministic — same rule and date always produce the same id', () {
      final date = DateTime(2026, 3, 15);
      expect(occurrenceId('r1', date), occurrenceId('r1', date));
    });

    test('differs across different dates for the same rule', () {
      expect(occurrenceId('r1', DateTime(2026, 3, 15)), isNot(occurrenceId('r1', DateTime(2026, 3, 16))));
    });

    test('differs across different rules for the same date', () {
      final date = DateTime(2026, 3, 15);
      expect(occurrenceId('r1', date), isNot(occurrenceId('r2', date)));
    });

    test('ignores time-of-day — only the calendar date matters', () {
      expect(occurrenceId('r1', DateTime(2026, 3, 15, 9, 0)), occurrenceId('r1', DateTime(2026, 3, 15, 23, 59)));
    });

    test('produces a well-formed UUID string', () {
      final id = occurrenceId('r1', DateTime(2026, 3, 15));
      expect(id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')));
    });
  });

  group('dueOccurrences', () {
    test('an inactive rule produces no occurrences', () {
      final rule = _rule(startDate: DateTime(2026, 1, 1), active: false);
      expect(dueOccurrences(rule, until: DateTime(2026, 12, 31)), isEmpty);
    });

    test('a rule starting after the cutoff produces no occurrences', () {
      final rule = _rule(startDate: DateTime(2027, 1, 1));
      expect(dueOccurrences(rule, until: DateTime(2026, 12, 31)), isEmpty);
    });

    test('daily recurrence produces one occurrence per day, inclusive of both ends', () {
      final rule = _rule(recurrence: Recurrence.daily, startDate: DateTime(2026, 1, 1));
      final occurrences = dueOccurrences(rule, until: DateTime(2026, 1, 5));
      expect(occurrences, [DateTime(2026, 1, 1), DateTime(2026, 1, 2), DateTime(2026, 1, 3), DateTime(2026, 1, 4), DateTime(2026, 1, 5)]);
    });

    test('weekly recurrence steps by exactly 7 days', () {
      final rule = _rule(recurrence: Recurrence.weekly, startDate: DateTime(2026, 1, 1));
      final occurrences = dueOccurrences(rule, until: DateTime(2026, 1, 22));
      expect(occurrences, [DateTime(2026, 1, 1), DateTime(2026, 1, 8), DateTime(2026, 1, 15), DateTime(2026, 1, 22)]);
    });

    test('monthly recurrence keeps the same day of month', () {
      final rule = _rule(recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 15));
      final occurrences = dueOccurrences(rule, until: DateTime(2026, 4, 15));
      expect(occurrences, [DateTime(2026, 1, 15), DateTime(2026, 2, 15), DateTime(2026, 3, 15), DateTime(2026, 4, 15)]);
    });

    test('monthly recurrence from the 31st clamps to the last day of shorter months without drifting', () {
      // هذا الاختبار الحرج: 31 يناير + شهري لازم يعطي 28/29 فبراير، مش
      // "يقفز" لمارس، ولازم يرجع لـ31 بالشهر اللي فيه 31 يوم.
      final rule = _rule(recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 31));
      final occurrences = dueOccurrences(rule, until: DateTime(2026, 5, 31));
      expect(occurrences, [
        DateTime(2026, 1, 31),
        DateTime(2026, 2, 28), // 2026 مش كبيسة
        DateTime(2026, 3, 31), // يرجع لـ31، ما ضل عالق عند 28
        DateTime(2026, 4, 30),
        DateTime(2026, 5, 31),
      ]);
    });

    test('monthly recurrence handles a leap-year February correctly', () {
      final rule = _rule(recurrence: Recurrence.monthly, startDate: DateTime(2028, 1, 31));
      final occurrences = dueOccurrences(rule, until: DateTime(2028, 2, 29));
      expect(occurrences.last, DateTime(2028, 2, 29));
    });

    test('yearly recurrence keeps the same month and day', () {
      final rule = _rule(recurrence: Recurrence.yearly, startDate: DateTime(2024, 6, 10));
      final occurrences = dueOccurrences(rule, until: DateTime(2027, 6, 10));
      expect(occurrences, [DateTime(2024, 6, 10), DateTime(2025, 6, 10), DateTime(2026, 6, 10), DateTime(2027, 6, 10)]);
    });

    test('yearly recurrence anchored on Feb 29 falls back to Feb 28 on non-leap years', () {
      final rule = _rule(recurrence: Recurrence.yearly, startDate: DateTime(2024, 2, 29));
      final occurrences = dueOccurrences(rule, until: DateTime(2026, 3, 1));
      expect(occurrences, [DateTime(2024, 2, 29), DateTime(2025, 2, 28), DateTime(2026, 2, 28)]);
    });

    test('respects endDate even when it is before the requested cutoff', () {
      final rule = _rule(recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1), endDate: DateTime(2026, 3, 1));
      final occurrences = dueOccurrences(rule, until: DateTime(2026, 12, 31));
      expect(occurrences, [DateTime(2026, 1, 1), DateTime(2026, 2, 1), DateTime(2026, 3, 1)]);
    });

    test('endDate after the cutoff does not extend beyond the cutoff', () {
      final rule = _rule(recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1), endDate: DateTime(2027, 1, 1));
      final occurrences = dueOccurrences(rule, until: DateTime(2026, 2, 1));
      expect(occurrences, [DateTime(2026, 1, 1), DateTime(2026, 2, 1)]);
    });

    group('the from parameter (fast-forward)', () {
      test('produces the same result as filtering the full unrestricted list', () {
        final rule = _rule(recurrence: Recurrence.daily, startDate: DateTime(2020, 1, 1));
        final until = DateTime(2026, 3, 20);
        final from = DateTime(2026, 3, 1);
        final full = dueOccurrences(rule, until: until).where((d) => !d.isBefore(from)).toList();
        final fast = dueOccurrences(rule, until: until, from: from);
        expect(fast, full);
      });

      test('matches the unrestricted result for weekly recurrence across a long span', () {
        final rule = _rule(recurrence: Recurrence.weekly, startDate: DateTime(2018, 5, 3));
        final until = DateTime(2026, 6, 1);
        final from = DateTime(2026, 1, 1);
        final full = dueOccurrences(rule, until: until).where((d) => !d.isBefore(from)).toList();
        final fast = dueOccurrences(rule, until: until, from: from);
        expect(fast, full);
      });

      test('matches the unrestricted result for monthly recurrence anchored on the 31st', () {
        final rule = _rule(recurrence: Recurrence.monthly, startDate: DateTime(2019, 1, 31));
        final until = DateTime(2026, 12, 31);
        final from = DateTime(2026, 1, 1);
        final full = dueOccurrences(rule, until: until).where((d) => !d.isBefore(from)).toList();
        final fast = dueOccurrences(rule, until: until, from: from);
        expect(fast, full);
      });

      test('matches the unrestricted result for yearly recurrence', () {
        final rule = _rule(recurrence: Recurrence.yearly, startDate: DateTime(2000, 6, 10));
        final until = DateTime(2026, 12, 31);
        final from = DateTime(2020, 1, 1);
        final full = dueOccurrences(rule, until: until).where((d) => !d.isBefore(from)).toList();
        final fast = dueOccurrences(rule, until: until, from: from);
        expect(fast, full);
      });

      test('from before startDate has no effect (still starts at startDate)', () {
        final rule = _rule(recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1));
        final withoutFrom = dueOccurrences(rule, until: DateTime(2026, 4, 1));
        final withEarlyFrom = dueOccurrences(rule, until: DateTime(2026, 4, 1), from: DateTime(2020, 1, 1));
        expect(withEarlyFrom, withoutFrom);
      });

      test('from exactly on an occurrence date includes that date', () {
        final rule = _rule(recurrence: Recurrence.daily, startDate: DateTime(2026, 1, 1));
        final occurrences = dueOccurrences(rule, until: DateTime(2026, 1, 10), from: DateTime(2026, 1, 5));
        expect(occurrences.first, DateTime(2026, 1, 5));
      });
    });
  });

  group('materializeDueTransactions', () {
    test('generates a transaction for each due occurrence not already present', () {
      final rule = _rule(recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1));
      final generated = materializeDueTransactions(rules: [rule], existingIds: {}, asOf: DateTime(2026, 3, 1));
      expect(generated, hasLength(3));
      expect(generated.map((t) => t.date), [DateTime(2026, 1, 1), DateTime(2026, 2, 1), DateTime(2026, 3, 1)]);
    });

    test('is a no-op for occurrences whose id already exists — the core duplicate-safety guarantee', () {
      final rule = _rule(recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1));
      final firstRun = materializeDueTransactions(rules: [rule], existingIds: {}, asOf: DateTime(2026, 3, 1));
      final existingIds = firstRun.map((t) => t.id).toSet();

      final secondRun = materializeDueTransactions(rules: [rule], existingIds: existingIds, asOf: DateTime(2026, 3, 1));
      expect(secondRun, isEmpty, reason: 'running materialization again for the same window must not duplicate anything');
    });

    test('running materialization repeatedly (simulating many app opens) never produces duplicates', () {
      final rule = _rule(recurrence: Recurrence.daily, startDate: DateTime(2026, 1, 1));
      final existingIds = <String>{};
      final allGenerated = <String>[];
      for (var day = 1; day <= 10; day++) {
        final generated = materializeDueTransactions(rules: [rule], existingIds: existingIds, asOf: DateTime(2026, 1, day));
        for (final t in generated) {
          existingIds.add(t.id);
          allGenerated.add(t.id);
        }
      }
      expect(allGenerated.toSet(), hasLength(allGenerated.length), reason: 'no id should ever repeat across repeated materialization runs');
      expect(allGenerated, hasLength(10));
    });

    test('only generates occurrences up to asOf, never into the future', () {
      final rule = _rule(recurrence: Recurrence.daily, startDate: DateTime(2026, 1, 1));
      final generated = materializeDueTransactions(rules: [rule], existingIds: {}, asOf: DateTime(2026, 1, 5));
      expect(generated.map((t) => t.date).every((d) => !d.isAfter(DateTime(2026, 1, 5))), isTrue);
      expect(generated, hasLength(5));
    });

    test('an inactive rule generates nothing even if occurrences are due', () {
      final rule = _rule(recurrence: Recurrence.daily, startDate: DateTime(2026, 1, 1), active: false);
      final generated = materializeDueTransactions(rules: [rule], existingIds: {}, asOf: DateTime(2026, 1, 10));
      expect(generated, isEmpty);
    });

    test('generated transactions carry the rule\'s amount, type, category, and account', () {
      final rule = _rule(recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1), amount: 250, type: FinanceTransactionType.income);
      final generated = materializeDueTransactions(rules: [rule], existingIds: {}, asOf: DateTime(2026, 1, 1));
      final transaction = generated.single;
      expect(transaction.amount, 250);
      expect(transaction.type, FinanceTransactionType.income);
      expect(transaction.categoryId, 'c');
      expect(transaction.accountId, 'a');
    });

    test('multiple independent rules materialize independently without interference', () {
      final rule1 = _rule(id: 'r1', recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1));
      final rule2 = _rule(id: 'r2', recurrence: Recurrence.weekly, startDate: DateTime(2026, 1, 1));
      final generated = materializeDueTransactions(rules: [rule1, rule2], existingIds: {}, asOf: DateTime(2026, 1, 15));
      expect(generated.map((t) => t.id).toSet(), hasLength(generated.length));
    });
  });
}
