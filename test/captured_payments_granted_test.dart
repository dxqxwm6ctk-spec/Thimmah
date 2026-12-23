import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/entitlement/entitlement_controller.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/payment_capture/presentation/captured_payments_screen.dart';
import 'package:thimmah/l10n/app_localizations.dart';

/// على جهاز حقيقي بإذن الإشعارات مفعّل بيظهر مفتاح «تطبيقات البنوك» —
/// كان بيرمي «ListTile background color or ink splashes may be invisible»
/// لأنه داخل Container ملوّن. باقي الاختبارات ما بتشوفه (القناة غير متاحة).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('thimmah/payment_capture');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async => switch (call.method) {
      'access' => 'granted',
      'drain' => <Object?>[],
      _ => null,
    });
  });

  tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('granted access shows the bank-apps toggle without errors ($mode)', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          isProProvider.overrideWithValue(true),
          financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          home: const CapturedPaymentsScreen(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(SwitchListTile), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(preferences.getBool('payment_capture.bank_apps'), isTrue);
    });
  }
}
