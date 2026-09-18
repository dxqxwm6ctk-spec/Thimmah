import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/smart_categorization.dart';

FinanceTransaction _tx(String id, String note, String categoryId, {FinanceTransactionType type = FinanceTransactionType.expense}) =>
    FinanceTransaction(id: id, amount: 10, type: type, categoryId: categoryId, accountId: 'a1', date: DateTime(2026, 1), note: note);

void main() {
  group('suggestCategoryFor', () {
    test('returns null for an empty or blank note', () {
      expect(suggestCategoryFor(note: '', type: FinanceTransactionType.expense, history: const []), isNull);
      expect(suggestCategoryFor(note: '   ', type: FinanceTransactionType.expense, history: const []), isNull);
    });

    test('returns null when there is no matching history at all', () {
      final history = [_tx('t1', 'قهوة', 'food')];
      expect(suggestCategoryFor(note: 'غداء', type: FinanceTransactionType.expense, history: history), isNull);
    });

    test('does not suggest below the minimum occurrence threshold', () {
      final history = [_tx('t1', 'قهوة', 'food')];
      expect(suggestCategoryFor(note: 'قهوة', type: FinanceTransactionType.expense, history: history), isNull);
    });

    test('suggests the category once the same note has occurred enough times', () {
      final history = [_tx('t1', 'قهوة', 'food'), _tx('t2', 'قهوة', 'food')];
      expect(suggestCategoryFor(note: 'قهوة', type: FinanceTransactionType.expense, history: history), 'food');
    });

    test('matching is case-insensitive and trims surrounding whitespace', () {
      final history = [_tx('t1', 'Coffee', 'food'), _tx('t2', 'coffee', 'food')];
      expect(suggestCategoryFor(note: '  COFFEE  ', type: FinanceTransactionType.expense, history: history), 'food');
    });

    test('only matches transactions of the same type', () {
      final history = [
        _tx('t1', 'قهوة', 'food', type: FinanceTransactionType.expense),
        _tx('t2', 'قهوة', 'gift-income', type: FinanceTransactionType.income),
      ];
      expect(suggestCategoryFor(note: 'قهوة', type: FinanceTransactionType.expense, history: history), isNull);
    });

    test('picks the most frequent category when a note maps to more than one', () {
      final history = [
        _tx('t1', 'تسوق', 'groceries'),
        _tx('t2', 'تسوق', 'groceries'),
        _tx('t3', 'تسوق', 'shopping'),
      ];
      expect(suggestCategoryFor(note: 'تسوق', type: FinanceTransactionType.expense, history: history), 'groceries');
    });

    test('respects a custom minOccurrences threshold', () {
      final history = [_tx('t1', 'قهوة', 'food'), _tx('t2', 'قهوة', 'food'), _tx('t3', 'قهوة', 'food')];
      expect(suggestCategoryFor(note: 'قهوة', type: FinanceTransactionType.expense, history: history, minOccurrences: 3), 'food');
      expect(suggestCategoryFor(note: 'قهوة', type: FinanceTransactionType.expense, history: history, minOccurrences: 4), isNull);
    });

    test('a different note text never matches, even if similar', () {
      final history = [_tx('t1', 'قهوة الصباح', 'food'), _tx('t2', 'قهوة الصباح', 'food')];
      expect(suggestCategoryFor(note: 'قهوة', type: FinanceTransactionType.expense, history: history), isNull);
    });
  });
}
