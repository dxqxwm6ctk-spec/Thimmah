import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/domain/people_filters.dart';
import 'package:thimmah/features/people/domain/people_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/notifications/reminder_service.dart';
import 'package:thimmah/core/auth/auth_controller.dart';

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

class MemoryPeopleRepository implements PeopleRepository {
  MemoryPeopleRepository(this.people);
  List<Person> people;
  @override
  Future<List<Person>> loadPeople() async => people;
  @override
  Future<void> savePeople(List<Person> people) async => this.people = people;
}

Person _person(String id, String name, double balance) => Person(
      id: id,
      name: name,
      initials: name.substring(0, 1),
      colorValue: 0xFFE3ECFF,
      transactions: balance == 0
          ? []
          : [DebtTransaction(id: 'd$id', note: 'دين', amount: balance.abs(), date: DateTime(2026, 9, 1), direction: balance > 0 ? DebtDirection.owedToMe : DebtDirection.owedByMe)],
    );

void main() {
  test('supports person CRUD and prevents invalid names', () async {
    final repository = MemoryPeopleRepository([_person('1', 'أحمد', 100)]);
    final controller = PeopleController(repository);
    await controller.load();

    await controller.addPerson('سارة');
    expect(controller.state.value!.length, 2);
    final addedPerson = controller.state.value!.firstWhere((person) => person.name == 'سارة');
    await controller.updatePerson(addedPerson.id, 'سارة الجديدة');
    expect(controller.state.value!.any((person) => person.name == 'سارة الجديدة'), isTrue);
    await controller.deletePerson(addedPerson.id);
    expect(controller.state.value!.length, 1);
    await expectLater(controller.addPerson(' '), throwsA(isA<FormatException>()));
  });

  test('supports partial and full payment and rejects overpayment', () async {
    final repository = MemoryPeopleRepository([_person('1', 'أحمد', 100)]);
    final controller = PeopleController(repository);
    await controller.load();

    await controller.addPayment(personId: '1', amount: 35);
    expect(controller.state.value!.single.remainingBalance, 65);
    await expectLater(controller.addPayment(personId: '1', amount: 66), throwsA(isA<FormatException>()));
    await controller.addPayment(personId: '1', amount: 65);
    expect(controller.state.value!.single.isSettled, isTrue);
  });

  test('search and filters return the expected people', () {
    final people = [_person('1', 'أحمد', 100), _person('2', 'سارة', -50), _person('3', 'علي', 0)];
    expect(filterPeople(people, query: 'أحمد').single.name, 'أحمد');
    expect(filterPeople(people, filter: PeopleFilter.owedToMe).single.name, 'أحمد');
    expect(filterPeople(people, filter: PeopleFilter.owedByMe).single.name, 'سارة');
  });

  test('local repository preserves people and transaction dates', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = LocalPeopleRepository(preferences);
    final date = DateTime(2026, 9, 11, 14, 30);
    final original = [Person(id: '1', name: 'أحمد', initials: 'أ', colorValue: 0xFFE3ECFF, transactions: [DebtTransaction(id: 'd1', note: 'غداء', amount: 25, date: date, direction: DebtDirection.owedToMe, dueDate: DateTime(2026, 9, 20), reminderAt: DateTime(2026, 9, 19, 9), reminderEnabled: true)])];

    await repository.savePeople(original);
    final loaded = await repository.loadPeople();
    expect(loaded.single.name, 'أحمد');
    expect(loaded.single.transactions.single.date, date);
    expect(loaded.single.transactions.single.amount, 25);
    expect(loaded.single.transactions.single.dueDate, DateTime(2026, 9, 20));
    expect(loaded.single.transactions.single.reminderAt, DateTime(2026, 9, 19, 9));
    expect(loaded.single.transactions.single.reminderEnabled, isTrue);
  });

  test('settings persist theme, privacy, and language choices', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final settings = SettingsController(preferences);
    await settings.setTheme(ThemeChoice.dark);
    await settings.setHideAmounts(true);
    await settings.setLanguage('en');

    final restored = SettingsController(preferences);
    expect(restored.state.themeChoice, ThemeChoice.dark);
    expect(restored.state.hideAmounts, isTrue);
    expect(restored.state.languageCode, 'en');
  });

  test('controller schedules and cancels reminders through its service', () async {
    final reminders = MockReminderService();
    final repository = MemoryPeopleRepository([_person('1', 'أحمد', 0)]);
    final controller = PeopleController(repository, reminders);
    await controller.load();
    await controller.addDebt(personId: '1', amount: 25, direction: DebtDirection.owedToMe, dueDate: DateTime.now().add(const Duration(days: 2)), reminderAt: DateTime.now().add(const Duration(days: 1)), reminderEnabled: true);
    expect(reminders.scheduled, hasLength(1));
    await controller.deletePerson('1');
    expect(reminders.cancelled, isNotEmpty);
  });

  test('auth errors are mapped to Arabic messages and disabled auth stays local', () {
    expect(authErrorMessage('invalid-email'), 'البريد الإلكتروني غير صالح');
    expect(authErrorMessage('wrong-password'), 'البريد الإلكتروني أو كلمة المرور غير صحيحة');
    expect(authErrorMessage('network-request-failed'), 'تعذر الاتصال بالإنترنت');
    expect(AuthController(false).state.status, AuthStatus.disabled);
  });
}
