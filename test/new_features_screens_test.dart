import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/finance/presentation/financial_calendar_screen.dart';
import 'package:thimmah/features/payment_capture/data/payment_capture_channel.dart';
import 'package:thimmah/features/payment_capture/presentation/captured_payments_screen.dart';
import 'package:thimmah/features/payment_capture/presentation/payment_capture_controller.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';
import 'package:thimmah/features/savings_circles/domain/savings_circle.dart';
import 'package:thimmah/features/savings_circles/presentation/savings_circle_controller.dart';
import 'package:thimmah/features/savings_circles/presentation/savings_circle_detail_screen.dart';
import 'package:thimmah/features/savings_circles/presentation/savings_circle_form_screen.dart';
import 'package:thimmah/features/savings_circles/presentation/savings_circle_join_screen.dart';
import 'package:thimmah/features/savings_circles/presentation/savings_circles_screen.dart';
import 'package:thimmah/l10n/app_localizations.dart';

/// فحص دخاني لشاشات التقويم والجمعيات ورسائل الدفع بمقاسَي هاتف وبالوضعين —
/// أي تجاوز تخطيط (overflow) أو استثناء بيُفشل الاختبار.
void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  late String circleId;

  Future<ProviderContainer> seeded() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
      peopleRepositoryProvider.overrideWithValue(LocalPeopleRepository(preferences)),
    ]);
    final finance = container.read(financeControllerProvider.notifier);
    await finance.load();
    await finance.addAccount(name: 'البنك العربي', type: AccountType.bank);
    final accountId = container.read(financeControllerProvider).value!.accounts.single.id;
    final today = DateTime.now();
    for (final (index, note) in ['غداء بمطعم شاورما طويل الاسم جداً للفحص', 'بنزين', 'كارفور', 'نتفلكس', 'صيدلية'].indexed) {
      await finance.addTransaction(amount: 10.0 + index, type: FinanceTransactionType.expense, categoryId: 'Other', accountId: accountId, date: today, note: note);
    }
    await finance.addBill(name: 'كهرباء', amount: 45, dueDate: today.add(const Duration(days: 1)), accountId: accountId);
    circleId = await container.read(savingsCircleControllerProvider.notifier).create(
      name: 'جمعية الشغل الطويلة الاسم للفحص',
      contribution: 100,
      frequency: CircleFrequency.monthly,
      startDate: today,
      members: const [CircleMember(id: 'me', name: 'أنا', isMe: true), CircleMember(id: 'a', name: 'أحمد عبد الرحمن الطويل', phone: '0790000000'), CircleMember(id: 'b', name: 'سارة')],
    );
    await container.read(paymentCaptureControllerProvider.notifier).ingest([
      RawPaymentMessage(text: 'تم خصم 45.000 د.أ من بطاقتك لدى eFAWATEERcom كهرباء', receivedAt: today, sender: 'Arab Bank'),
    ]);
    return container;
  }

  Future<void> pump(WidgetTester tester, ProviderContainer container, String location, Size size, ThemeMode mode, {String locale = 'ar'}) async {
    // نفس ThimmahApp: formatDate/formatMoney بيتبعوا لغة الواجهة عبر Intl.defaultLocale.
    Intl.defaultLocale = locale;
    addTearDown(() => Intl.defaultLocale = 'ar');
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: location, routes: [
      GoRoute(path: '/calendar', builder: (_, _) => const FinancialCalendarScreen()),
      GoRoute(path: '/captures', builder: (_, _) => const CapturedPaymentsScreen()),
      GoRoute(path: '/circles', builder: (_, _) => const SavingsCirclesScreen()),
      GoRoute(path: '/circles/new', builder: (_, _) => const SavingsCircleFormScreen()),
      GoRoute(path: '/circles/join', builder: (_, state) => SavingsCircleJoinScreen(initialCode: state.uri.queryParameters['code'])),
      GoRoute(path: '/circles/:id', builder: (_, state) => SavingsCircleDetailScreen(circleId: state.pathParameters['id']!)),
      GoRoute(path: '/circles/:id/edit', builder: (_, state) => SavingsCircleFormScreen(circleId: state.pathParameters['id']!)),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        locale: Locale(locale),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final size in const [Size(390, 844), Size(360, 740)]) {
      testWidgets('new screens render without overflow ($mode, $size)', (tester) async {
        final container = await tester.runAsync(seeded);
        addTearDown(container!.dispose);
        for (final location in ['/calendar', '/captures', '/circles', '/circles/new', '/circles/$circleId', '/circles/$circleId/edit']) {
          await pump(tester, container, location, size, mode);
          expect(tester.takeException(), isNull, reason: location);
        }
      });
    }
  }

  testWidgets('calendar shows today\'s purchases with their titles', (tester) async {
    final container = await tester.runAsync(seeded);
    addTearDown(container!.dispose);
    await pump(tester, container, '/calendar', const Size(390, 844), ThemeMode.light);
    await tester.scrollUntilVisible(find.text('بنزين'), 200);
    expect(find.text('بنزين'), findsOneWidget);
  });

  testWidgets('captured payment suggests the matching unpaid bill', (tester) async {
    final container = await tester.runAsync(seeded);
    addTearDown(container!.dispose);
    await pump(tester, container, '/captures', const Size(390, 844), ThemeMode.light);
    expect(find.text('تطابق فاتورة: كهرباء'), findsOneWidget);
  });

  testWidgets('new screens render in English without Arabic UI text', (tester) async {
    final container = await tester.runAsync(seeded);
    addTearDown(container!.dispose);
    final arabic = RegExp('[؀-ۿ]');
    // نصوص المستخدم نفسه (أسماء الجمعية والأعضاء ونص الرسالة) ورمز العملة من formatMoney — منتجاهلها.
    const userData = ['د.أ', 'جمعية الشغل', 'أحمد', 'سارة', 'أنا', 'تم خصم', 'كهرباء', 'البنك العربي', 'Arab Bank'];
    for (final (location, expected) in [('/captures', 'Payment messages'), ('/circles', 'Savings circles'), ('/circles/new', 'New circle'), ('/circles/$circleId', 'Rounds'), ('/circles/join', 'Join a circle')]) {
      await pump(tester, container, location, const Size(390, 844), ThemeMode.light, locale: 'en');
      expect(tester.takeException(), isNull, reason: location);
      expect(find.text(expected), findsWidgets, reason: location);
      final leaked = tester.widgetList<Text>(find.byType(Text)).map((text) => text.data ?? text.textSpan?.toPlainText() ?? '').where((value) => arabic.hasMatch(value) && !userData.any(value.contains)).toList();
      expect(leaked, isEmpty, reason: 'Arabic UI text on $location in English');
    }
  });
}
