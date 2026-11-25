import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/theme/app_theme.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/spaces/domain/space_models.dart';
import 'package:thimmah/features/spaces/presentation/space_controller.dart';
import 'package:thimmah/features/spaces/presentation/space_entry_screen.dart';
import 'package:thimmah/features/spaces/presentation/space_expense_form_screen.dart';
import 'package:thimmah/features/spaces/presentation/space_flat_screen.dart';
import 'package:thimmah/features/spaces/presentation/space_form_screen.dart';
import 'package:thimmah/features/spaces/presentation/space_pot_screen.dart';
import 'package:thimmah/features/spaces/presentation/space_settle_screen.dart';
import 'package:thimmah/features/spaces/presentation/space_stats_screen.dart';
import 'package:thimmah/features/spaces/presentation/space_summary_screen.dart';
import 'package:thimmah/features/spaces/presentation/spaces_screen.dart';
import 'package:thimmah/l10n/app_localizations.dart';

/// فحص دخاني لشاشات المساحات المشتركة بمقاس هاتف فعلي (390×844 و360×740)
/// بالوضعين — أي تجاوز تخطيط (RenderFlex overflow) يُفشل الاختبار.
void main() {
  Future<ProviderContainer> seeded({bool withSpaces = true}) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
    ]);
    await container.read(financeControllerProvider.notifier).load();
    await container.read(financeControllerProvider.notifier).addAccount(name: 'البنك العربي', type: AccountType.bank);
    await container.read(spaceControllerProvider.notifier).load();
    if (!withSpaces) return container;
    final spaces = container.read(spaceControllerProvider.notifier);
    final trip = await spaces.createSpace(name: 'رحلة العقبة الطويلة الاسم للفحص', kind: SpaceKind.trip, mode: SpaceMode.splitAndSettle, meName: 'أنت', memberNames: ['رامي الزعبي', 'لينا خالد', 'عمر'], guestNames: ['دانة'], startDate: DateTime.now(), endDate: DateTime.now().add(const Duration(days: 4)), budget: 600);
    final me = trip.members.first;
    final rami = trip.members[1];
    await spaces.addExpense(spaceId: trip.id, title: 'عشاء سمك في المطعم الكبير جداً', amount: 85, payers: [ExpensePayer(memberId: me.id, amount: 85)], shares: SpaceController.equalShares(85, trip.activeMembers.map((m) => m.id).toList()), category: ExpenseCategory.food);
    await spaces.addExpense(spaceId: trip.id, title: 'غوص', amount: 120, payers: [ExpensePayer(memberId: rami.id, amount: 120)], shares: SpaceController.equalShares(120, [me.id, rami.id]), category: ExpenseCategory.activities);
    await spaces.createSpace(name: 'شقة الجبيهة', kind: SpaceKind.flat, mode: SpaceMode.splitAndSettle, meName: 'أنت', memberNames: ['خالد', 'يزن']);
    await spaces.createSpace(name: 'مصروف البيت', kind: SpaceKind.family, mode: SpaceMode.sharedPot, meName: 'أنت', memberNames: ['منى']);
    return container;
  }

  Future<void> pump(WidgetTester tester, ProviderContainer container, String location, {Size size = const Size(390, 844), ThemeMode mode = ThemeMode.light}) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: location, routes: [
      GoRoute(path: '/spaces', builder: (_, _) => const SpacesScreen()),
      GoRoute(path: '/spaces/new', builder: (_, _) => const SpaceFormScreen()),
      GoRoute(path: '/spaces/:id', builder: (_, state) => SpaceEntryScreen(spaceId: state.pathParameters['id']!)),
      GoRoute(path: '/spaces/:id/flat', builder: (_, state) => SpaceFlatScreen(spaceId: state.pathParameters['id']!)),
      GoRoute(path: '/spaces/:id/pot', builder: (_, state) => SpacePotScreen(spaceId: state.pathParameters['id']!)),
      GoRoute(path: '/spaces/:id/stats', builder: (_, state) => SpaceStatsScreen(spaceId: state.pathParameters['id']!)),
      GoRoute(path: '/spaces/:id/summary', builder: (_, state) => SpaceSummaryScreen(spaceId: state.pathParameters['id']!)),
      GoRoute(path: '/spaces/:id/settle', builder: (_, state) => SpaceSettleScreen(spaceId: state.pathParameters['id']!)),
      GoRoute(path: '/spaces/:id/expense/new', builder: (_, state) => SpaceExpenseFormScreen(spaceId: state.pathParameters['id']!)),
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

  testWidgets('empty spaces page shows the first-run card', (tester) async {
    final container = await seeded(withSpaces: false);
    await pump(tester, container, '/spaces');
    expect(find.text('ابدأ أول مساحة مشتركة'), findsOneWidget);
    await tester.tap(find.text('مساحة جديدة'));
    await tester.pumpAndSettle();
    expect(find.text('مساحة جديدة'), findsWidgets);
    container.dispose();
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final size in const [Size(390, 844), Size(360, 740)]) {
      testWidgets('space screens render without overflow ($mode, $size)', (tester) async {
        final container = await seeded();
        final spaces = container.read(spaceControllerProvider).value!;
        final trip = spaces.firstWhere((s) => s.kind == SpaceKind.trip);
        final flat = spaces.firstWhere((s) => s.kind == SpaceKind.flat);
        final family = spaces.firstWhere((s) => s.kind == SpaceKind.family);

        await pump(tester, container, '/spaces', size: size, mode: mode);
        expect(find.text('لك في كل المساحات'), findsOneWidget);

        for (final location in ['/spaces/${trip.id}', '/spaces/${trip.id}/stats', '/spaces/${trip.id}/summary', '/spaces/${trip.id}/settle', '/spaces/${trip.id}/expense/new', '/spaces/${flat.id}', '/spaces/${flat.id}/flat', '/spaces/${family.id}', '/spaces/${family.id}/pot', '/spaces/new']) {
          await pump(tester, container, location, size: size, mode: mode);
          expect(tester.takeException(), isNull, reason: location);
        }
        container.dispose();
      });
    }
  }
}
