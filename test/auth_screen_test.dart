import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/auth/presentation/auth_screen.dart';
import 'package:thimmah/l10n/app_localizations.dart';

/// فحص دخاني لشاشة الدخول الجديدة (D18) بالوضعين والمقاسين المعتمدين
/// بباقي الشاشات — اكتشف هذا الاختبار عطلاً حقيقياً (`margin` سالب
/// بشعار «أنا وأنت») قبل أن يصل لأي جهاز حقيقي.
void main() {
  Future<void> pump(WidgetTester tester, {Size size = const Size(390, 844), ThemeMode mode = ThemeMode.light}) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: '/auth', routes: [
      GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
      GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('home'))),
    ]);
    // «متابعة بدون حساب» بتحفظ guest_mode محلياً — لازم SharedPreferences حقيقية.
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [authControllerProvider.overrideWith((ref) => AuthController(false)), sharedPreferencesProvider.overrideWithValue(preferences)],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final size in const [Size(390, 844), Size(360, 740)]) {
      testWidgets('auth screen renders without overflow ($mode, $size)', (tester) async {
        await pump(tester, size: size, mode: mode);
        expect(tester.takeException(), isNull);
        expect(find.text('المتابعة باستخدام Google'), findsOneWidget);
        expect(find.text('المتابعة بدون حساب'), findsOneWidget);
      });
    }
  }

  testWidgets('continuing without an account navigates to /home', (tester) async {
    await pump(tester);
    await tester.tap(find.text('المتابعة بدون حساب'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  group('screen background follows the actual brightness (not the inverted hero-card convention)', () {
    // ثبّتنا هالسلوك بعد عطل حقيقي: الشاشة استعملت `heroSurfaceOn`
    // (معكوسة عمداً لبطاقات *داخل* شاشة) كخلفية للشاشة نفسها، فطلعت
    // فاتحة بالوضع الداكن والعكس بالصح. هاي الاختبارات تمنع رجوعه.
    testWidgets('dark mode: background is AppTheme.ink, not the inverted paper', (tester) async {
      await pump(tester, mode: ThemeMode.dark);
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, AppTheme.ink);
    });

    testWidgets('light mode: background is AppTheme.paper, not the inverted ink', (tester) async {
      await pump(tester, mode: ThemeMode.light);
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, AppTheme.paper);
    });
  });
}
