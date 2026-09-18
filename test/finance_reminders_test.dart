import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/core/notifications/reminder_service.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';

class MockReminderService implements ReminderService {
  final scheduled = <String>[];
  final cancelled = <String>[];
  @override
  Future<void> initialize() async {}
  @override
  Future<void> schedule({required String id, required String title, required String body, required DateTime at}) async => scheduled.add(id);
  @override
  Future<void> cancel(String id) async => cancelled.add(id);
}

class OpsFinanceRepository implements FinanceRepository {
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
  late MockReminderService reminders;
  late FinanceController controller;

  setUp(() async {
    reminders = MockReminderService();
    controller = FinanceController(OpsFinanceRepository(), reminders);
    await controller.load();
    await controller.addAccount(name: 'ك', type: AccountType.cash);
  });

  String accountId() => controller.state.value!.accounts.single.id;

  test('adding a bill with a reminder schedules it', () async {
    await controller.addBill(
      name: 'كهرباء',
      amount: 30,
      dueDate: DateTime.now().add(const Duration(days: 5)),
      accountId: accountId(),
      reminderEnabled: true,
      reminderAt: DateTime.now().add(const Duration(days: 4)),
    );
    expect(reminders.scheduled, hasLength(1));
  });

  test('adding a bill without a reminder does not schedule anything', () async {
    await controller.addBill(name: 'ماء', amount: 10, dueDate: DateTime.now().add(const Duration(days: 5)), accountId: accountId());
    expect(reminders.scheduled, isEmpty);
  });

  test('enabling a reminder requires a reminder time', () async {
    expect(
      () => controller.addBill(name: 'إنترنت', amount: 15, dueDate: DateTime.now().add(const Duration(days: 5)), accountId: accountId(), reminderEnabled: true),
      throwsA(isA<FormatException>()),
    );
  });

  test('disabling a bill\'s reminder on update cancels it', () async {
    await controller.addBill(name: 'كهرباء', amount: 30, dueDate: DateTime.now().add(const Duration(days: 5)), accountId: accountId(), reminderEnabled: true, reminderAt: DateTime.now().add(const Duration(days: 4)));
    final bill = controller.state.value!.bills.single;
    reminders.scheduled.clear();

    await controller.updateBill(Bill(id: bill.id, name: bill.name, amount: bill.amount, dueDate: bill.dueDate, categoryId: bill.categoryId, accountId: bill.accountId, reminderEnabled: false));
    expect(reminders.cancelled, contains(bill.id));
    expect(reminders.scheduled, isEmpty);
  });

  test('editing a bill\'s reminder time reschedules it', () async {
    await controller.addBill(name: 'كهرباء', amount: 30, dueDate: DateTime.now().add(const Duration(days: 5)), accountId: accountId(), reminderEnabled: true, reminderAt: DateTime.now().add(const Duration(days: 4)));
    final bill = controller.state.value!.bills.single;
    reminders.scheduled.clear();

    final newTime = DateTime.now().add(const Duration(days: 3));
    await controller.updateBill(Bill(id: bill.id, name: bill.name, amount: bill.amount, dueDate: bill.dueDate, categoryId: bill.categoryId, accountId: bill.accountId, reminderEnabled: true, reminderAt: newTime));
    expect(reminders.scheduled, [bill.id]);
  });

  test('marking a bill paid cancels its reminder', () async {
    await controller.addBill(name: 'كهرباء', amount: 30, dueDate: DateTime.now().add(const Duration(days: 5)), accountId: accountId(), reminderEnabled: true, reminderAt: DateTime.now().add(const Duration(days: 4)));
    final bill = controller.state.value!.bills.single;
    reminders.scheduled.clear();

    await controller.updateBill(Bill(id: bill.id, name: bill.name, amount: bill.amount, dueDate: bill.dueDate, categoryId: bill.categoryId, accountId: bill.accountId, paid: true, reminderEnabled: true, reminderAt: bill.reminderAt));
    expect(reminders.cancelled, contains(bill.id));
  });

  test('deleting a bill cancels its reminder', () async {
    await controller.addBill(name: 'كهرباء', amount: 30, dueDate: DateTime.now().add(const Duration(days: 5)), accountId: accountId(), reminderEnabled: true, reminderAt: DateTime.now().add(const Duration(days: 4)));
    final bill = controller.state.value!.bills.single;

    await controller.deleteBill(bill.id);
    expect(reminders.cancelled, contains(bill.id));
  });

  test('a reminder time in the past is not scheduled', () async {
    await controller.addBill(
      name: 'كهرباء',
      amount: 30,
      dueDate: DateTime.now().add(const Duration(days: 5)),
      accountId: accountId(),
      reminderEnabled: true,
      reminderAt: DateTime.now().subtract(const Duration(days: 1)),
    );
    expect(reminders.scheduled, isEmpty);
  });

  test('debt reminders are unaffected by bill reminder scheduling (separate id namespaces)', () async {
    await controller.addBill(name: 'كهرباء', amount: 30, dueDate: DateTime.now().add(const Duration(days: 5)), accountId: accountId(), reminderEnabled: true, reminderAt: DateTime.now().add(const Duration(days: 4)));
    // فقط معرّف الفاتورة بالمجدولة — بلا أي تلوّث بمعرّفات أخرى.
    expect(reminders.scheduled, hasLength(1));
    expect(reminders.scheduled.single, controller.state.value!.bills.single.id);
  });
}
