import 'person.dart';

enum PeopleFilter { all, owedToMe, owedByMe }

List<Person> filterPeople(Iterable<Person> people, {String query = '', PeopleFilter filter = PeopleFilter.all}) {
  final normalizedQuery = query.trim().toLowerCase();
  return people.where((person) {
    final matchesQuery = normalizedQuery.isEmpty || person.name.toLowerCase().contains(normalizedQuery);
    final matchesFilter = switch (filter) {
      PeopleFilter.all => true,
      PeopleFilter.owedToMe => person.balance > 0,
      PeopleFilter.owedByMe => person.balance < 0,
    };
    return matchesQuery && matchesFilter;
  }).toList();
}
