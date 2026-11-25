import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/settings/presentation/profile_screen.dart';
import 'package:thimmah/l10n/app_localizations.dart';

/// فحص دخاني لشاشة الملف الشخصي — بلا مستخدم فعلي (Supabase غير مهيّأ
/// بالاختبارات)، فقط للتأكد إنها ما تنهار وتعرض الحقول المتوقعة.
void main() {
  Future<void> pump(WidgetTester tester, {ThemeMode mode = ThemeMode.light}) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: '/profile', routes: [
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          (ref) => AuthController(false)..state = const AuthState(status: AuthStatus.authenticated),
        ),
      ],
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
    testWidgets('profile screen renders without overflow ($mode)', (tester) async {
      await pump(tester, mode: mode);
      expect(tester.takeException(), isNull);
      expect(find.text('الاسم'), findsOneWidget);
      expect(find.text('رقم الهاتف'), findsOneWidget);
      expect(find.text('البريد الإلكتروني'), findsOneWidget);
      expect(find.text('حفظ'), findsOneWidget);
    });
  }

  testWidgets('empty name shows a validation error on save', (tester) async {
    await pump(tester);
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('الاسم مطلوب'), findsOneWidget);
  });
}
