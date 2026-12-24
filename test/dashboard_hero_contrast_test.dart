import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/app.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/onboarding/presentation/onboarding_screen.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';
import 'package:thimmah/features/splash/presentation/splash_duration.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

/// أرقام البطاقة الرئيسية كانت بلون غامق على سطح غامق بالوضع الفاتح.
void main() {
  for (final brightness in Brightness.values) {
    testWidgets('hero card figures are readable (${brightness.name})', (tester) async {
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
        final finance = container.read(financeControllerProvider.notifier);
        await finance.load();
        await finance.addAccount(name: 'البنك', type: AccountType.bank, openingBalance: 620);
      });
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const ThimmahApp()));
      await tester.pumpAndSettle();

      final label = find.text('عليك للناس');
      expect(label, findsOneWidget);
      expect(Theme.of(tester.element(label)).brightness, brightness);
      final card = find.ancestor(of: find.text('صافي المركز المالي'), matching: find.byType(Container)).first;
      final figures = tester.widgetList<Text>(find.descendant(of: card, matching: find.textContaining('د.أ')));
      expect(figures.length, 4);
      for (final figure in figures) {
        expect(_contrast(figure.style!.color!, AppTheme.heroSurfaceOn(brightness)), greaterThan(4.5), reason: figure.data);
      }
    });
  }
}
