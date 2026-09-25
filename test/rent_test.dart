import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/notifications/reminder_service.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart' show reminderServiceProvider;
import 'package:thimmah/features/rent/domain/rent_models.dart';
import 'package:thimmah/features/rent/presentation/rent_controller.dart';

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

class _RecordingReminders implements ReminderService {
  final scheduled = <String, DateTime>{};
  @override
  Future<void> initialize() async {}
  @override
  Future<void> schedule({required String id, required String title, required String body, required DateTime at}) async => scheduled[id] = at;
  @override
  Future<void> cancel(String id) async => scheduled.remove(id);
}

int _counter = 0;
String _id() => 'id-${_counter++}';

void main() {
  group('rent schedule', () {
    test('a calendar-year contract generates 12 monthly payments on the due day', () {
      final payments = generateRentSchedule(start: DateTime(2026, 1, 1), end: DateTime(2026, 12, 31), dueDay: 5, amount: 250, newId: _id);
      expect(payments, hasLength(12));
      expect(payments.first.dueDate, DateTime(2026, 1, 5));
      expect(payments.last.period, DateTime(2026, 12));
      expect(payments.every((item) => item.amount == 250), isTrue);
    });

    test('regenerating keeps paid payments untouched and reprices the rest', () {
      final original = generateRentSchedule(start: DateTime(2026, 1, 1), end: DateTime(2026, 3, 31), dueDay: 1, amount: 250, newId: _id);
      final paid = original.first.copyWith(paidAt: DateTime(2026, 1, 1), paidAmount: 250, transactionId: 'tx');
      final regenerated = generateRentSchedule(start: DateTime(2026, 1, 1), end: DateTime(2026, 3, 31), dueDay: 1, amount: 300, newId: _id, existing: [paid, ...original.skip(1)]);
      expect(regenerated.first.amount, 250);
      expect(regenerated.first.transactionId, 'tx');
      expect(regenerated[1].amount, 300);
      expect(regenerated[1].id, original[1].id);
    });

    test('status is derived from dates: late, due soon, upcoming, paid, awaiting confirmation', () {
      final now = DateTime(2026, 9, 25);
      RentPayment at(DateTime due) => RentPayment(id: _id(), period: DateTime(due.year, due.month), dueDate: due, amount: 100);
      expect(at(DateTime(2026, 9, 20)).statusAt(now), RentPaymentStatus.late);
      expect(at(DateTime(2026, 10, 1)).statusAt(now), RentPaymentStatus.dueSoon);
      expect(at(DateTime(2026, 11, 1)).statusAt(now), RentPaymentStatus.upcoming);
      expect(at(DateTime(2026, 9, 1)).copyWith(paidAt: now).statusAt(now), RentPaymentStatus.paid);
      expect(at(DateTime(2026, 10, 1)).copyWith(paidAt: now, awaitingConfirmation: true).statusAt(now), RentPaymentStatus.awaitingConfirmation);
    });

    test('month summary splits the month into paid, due and late', () {
      final now = DateTime(2026, 9, 25);
      RentContract contract(int dueDay, {bool paid = false}) {
        var payments = generateRentSchedule(start: DateTime(2026, 9), end: DateTime(2026, 9, 30), dueDay: dueDay, amount: 100, newId: _id);
        if (paid) payments = [payments.single.copyWith(paidAt: now, paidAmount: 100)];
        return RentContract(id: _id(), role: RentRole.landlord, propertyName: 'x', propertyType: PropertyType.apartment, counterpartyName: '', monthlyRent: 100, startDate: DateTime(2026, 9), endDate: DateTime(2026, 9, 30), dueDay: dueDay, payments: payments);
      }

      final summary = RentMonthSummary.compute([contract(20), contract(28), contract(5, paid: true)], now);
      expect(summary.total, 300);
      expect(summary.late, 100);
      expect(summary.due, 100);
      expect(summary.paid, 100);
    });
  });

  group('rent controller', () {
    late ProviderContainer container;
    late _MemoryFinanceRepository finance;
    late _RecordingReminders reminders;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      finance = _MemoryFinanceRepository();
      reminders = _RecordingReminders();
      container = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        financeRepositoryProvider.overrideWithValue(finance),
        reminderServiceProvider.overrideWithValue(reminders),
      ]);
      container.read(financeControllerProvider);
      await container.read(financeControllerProvider.notifier).load();
      await container.read(financeControllerProvider.notifier).addAccount(name: 'البنك', type: AccountType.bank);
      await container.read(rentControllerProvider.notifier).load();
    });

    tearDown(() => container.dispose());

    Future<RentContract> create(RentRole role) => container.read(rentControllerProvider.notifier).createContract(
      role: role,
      propertyName: 'شقة عبدون',
      propertyType: PropertyType.apartment,
      counterpartyName: 'أحمد الزعبي',
      monthlyRent: 250,
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 12, 31),
      dueDay: 1,
    );

    test('a landlord payment becomes income under «إيجارات» and gets a receipt number', () async {
      final contract = await create(RentRole.landlord);
      final payment = contract.sortedPayments.first;
      final saved = await container.read(rentControllerProvider.notifier).markPaid(contractId: contract.id, paymentId: payment.id, amount: 250, paidAt: DateTime(2026, 1, 2), method: RentPaymentMethod.bankTransfer);

      final snapshot = container.read(financeControllerProvider).value!;
      final transaction = snapshot.transactions.single;
      expect(transaction.type, FinanceTransactionType.income);
      expect(snapshot.categories.firstWhere((item) => item.id == transaction.categoryId).name, rentIncomeCategoryName);
      expect(saved.transactionId, transaction.id);
      expect(saved.receiptNumber, 'RC-2026-0001');
      expect(container.read(rentPaymentByTransactionProvider)[transaction.id]?.contract.id, contract.id);
    });

    test('a tenant payment becomes an expense under «سكن»', () async {
      final contract = await create(RentRole.tenant);
      await container.read(rentControllerProvider.notifier).markPaid(contractId: contract.id, paymentId: contract.sortedPayments.first.id, amount: 250, paidAt: DateTime(2026, 1, 2), method: RentPaymentMethod.cash);
      final snapshot = container.read(financeControllerProvider).value!;
      expect(snapshot.transactions.single.type, FinanceTransactionType.expense);
      expect(snapshot.categories.firstWhere((item) => item.id == snapshot.transactions.single.categoryId).name, rentExpenseCategoryName);
    });

    test('marking the same payment twice does not record a second transaction', () async {
      final contract = await create(RentRole.landlord);
      final controller = container.read(rentControllerProvider.notifier);
      final paymentId = contract.sortedPayments.first.id;
      await controller.markPaid(contractId: contract.id, paymentId: paymentId, amount: 250, paidAt: DateTime(2026, 1, 2), method: RentPaymentMethod.cash);
      await controller.markPaid(contractId: contract.id, paymentId: paymentId, amount: 250, paidAt: DateTime(2026, 1, 2), method: RentPaymentMethod.cash);
      expect(container.read(financeControllerProvider).value!.transactions, hasLength(1));
    });

    test('reverting a payment deletes its transaction from money', () async {
      final contract = await create(RentRole.landlord);
      final controller = container.read(rentControllerProvider.notifier);
      final paymentId = contract.sortedPayments.first.id;
      await controller.markPaid(contractId: contract.id, paymentId: paymentId, amount: 250, paidAt: DateTime(2026, 1, 2), method: RentPaymentMethod.cash);
      await controller.revertPayment(contract.id, paymentId);
      expect(container.read(financeControllerProvider).value!.transactions, isEmpty);
      expect(controller.byId(contract.id)!.payments.firstWhere((item) => item.id == paymentId).isSettledLocally, isFalse);
    });

    test('an accepted postponement moves the due date', () async {
      final contract = await create(RentRole.landlord);
      await container.read(rentControllerProvider.notifier).postponePayment(contract.id, DateTime(2026, 10), DateTime(2026, 10, 6));
      final updated = container.read(rentControllerProvider.notifier).byId(contract.id)!;
      expect(updated.paymentFor(DateTime(2026, 10))!.dueDate, DateTime(2026, 10, 6));
    });

    test('a renewal extends the schedule at the new rent', () async {
      final contract = await create(RentRole.tenant);
      await container.read(rentControllerProvider.notifier).applyRenewal(contract.id, rent: 265, start: DateTime(2027, 1), months: 12);
      final updated = container.read(rentControllerProvider.notifier).byId(contract.id)!;
      expect(updated.payments, hasLength(24));
      expect(updated.endDate, DateTime(2027, 12, 31));
      expect(updated.paymentFor(DateTime(2027, 6))!.amount, 265);
      expect(updated.paymentFor(DateTime(2026, 6))!.amount, 250);
    });
  });
}
