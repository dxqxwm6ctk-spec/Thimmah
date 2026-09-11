import 'person.dart';

abstract interface class PeopleRepository {
  Future<List<Person>> loadPeople();
  Future<void> savePeople(List<Person> people);
}
