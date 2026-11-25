import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/notifications/reminder_service.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart' show reminderServiceProvider;
import 'package:thimmah/features/rent/domain/rent_models.dart';
import 'package:thimmah/l10n/app_localizations.dart';
import 'package:thimmah/features/rent/presentation/rent_contract_screen.dart';
import 'package:thimmah/features/rent/presentation/rent_controller.dart';
import 'package:thimmah/features/rent/presentation/rent_form_screen.dart';
import 'package:thimmah/features/rent/presentation/rent_receipt_screen.dart';
import 'package:thimmah/features/rent/presentation/rent_reminders_screen.dart';
import 'package:thimmah/features/rent/presentation/rent_screen.dart';
import 'package:thimmah/features/rent/presentation/rent_stats_screen.dart';

/// فحص دخاني لشاشات الإيجارات بمقاس هاتف فعلي (390×844 و360×740) بالوضعين
/// — أي تجاوز تخطيط (RenderFlex overflow) يُفشل الاختبار.
void main() {
  late SharedPreferences preferences;

  Future<ProviderContainer> seeded({bool withContracts = true}) async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
      reminderServiceProvider.overrideWithValue(NoopReminderService()),
    ]);
    await container.read(financeControllerProvider.notifier).load();
    await container.read(financeControllerProvider.notifier).addAccount(name: 'البنك العربي', type: AccountType.bank);
    await container.read(rentControllerProvider.notifier).load();
    if (!withContracts) return container;
    final rent = container.read(rentControllerProvider.notifier);
    final now = DateTime.now();
    final landlord = await rent.createContract(role: RentRole.landlord, propertyName: 'شقة عبدون', propertyType: PropertyType.apartment, counterpartyName: 'أحمد الزعبي', monthlyRent: 250, startDate: DateTime(now.year, 1, 1), endDate: DateTime(now.year, 12, 31), dueDay: 1, unit: '4ب', deposit: 250);
    await rent.createContract(role: RentRole.landlord, propertyName: 'محل جبل الحسين التجاري الكبير', propertyType: PropertyType.shop, counterpartyName: 'سامر عودة', monthlyRent: 1100.5, startDate: DateTime(now.year - 1, 6, 1), endDate: DateTime(now.year + 1, 5, 31), dueDay: 20);
    await rent.createContract(role: RentRole.tenant, propertyName: 'بيتي في خلدا', propertyType: PropertyType.house, counterpartyName: 'خالد الرفاعي', monthlyRent: 320, startDate: DateTime(now.year, 1, 1), endDate: DateTime(now.year, 12, 31), dueDay: 1);
    final first = landlord.sortedPayments.first;
    await rent.markPaid(contractId: landlord.id, paymentId: first.id, amount: 250, paidAt: DateTime(now.year, 1, 2), method: RentPaymentMethod.bankTransfer, reference: 'TRX-448120');
    return container;
  }

  Future<void> pump(WidgetTester tester, ProviderContainer container, String location, {Size size = const Size(390, 844), ThemeMode mode = ThemeMode.light}) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: location, routes: [
      GoRoute(path: '/rent', builder: (_, _) => const RentScreen()),
      GoRoute(path: '/rent/new', builder: (_, _) => const RentFormScreen()),
      GoRoute(path: '/rent/stats', builder: (_, _) => const RentStatsScreen()),
      GoRoute(path: '/rent/:id', builder: (_, state) => RentContractScreen(contractId: state.pathParameters['id']!)),
      GoRoute(path: '/rent/:id/reminders', builder: (_, state) => RentRemindersScreen(contractId: state.pathParameters['id']!)),
      GoRoute(path: '/rent/:id/receipt/:pid', builder: (_, state) => RentReceiptScreen(contractId: state.pathParameters['id']!, paymentId: state.pathParameters['pid']!, fresh: true)),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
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

  testWidgets('empty rent page shows the first-run card', (tester) async {
    final container = await seeded(withContracts: false);
    await pump(tester, container, '/rent');
    expect(find.text('ابدأ بإضافة أول إيجار لك'), findsOneWidget);
    await tester.tap(find.text('إضافة إيجار'));
    await tester.pumpAndSettle();
    expect(find.text('من أنت في هذا العقد؟'), findsOneWidget);
    container.dispose();
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final size in const [Size(390, 844), Size(360, 740)]) {
      testWidgets('rent screens render without overflow ($mode, $size)', (tester) async {
        final container = await seeded();
        final contracts = container.read(rentControllerProvider).value!;
        final landlord = contracts.first;
        final tenant = contracts.last;
        final paid = landlord.sortedPayments.first;

        await pump(tester, container, '/rent', size: size, mode: mode);
        expect(find.text('إيجارات هذا الشهر'), findsOneWidget);

        for (final location in ['/rent/${landlord.id}', '/rent/${tenant.id}', '/rent/stats', '/rent/${landlord.id}/reminders', '/rent/${landlord.id}/receipt/${paid.id}', '/rent/new']) {
          await pump(tester, container, location, size: size, mode: mode);
          expect(tester.takeException(), isNull, reason: location);
        }
        container.dispose();
      });
    }
  }
}
