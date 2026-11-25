import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/features/splash/presentation/splash_duration.dart';
import 'package:thimmah/app.dart';
import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/settings/account_mode.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/onboarding/presentation/onboarding_screen.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';

/// نفس نمط `_pumpApp` بـauth_navigation_test.dart — `AuthController`
/// حقيقي بـ`enabled: false` بلا لمس Firebase فعلياً.
Future<ProviderContainer> _pumpApp(WidgetTester tester, {required bool seenOnboarding}) async {
  SharedPreferences.setMockInitialValues(seenOnboarding ? {onboardingSeenKey: true} : {});
  final preferences = await SharedPreferences.getInstance();
  final auth = AuthController(false);
  late ProviderContainer container;

  await tester.pumpWidget(ProviderScope(
    overrides: [
      // شاشة البداية بتحجز 3 ثواني بالإنتاج — بصفر هون حتى
      // يوصل الاختبار للمسار الفعلي فوراً.
      splashDurationProvider.overrideWithValue(Duration.zero),
      authControllerProvider.overrideWith((ref) => auth),
      peopleRepositoryProvider.overrideWithValue(LocalPeopleRepository(preferences)),
      financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
      sharedPreferencesProvider.overrideWithValue(preferences),
    ],
    child: Builder(builder: (context) {
      container = ProviderScope.containerOf(context);
      return const ThimmahApp();
    }),
  ));
  await tester.pumpAndSettle();
  return container;
}

String _currentPath(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).state.uri.path;

void main() {
  group('account-type onboarding fork (new users only)', () {
    testWidgets('a brand-new user (never onboarded) sees the account-type chooser first, not the old welcome flow', (tester) async {
      await _pumpApp(tester, seenOnboarding: false);
      expect(_currentPath(tester), '/onboarding/account-type');
      expect(find.text('كيف ستستخدم ذمّة؟'), findsOneWidget);
    });

    testWidgets('choosing "حساب فردي" proceeds into the existing unchanged 3-page welcome flow', (tester) async {
      await _pumpApp(tester, seenOnboarding: false);
      expect(find.text('حساب فردي'), findsOneWidget);

      // فردي مُختار مسبقاً افتراضياً — نضغط "متابعة" مباشرة.
      await tester.tap(find.text('متابعة'));
      await tester.pumpAndSettle();

      expect(_currentPath(tester), '/onboarding');
      // أول شاشة من التدفّق الثلاثي الأصلي بلا أي تغيير.
      expect(find.text('كل ما لك وما عليك، في رقم واحد.'), findsOneWidget);
    });

    testWidgets('choosing "حساب منشأة" proceeds to the company profile step, not the individual welcome flow', (tester) async {
      await _pumpApp(tester, seenOnboarding: false);

      await tester.tap(find.text('حساب منشأة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('متابعة'));
      await tester.pumpAndSettle();

      expect(_currentPath(tester), '/onboarding/company-profile');
      expect(find.text('بيانات المنشأة'), findsOneWidget);
    });
  });

  group('non-disruption for already-onboarded users (the critical regression to avoid)', () {
    testWidgets('an already-onboarded user never sees the account-type chooser (lands on /home, exactly as before this feature)', (tester) async {
      await _pumpApp(tester, seenOnboarding: true);
      // AuthController(false) => AuthStatus.disabled، فالـredirect الحالي
      // (غير ملموس بهذه الميزة) بيوجّه مباشرة لـ/home — هذا بالضبط
      // سلوك widget_test.dart الحالي. المهم هون فقط إنه ما ظهرت شاشة
      // اختيار نوع الحساب إطلاقاً لمستخدم onboarded مسبقاً.
      expect(_currentPath(tester), '/home');
      expect(find.text('كيف ستستخدم ذمّة؟'), findsNothing);
    });

    testWidgets('an already-onboarded user defaults to individual account mode', (tester) async {
      final container = await _pumpApp(tester, seenOnboarding: true);
      expect(container.read(accountModeProvider), AccountMode.individual);
    });
  });
}
