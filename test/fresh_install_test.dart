import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';

void main() {
  group('تثبيت جديد', () {
    test('ما في أشخاص وهميين عند أول تشغيل', () async {
      // كان بيرجّع ٣ أشخاص تجريبيين («حسين قديم»، «أمي ❤️»)، فأول ما
      // ينزّل المستخدم التطبيق بيلاقي ديوناً مش إله.
      SharedPreferences.setMockInitialValues({});
      final repository = LocalPeopleRepository(await SharedPreferences.getInstance());
      expect(await repository.loadPeople(), isEmpty);
    });

    test('ما في بيانات مالية وهمية', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = LocalFinanceRepository(await SharedPreferences.getInstance());
      final snapshot = await repository.load();
      expect(snapshot.accounts, isEmpty);
      expect(snapshot.transactions, isEmpty);
    });

    test('قائمة فاضية محفوظة بتضل فاضية', () async {
      SharedPreferences.setMockInitialValues({'thimmah.people.v1': '[]'});
      final repository = LocalPeopleRepository(await SharedPreferences.getInstance());
      expect(await repository.loadPeople(), isEmpty);
    });
  });

  group('حماية البيانات عند تلف التخزين', () {
    test('نص تالف بيرمي خطأ ولا بيرجّع فاضي', () async {
      // الأهم بهالملف. القائمة الفاضية بتبدو «ما في بيانات»، وأول
      // تعديل بعدها بيستدعي savePeople فبيكتب فوق النص الأصلي —
      // يعني بيانات المستخدم بتضيع بسبب عطل قراءة.
      SharedPreferences.setMockInitialValues({'thimmah.people.v1': '{ليس JSON'});
      final repository = LocalPeopleRepository(await SharedPreferences.getInstance());
      expect(repository.loadPeople, throwsA(isA<FormatException>()));
    });

    test('النص التالف بيضل مخزّناً بعد فشل القراءة', () async {
      const corrupt = '{ليس JSON';
      SharedPreferences.setMockInitialValues({'thimmah.people.v1': corrupt});
      final preferences = await SharedPreferences.getInstance();
      final repository = LocalPeopleRepository(preferences);

      await expectLater(repository.loadPeople, throwsA(isA<FormatException>()));

      // ما انمسح — لسا فيه أمل نستعيده يدوياً.
      expect(preferences.getString('thimmah.people.v1'), corrupt);
    });

    test('بيانات سليمة بتنقرأ عادي', () async {
      SharedPreferences.setMockInitialValues({
        'thimmah.people.v1':
            '[{"id":"p1","name":"سالم","initials":"س","colorValue":1,"transactions":[]}]',
      });
      final repository = LocalPeopleRepository(await SharedPreferences.getInstance());
      final people = await repository.loadPeople();
      expect(people.single.name, 'سالم');
    });

    test('الحفظ ثم القراءة بيرجّع نفس الأشخاص', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = LocalPeopleRepository(await SharedPreferences.getInstance());
      await repository.savePeople([
        Person(id: 'p1', name: 'سالم', initials: 'س', colorValue: 1, transactions: []),
      ]);
      expect((await repository.loadPeople()).single.name, 'سالم');
    });
  });
}
