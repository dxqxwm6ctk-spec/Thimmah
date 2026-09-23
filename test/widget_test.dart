// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/features/splash/presentation/splash_duration.dart';
import 'package:thimmah/app.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/onboarding/presentation/onboarding_screen.dart';

void main() {
  testWidgets('Thimmah dashboard loads', (WidgetTester tester) async {
    // نعلّم شاشة الترحيب "متشافة" مسبقاً — هذا الاختبار يفحص لوحة
    // التحكم مباشرة، لا تدفق أول تشغيل (مغطّى بملف onboarding).
    SharedPreferences.setMockInitialValues({onboardingSeenKey: true});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(overrides: [splashDurationProvider.overrideWithValue(Duration.zero), peopleRepositoryProvider.overrideWithValue(LocalPeopleRepository(preferences)), financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)), sharedPreferencesProvider.overrideWithValue(preferences)], child: const ThimmahApp()));
    await tester.pumpAndSettle();
    expect(find.text('ذمّتي'), findsWidgets);
    expect(find.text('صافي المركز المالي'), findsWidgets);
    expect(find.text('إضافة عملية'), findsNothing);
  });
}
