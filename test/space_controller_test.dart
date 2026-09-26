import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/spaces/domain/space_models.dart';
import 'package:thimmah/features/spaces/presentation/space_controller.dart';

class _MemoryFinanceRepository implements FinanceRepository {
  FinanceSnapshot snapshot = const FinanceSnapshot();
  @override
  Future<FinanceSnapshot> load() async => snapshot;
  @override
  Future<void> save(FinanceSnapshot s) async => snapshot = s;
  @override
  Future<void> saveMeta(FinanceSnapshot s) async => snapshot = s;
  @override
  Future<void> upsertRecord(FinanceCollection c, String id, Map<String, dynamic> d, {DateTime? expectedUpdatedAt}) async {}
  @override
  Future<void> deleteRecord(FinanceCollection c, String id) async {}
}

void main() {
  group('SpaceController', () {
    late ProviderContainer container;
    late _MemoryFinanceRepository finance;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      finance = _MemoryFinanceRepository();
      container = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        financeRepositoryProvider.overrideWithValue(finance),
      ]);
      container.read(financeControllerProvider);
      await container.read(financeControllerProvider.notifier).load();
      await container.read(financeControllerProvider.notifier).addAccount(name: 'البنك', type: AccountType.bank);
      await container.read(spaceControllerProvider.notifier).load();
    });

    tearDown(() => container.dispose());

    Future<Space> create({List<String> members = const ['رامي', 'لينا'], List<String> guests = const [], SpaceMode mode = SpaceMode.splitAndSettle, SpaceKind kind = SpaceKind.trip}) => container.read(spaceControllerProvider.notifier).createSpace(name: 'رحلة العقبة', kind: kind, mode: mode, meName: 'أنت', memberNames: members, guestNames: guests);

    test('creating a space always puts the creator first as admin', () async {
      final space = await create();
      expect(space.members.first.name, 'أنت');
      expect(space.members.first.isAdmin, isTrue);
      expect(space.members, hasLength(3));
    });

    test('guests are marked isGuest and counted as active members', () async {
      final space = await create(guests: ['دانة']);
      final guest = space.members.firstWhere((m) => m.name == 'دانة');
      expect(guest.isGuest, isTrue);
      expect(space.activeMembers, contains(guest));
    });

    test('an expense paid by the current user records a real transaction', () async {
      final space = await create();
      final me = space.members.first;
      final rami = space.members[1];
      final controller = container.read(spaceControllerProvider.notifier);
      await controller.addExpense(
        spaceId: space.id,
        title: 'عشاء',
        amount: 90,
        payers: [ExpensePayer(memberId: me.id, amount: 90)],
        shares: SpaceController.equalShares(90, [me.id, rami.id, space.members[2].id]),
      );
      final snapshot = container.read(financeControllerProvider).value!;
      expect(snapshot.transactions, hasLength(1));
      expect(snapshot.transactions.single.type, FinanceTransactionType.expense);
      expect(snapshot.transactions.single.amount, 90);
    });

    test('an expense paid entirely by someone else records no local transaction', () async {
      final space = await create();
      final rami = space.members[1];
      final controller = container.read(spaceControllerProvider.notifier);
      await controller.addExpense(spaceId: space.id, title: 'تذاكر', amount: 60, payers: [ExpensePayer(memberId: rami.id, amount: 60)], shares: SpaceController.equalShares(60, [space.members[0].id, rami.id]));
      expect(container.read(financeControllerProvider).value!.transactions, isEmpty);
      final updated = controller.byId(space.id)!;
      expect(updated.netBalanceOf(rami.id), 30.0); // paid 60, owes 30 share
    });

    test('mismatched payer sum is rejected', () async {
      final space = await create();
      final controller = container.read(spaceControllerProvider.notifier);
      expect(
        () => controller.addExpense(spaceId: space.id, title: 'x', amount: 100, payers: [ExpensePayer(memberId: space.members.first.id, amount: 50)], shares: SpaceController.equalShares(100, [space.members.first.id])),
        throwsA(isA<FormatException>()),
      );
    });

    test('deleting an expense removes its linked transaction from money', () async {
      final space = await create();
      final me = space.members.first;
      final controller = container.read(spaceControllerProvider.notifier);
      final expense = await controller.addExpense(spaceId: space.id, title: 'فندق', amount: 40, payers: [ExpensePayer(memberId: me.id, amount: 40)], shares: SpaceController.equalShares(40, [me.id]));
      expect(container.read(financeControllerProvider).value!.transactions, hasLength(1));
      await controller.deleteExpense(space.id, expense.id);
      expect(container.read(financeControllerProvider).value!.transactions, isEmpty);
    });

    test('a gift expense records the payer transaction but creates no debt', () async {
      final space = await create();
      final me = space.members.first;
      final controller = container.read(spaceControllerProvider.notifier);
      await controller.addExpense(spaceId: space.id, title: 'قهوة الصباح', amount: 15, payers: [ExpensePayer(memberId: me.id, amount: 15)], shares: const [], isGift: true);
      expect(container.read(financeControllerProvider).value!.transactions, hasLength(1));
      final updated = controller.byId(space.id)!;
      expect(updated.netBalanceOf(me.id), 0.0);
    });

    test('confirmSettlement records income only for the recipient (the local user)', () async {
      final space = await create();
      final rami = space.members[1];
      final controller = container.read(spaceControllerProvider.notifier);
      await controller.confirmSettlement(spaceId: space.id, fromMemberId: rami.id, toMemberId: space.members.first.id, amount: 20);
      final snapshot = container.read(financeControllerProvider).value!;
      expect(snapshot.transactions, hasLength(1));
      expect(snapshot.transactions.single.type, FinanceTransactionType.income);
    });

    test('a pot deposit by the local user records an expense transaction', () async {
      final space = await create(mode: SpaceMode.sharedPot, kind: SpaceKind.family);
      final me = space.members.first;
      final controller = container.read(spaceControllerProvider.notifier);
      await controller.addPotEntry(spaceId: space.id, memberId: me.id, type: PotEntryType.deposit, amount: 200);
      expect(container.read(financeControllerProvider).value!.transactions, hasLength(1));
      final updated = controller.byId(space.id)!;
      expect(updated.potBalance, 200.0);
    });

    test('removeMember with no history deletes the member outright', () async {
      final space = await create();
      final lina = space.members[2];
      final controller = container.read(spaceControllerProvider.notifier);
      await controller.removeMember(space.id, lina.id);
      final updated = controller.byId(space.id)!;
      expect(updated.members.any((m) => m.id == lina.id), isFalse);
    });

    test('removeMember with expense history soft-removes (leftAt set, still counted historically)', () async {
      final space = await create();
      final lina = space.members[2];
      final controller = container.read(spaceControllerProvider.notifier);
      await controller.addExpense(spaceId: space.id, title: 'x', amount: 30, payers: [ExpensePayer(memberId: lina.id, amount: 30)], shares: SpaceController.equalShares(30, [lina.id]));
      await controller.removeMember(space.id, lina.id);
      final updated = controller.byId(space.id)!;
      final stillPresent = updated.members.firstWhere((m) => m.id == lina.id);
      expect(stillPresent.isActive, isFalse);
      expect(updated.activeMembers.any((m) => m.id == lina.id), isFalse);
    });

    test('archiving and unarchiving a space toggles the flag', () async {
      final space = await create();
      final controller = container.read(spaceControllerProvider.notifier);
      await controller.archiveSpace(space.id);
      expect(controller.byId(space.id)!.archived, isTrue);
      await controller.unarchiveSpace(space.id);
      expect(controller.byId(space.id)!.archived, isFalse);
    });
  });
}
