import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/notifications/reminder_service.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart' show reminderServiceProvider;
import 'package:thimmah/features/rent/domain/rent_models.dart';
import 'package:thimmah/features/rent/presentation/rent_controller.dart';
import 'package:thimmah/features/rent/presentation/rent_contract_screen.dart';
import 'package:thimmah/features/rent/presentation/rent_screen.dart';
import 'package:thimmah/l10n/app_localizations.dart';

/// فحص سريع بالإنجليزي (LTR) — نفس منطق rent_screens_test.dart بس
/// يتأكد إن الترجمة الإنجليزية موجودة وبلا تجاوز تخطيط، لا العربي فقط.
void main() {
  testWidgets('rent screens render in English without overflow', (tester) async {
    Intl.defaultLocale = 'en';
    addTearDown(() => Intl.defaultLocale = 'ar');
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
      reminderServiceProvider.overrideWithValue(NoopReminderService()),
    ]);
    addTearDown(container.dispose);
    await container.read(financeControllerProvider.notifier).load();
    await container.read(financeControllerProvider.notifier).addAccount(name: 'Bank', type: AccountType.bank);
    await container.read(rentControllerProvider.notifier).load();
    final now = DateTime.now();
    final landlord = await container.read(rentControllerProvider.notifier).createContract(
      role: RentRole.landlord,
      propertyName: 'Abdoun apartment',
      propertyType: PropertyType.apartment,
      counterpartyName: 'Ahmad Zoubi',
      monthlyRent: 250,
      startDate: DateTime(now.year, 1, 1),
      endDate: DateTime(now.year, 12, 31),
      dueDay: 1,
    );

    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: '/rent', routes: [
      GoRoute(path: '/rent', builder: (_, _) => const RentScreen()),
      GoRoute(path: '/rent/:id', builder: (_, state) => RentContractScreen(contractId: state.pathParameters['id']!)),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Rent this month'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(landlord.propertyName));
    await tester.pumpAndSettle();
    expect(find.text('Record payment'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
