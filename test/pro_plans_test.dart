import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/entitlement/feature_gate.dart';
import 'package:thimmah/core/entitlement/pro_plans.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/payment_capture/data/captured_payment_store.dart';
import 'package:thimmah/features/payment_capture/data/payment_capture_channel.dart';
import 'package:thimmah/features/payment_capture/presentation/captured_payments_screen.dart';
import 'package:thimmah/features/payment_capture/presentation/payment_capture_controller.dart';
import 'package:thimmah/features/pro/presentation/pro_screen.dart';
import 'package:thimmah/l10n/app_localizations.dart';

const _yearly = ProPlan(id: 'y', isYearly: true, price: 19.99, priceString: r'$19.99', currencyCode: 'USD', pricePerMonthString: r'$1.67', trialDays: 7);
const _monthly = ProPlan(id: 'm', isYearly: false, price: 2.99, priceString: r'$2.99', currencyCode: 'USD', trialDays: 7);

class _FakeChannel extends PaymentCaptureChannel {
  int drains = 0;
  @override
  Future<CaptureAccess> access() async => CaptureAccess.granted;
  @override
  Future<List<RawPaymentMessage>> drain() async {
    drains++;
    return [RawPaymentMessage(text: 'تم خصم 12.500 د.أ من بطاقتك لدى كارفور', receivedAt: DateTime(2026, 12, 1))];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('yearly savings', () {
    expect(yearlySavingsPercent(const [_yearly, _monthly]), 44);
    expect(yearlySavingsPercent(const [_yearly]), isNull);
  });

  group('auto capture gating', () {
    Future<(PaymentCaptureController, _FakeChannel, SharedPreferences)> build() async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final channel = _FakeChannel();
      final controller = PaymentCaptureController(
        store: CapturedPaymentStore(preferences),
        channel: channel,
        recordTransaction: ({required amount, required type, required categoryId, required accountId, required date, required note}) async => '',
        markBillPaid: (_) async {},
        observeLifecycle: false,
      );
      return (controller, channel, preferences);
    }

    test('while unknown or free, native messages are left untouched', () async {
      final (controller, channel, preferences) = await build();
      await controller.setAutoCapture(null);
      await controller.refresh();
      expect(preferences.getBool('payment_capture.enabled'), isNull);
      await controller.setAutoCapture(false);
      await controller.refresh();
      expect(channel.drains, 0);
      expect(preferences.getBool('payment_capture.enabled'), isFalse);
    });

    test('becoming Pro enables capture and pulls waiting messages', () async {
      final (controller, channel, preferences) = await build();
      await controller.setAutoCapture(true);
      expect(channel.drains, greaterThan(0));
      expect(controller.state.pending.single.amount, 12.5);
      expect(preferences.getBool('payment_capture.enabled'), isTrue);
    });

    test('pasting stays free', () async {
      final (controller, _, _) = await build();
      await controller.setAutoCapture(false);
      expect(await controller.ingest([RawPaymentMessage(text: 'تم خصم 5 د.أ لدى مطعم', receivedAt: DateTime(2026))]), 1);
    });
  });

  Future<void> pump(WidgetTester tester, Widget home, {List<ProPlan> plans = const [], String locale = 'ar', Size size = const Size(360, 740), ThemeMode mode = ThemeMode.light}) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
        proPlansProvider.overrideWith((ref) async => plans),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        locale: Locale(locale),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: home,
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('Pro screen shows store prices, trial and renewal terms', (tester) async {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await pump(tester, const ProScreen(), plans: const [_yearly, _monthly], locale: 'en', mode: mode);
      expect(tester.takeException(), isNull);
      expect(find.text(r'$19.99'), findsOneWidget);
      expect(find.text('Save 44%'), findsOneWidget);
      expect(find.text('Try 7 days free'), findsOneWidget);
      expect(find.textContaining(r'then $19.99 per year'), findsOneWidget);
      await tester.tap(find.text('Monthly plan'));
      await tester.pumpAndSettle();
      expect(find.textContaining(r'then $2.99 per month'), findsOneWidget);
    }
    await pump(tester, const ProScreen(), plans: const [_yearly, _monthly]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pro screen without store products offers a retry, not a dead button', (tester) async {
    await pump(tester, const ProScreen(), locale: 'en');
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Subscribe now'), findsNothing);
  });

  testWidgets('free users see the upsell and a free paste button', (tester) async {
    await pump(tester, const CapturedPaymentsScreen(), locale: 'en');
    expect(tester.takeException(), isNull);
    expect(find.byType(LockedFeatureCard), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Paste a bank message (free)'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Paste a bank message (free)'), findsOneWidget);
  });
}
