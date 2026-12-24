import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/app.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/onboarding/presentation/onboarding_screen.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';
import 'package:thimmah/features/people/presentation/people_screen.dart';
import 'package:thimmah/features/splash/presentation/splash_duration.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

/// رقما «لك عند الناس» و«عليك للناس» كانوا بلون فاتح على بطاقة فاتحة بالوضع الغامق.
void main() {
  for (final brightness in Brightness.values) {
    testWidgets('people summary figures are readable (${brightness.name})', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      SharedPreferences.setMockInitialValues({onboardingSeenKey: true});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(overrides: [
        splashDurationProvider.overrideWithValue(Duration.zero),
        peopleRepositoryProvider.overrideWithValue(LocalPeopleRepository(preferences)),
        financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
        sharedPreferencesProvider.overrideWithValue(preferences),
      ]);
      addTearDown(container.dispose);
      await tester.runAsync(() async {
        final people = container.read(peopleControllerProvider.notifier);
        await people.addPerson('أحمد');
        await people.addPerson('سارة');
        String id(String name) => container.read(peopleControllerProvider).value!.firstWhere((person) => person.name == name).id;
        await people.addDebt(personId: id('أحمد'), amount: 150, direction: DebtDirection.owedToMe, note: 'سلفة');
        await people.addDebt(personId: id('سارة'), amount: 75, direction: DebtDirection.owedByMe, note: 'رحلة');
      });
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const ThimmahApp()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الأشخاص').last);
      await tester.pumpAndSettle();

      final label = find.descendant(of: find.byType(PeopleScreen), matching: find.text('عليك للناس'));
      expect(label, findsOneWidget);
      expect(Theme.of(tester.element(label)).brightness, brightness);
      final card = find.ancestor(of: label, matching: find.byType(Container)).first;
      final figures = tester.widgetList<Text>(find.descendant(of: card, matching: find.textContaining('د.أ')));
      expect(figures.length, 3);
      for (final figure in figures) {
        expect(_contrast(figure.style!.color!, AppTheme.heroSurfaceOn(brightness)), greaterThan(4.5), reason: figure.data);
      }
    });
  }
}
