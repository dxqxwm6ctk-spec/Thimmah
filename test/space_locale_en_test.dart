import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/spaces/domain/space_models.dart';
import 'package:thimmah/features/spaces/presentation/space_controller.dart';
import 'package:thimmah/features/spaces/presentation/space_entry_screen.dart';
import 'package:thimmah/features/spaces/presentation/spaces_screen.dart';
import 'package:thimmah/l10n/app_localizations.dart';

/// فحص سريع بالإنجليزي (LTR) — نفس منطق space_screens_test.dart بس
/// يتأكد إن الترجمة الإنجليزية موجودة وبلا تجاوز تخطيط، لا العربي فقط.
void main() {
  testWidgets('space screens render in English without overflow', (tester) async {
    Intl.defaultLocale = 'en';
    addTearDown(() => Intl.defaultLocale = 'ar');
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
    ]);
    addTearDown(container.dispose);
    await container.read(financeControllerProvider.notifier).load();
    await container.read(financeControllerProvider.notifier).addAccount(name: 'Bank', type: AccountType.bank);
    await container.read(spaceControllerProvider.notifier).load();
    final spaces = container.read(spaceControllerProvider.notifier);
    final trip = await spaces.createSpace(name: 'Aqaba trip', kind: SpaceKind.trip, mode: SpaceMode.splitAndSettle, meName: 'You', memberNames: ['Rami Zoubi', 'Lina Khaled'], startDate: DateTime.now(), endDate: DateTime.now().add(const Duration(days: 4)), budget: 600);
    final me = trip.members.first;
    await spaces.addExpense(spaceId: trip.id, title: 'Dinner', amount: 90, payers: [ExpensePayer(memberId: me.id, amount: 90)], shares: SpaceController.equalShares(90, trip.activeMembers.map((m) => m.id).toList()), category: ExpenseCategory.food);

    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: '/spaces', routes: [
      GoRoute(path: '/spaces', builder: (_, _) => const SpacesScreen()),
      GoRoute(path: '/spaces/:id', builder: (_, state) => SpaceEntryScreen(spaceId: state.pathParameters['id']!)),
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
    expect(find.text('Owed to you across all spaces'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(trip.name));
    await tester.pumpAndSettle();
    expect(find.text('Settle up'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
