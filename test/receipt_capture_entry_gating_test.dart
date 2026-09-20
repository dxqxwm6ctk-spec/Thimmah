import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/entitlement/entitlement_controller.dart';
import 'package:thimmah/core/entitlement/feature_gate.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/finance/presentation/money_screen.dart';
import 'package:thimmah/features/receipts/presentation/receipt_capture_screen.dart';
import 'package:thimmah/l10n/app_localizations.dart';

Future<SharedPreferences> _preferences() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

void main() {
  group('Money screen camera entry point gating', () {
    testWidgets('a free (non-Pro) user tapping the camera button sees the Pro upgrade sheet, not the capture screen', (tester) async {
      final preferences = await _preferences();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          isProProvider.overrideWithValue(false),
          sharedPreferencesProvider.overrideWithValue(preferences),
          financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [...AppLocalizations.localizationsDelegates, ...GlobalMaterialLocalizations.delegates],
          routerConfig: GoRouter(routes: [
            GoRoute(path: '/', builder: (context, state) => const Scaffold(body: MoneyScreen())),
            GoRoute(path: '/pro', builder: (context, state) => const Scaffold(body: Text('صفحة الاشتراك'))),
          ]),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('تصوير فاتورة'));
      await tester.pumpAndSettle();

      expect(find.byType(LockedFeatureCard), findsOneWidget);
      expect(find.text(PremiumFeature.receiptCapture.title), findsOneWidget);
      expect(find.byType(ReceiptCaptureScreen), findsNothing);
    });

    testWidgets('a Pro subscriber tapping the camera button opens the capture screen directly', (tester) async {
      final preferences = await _preferences();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          isProProvider.overrideWithValue(true),
          sharedPreferencesProvider.overrideWithValue(preferences),
          financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [...AppLocalizations.localizationsDelegates, ...GlobalMaterialLocalizations.delegates],
          routerConfig: GoRouter(routes: [
            GoRoute(path: '/', builder: (context, state) => const Scaffold(body: MoneyScreen())),
            GoRoute(path: '/pro', builder: (context, state) => const Scaffold(body: Text('صفحة الاشتراك'))),
          ]),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('تصوير فاتورة'));
      // ما منستعمل `pumpAndSettle` هون: `ReceiptCaptureScreen` بتبدأ
      // تهيئة كاميرا حقيقية (`availableCameras()`) اللي ما بترجع أبداً
      // بقناة المنصّة الوهمية داخل الاختبارات — نفحص فقط إنها انفتحت
      // (تجاوزت البوابة)، مو إنها خلصت تهيئة الكاميرا.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(LockedFeatureCard), findsNothing);
      expect(find.byType(ReceiptCaptureScreen), findsOneWidget);
    });
  });
}
