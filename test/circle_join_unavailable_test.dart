import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/savings_circles/presentation/savings_circle_controller.dart';
import 'package:thimmah/features/savings_circles/presentation/savings_circle_join_screen.dart';
import 'package:thimmah/l10n/app_localizations.dart';

/// شاشة الانضمام لما المشاركة مش متاحة: سبب واضح، ومحتوى متوسّط.
/// مستخدم مسجّل دخول والسحابة متوقفة ما لازم ينطلب منه «سجّل دخولك».
void main() {
  Future<void> pump(WidgetTester tester, CircleShareBlock block) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        circleShareBlockProvider.overrideWithValue(block),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: const SavingsCircleJoinScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('signed out: asks to sign in, centered', (tester) async {
    await pump(tester, CircleShareBlock.signedOut);
    expect(find.text('Sign in first'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    final screenCenter = tester.getSize(find.byType(Scaffold)).width / 2;
    expect(tester.getCenter(find.text('Sign in first')).dx, closeTo(screenCenter, 1));
  });

  testWidgets('signed in but cloud sync off: explains, no sign-in button', (tester) async {
    await pump(tester, CircleShareBlock.cloudOff);
    expect(find.text('Sharing is off for now'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });
}
