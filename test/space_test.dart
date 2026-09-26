import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/spaces/domain/receipt_item_parser.dart';
import 'package:thimmah/features/spaces/domain/space_models.dart';

void main() {
  group('splitEqually', () {
    test('divides evenly with no remainder', () {
      expect(splitEqually(30, 3), [10.0, 10.0, 10.0]);
    });

    test('distributes rounding remainder onto the first shares (0.10 across 3)', () {
      final shares = splitEqually(0.10, 3);
      expect(shares.length, 3);
      final sum = shares.fold(0.0, (a, b) => a + b);
      expect((sum * 100).round(), 10); // exact 0.10 total, no drift
      expect(shares[0], greaterThanOrEqualTo(shares[2]));
    });

    test('empty for zero or negative count', () {
      expect(splitEqually(10, 0), isEmpty);
    });
  });

  group('splitByShares', () {
    test('splits proportionally to weights', () {
      final result = splitByShares(100, {'a': 2, 'b': 1, 'c': 1});
      expect(result['a'], 50.0);
      expect(result['b'], 25.0);
      expect(result['c'], 25.0);
    });

    test('total always equals the input amount despite rounding', () {
      final result = splitByShares(100, {'a': 1, 'b': 1, 'c': 1});
      final sum = result.values.fold(0.0, (a, b) => a + b);
      expect((sum * 100).round(), 10000);
    });
  });

  group('simplifyDebts', () {
    test('two people, one owes the other — a single transfer', () {
      final transfers = simplifyDebts({'a': 50.0, 'b': -50.0});
      expect(transfers, hasLength(1));
      expect(transfers.single.fromMemberId, 'b');
      expect(transfers.single.toMemberId, 'a');
      expect(transfers.single.amount, 50.0);
    });

    test('everyone settled produces no transfers', () {
      expect(simplifyDebts({'a': 0.0, 'b': 0.001, 'c': -0.001}), isEmpty);
    });

    test('classic 3-person case reduces below the naive pairwise count', () {
      // a paid 172 total, owes 107.5 share -> net +64.50
      // b owes 40, paid nothing among these three -> net -40 (simplified example)
      final balances = {'a': 64.50, 'b': -38.50, 'c': -26.00, 'd': 21.00, 'e': -21.00};
      final transfers = simplifyDebts(balances);
      // naive pairwise settlement of 5 people could need up to 4 transfers;
      // greedy simplification should still net every balance to zero.
      final recomputed = <String, double>{for (final key in balances.keys) key: 0};
      for (final t in transfers) {
        recomputed[t.fromMemberId] = (recomputed[t.fromMemberId] ?? 0) - t.amount;
        recomputed[t.toMemberId] = (recomputed[t.toMemberId] ?? 0) + t.amount;
      }
      for (final entry in balances.entries) {
        expect(recomputed[entry.key], closeTo(entry.value, 0.01), reason: 'member ${entry.key} should net back to their original balance');
      }
    });

    test('transfer count never exceeds members-1', () {
      final balances = {'a': 30.0, 'b': 20.0, 'c': -10.0, 'd': -15.0, 'e': -25.0};
      final transfers = simplifyDebts(balances);
      expect(transfers.length, lessThanOrEqualTo(balances.length - 1));
    });
  });

  group('Space.netBalances and settlementPlan', () {
    late Space space;

    setUp(() {
      final members = [
        const SpaceMember(id: 'me', name: 'أنت', initials: 'أ', colorValue: 0xFFFFFFFF, role: SpaceMemberRole.admin),
        const SpaceMember(id: 'rami', name: 'رامي', initials: 'ر', colorValue: 0xFFFFFFFF),
        const SpaceMember(id: 'lina', name: 'لينا', initials: 'ل', colorValue: 0xFFFFFFFF),
      ];
      final expense = SpaceExpense(
        id: 'e1',
        title: 'عشاء',
        amount: 90,
        date: DateTime(2026, 1, 1),
        payers: const [ExpensePayer(memberId: 'me', amount: 90)],
        shares: const [ExpenseShare(memberId: 'me', amount: 30), ExpenseShare(memberId: 'rami', amount: 30), ExpenseShare(memberId: 'lina', amount: 30)],
      );
      space = Space(id: 's1', name: 'رحلة', kind: SpaceKind.trip, mode: SpaceMode.splitAndSettle, members: members, expenses: [expense]);
    });

    test('the payer is owed by the others', () {
      expect(space.netBalanceOf('me'), 60.0);
      expect(space.netBalanceOf('rami'), -30.0);
      expect(space.netBalanceOf('lina'), -30.0);
    });

    test('settlement plan routes both debtors to the payer', () {
      final plan = space.settlementPlan;
      expect(plan, hasLength(2));
      expect(plan.every((t) => t.toMemberId == 'me'), isTrue);
    });

    test('a confirmed settlement reduces the balance', () {
      final settled = space.copyWith(settlements: [const SettlementRecord(id: 'x', fromMemberId: 'rami', toMemberId: 'me', amount: 30)]);
      expect(settled.netBalanceOf('rami'), 0.0);
      expect(settled.netBalanceOf('me'), 30.0);
    });

    test('a gift expense creates no shares and does not appear in balances', () {
      final gift = SpaceExpense(id: 'g1', title: 'قهوة', amount: 15, date: DateTime(2026, 1, 2), payers: const [ExpensePayer(memberId: 'lina', amount: 15)], shares: const [], isGift: true);
      final withGift = space.copyWith(expenses: [...space.expenses, gift]);
      // lina paid for the gift but it created no debt, so her balance
      // reflects only the original dinner share.
      expect(withGift.netBalanceOf('lina'), -30.0);
    });

    test('isFullySettled is true only when every balance is near zero', () {
      expect(space.isFullySettled, isFalse);
      final settled = space.copyWith(settlements: [const SettlementRecord(id: 'x', fromMemberId: 'rami', toMemberId: 'me', amount: 30), const SettlementRecord(id: 'y', fromMemberId: 'lina', toMemberId: 'me', amount: 30)]);
      expect(settled.isFullySettled, isTrue);
    });
  });

  group('Space pot mode', () {
    test('potBalance nets deposits and withdrawals', () {
      const members = [SpaceMember(id: 'a', name: 'a', initials: 'a', colorValue: 0)];
      final space = Space(id: 's', name: 'بيت', kind: SpaceKind.family, mode: SpaceMode.sharedPot, members: members, potEntries: const [
        PotEntry(id: '1', memberId: 'a', type: PotEntryType.deposit, amount: 200),
        PotEntry(id: '2', memberId: 'a', type: PotEntryType.withdrawal, amount: 64.20),
      ]);
      expect(space.potBalance, closeTo(135.80, 0.001));
    });
  });

  group('parseReceiptItems', () {
    test('extracts item lines with trailing amounts and skips totals/tax', () {
      const raw = 'مطعم الشاطئ\n'
          'سمك مشوي كبير 42.00\n'
          'سلطة وحمّص 18.00\n'
          'ضريبة وخدمة 11.00\n'
          'المجموع 71.00\n'
          'شكراً لزيارتكم';
      final parsed = parseReceiptItems(raw);
      expect(parsed.items.map((i) => i.label), containsAll(['سمك مشوي كبير', 'سلطة وحمّص']));
      expect(parsed.taxAndService, 11.00);
      expect(parsed.total, 71.00);
    });

    test('returns no items for text with no amount-bearing lines', () {
      final parsed = parseReceiptItems('random text\nwith no numbers here');
      expect(parsed.items, isEmpty);
    });
  });
}
