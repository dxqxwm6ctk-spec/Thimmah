import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/home/presentation/dashboard_screen.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../auth/auth_controller.dart';
import '../../features/people/presentation/person_details_screen.dart';
import '../../features/people/presentation/person_form_screen.dart';
import '../../features/people/presentation/people_screen.dart';
import '../../features/people/presentation/repayment_planner_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/finance/presentation/cash_flow_forecast_screen.dart';
import '../../features/finance/presentation/categories_screen.dart';
import '../../features/finance/presentation/financial_calendar_screen.dart';
import '../../features/finance/presentation/insights_screen.dart';
import '../../features/finance/presentation/money_screen.dart';
import '../../features/finance/presentation/monthly_report_screen.dart';
import '../../features/finance/presentation/plans_screen.dart';
import '../../features/finance/presentation/recurring_transactions_screen.dart';
import '../../features/finance/presentation/templates_screen.dart';
import '../../l10n/app_localizations.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);
  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      if (auth.status == AuthStatus.disabled) {
        return state.uri.path == '/auth' || state.uri.path == '/register'
            ? '/home'
            : null;
      }
      if (auth.status == AuthStatus.loading) return null;
      final isAuthRoute =
          state.uri.path == '/auth' || state.uri.path == '/register';
      if (auth.status == AuthStatus.unauthenticated) return null;
      return isAuthRoute ? '/home' : null;
    },
    routes: [
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const AuthScreen(register: true),
      ),
      ShellRoute(
        builder: (context, state, child) => AppScaffold(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: '/people',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PeopleScreen()),
          ),
          GoRoute(
            path: '/money',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MoneyScreen()),
          ),
          GoRoute(
            path: '/plans',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PlansScreen()),
          ),
          GoRoute(
            path: '/insights',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: InsightsScreen()),
          ),
          GoRoute(
            path: '/people/new',
            builder: (context, state) => const PersonFormScreen(),
          ),
          GoRoute(
            path: '/people/:id/edit',
            builder: (context, state) =>
                PersonFormScreen(personId: state.pathParameters['id']),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsScreen()),
          ),
          GoRoute(
            path: '/calendar',
            builder: (context, state) => const FinancialCalendarScreen(),
          ),
          GoRoute(
            path: '/categories',
            builder: (context, state) => const CategoriesScreen(),
          ),
          GoRoute(
            path: '/templates',
            builder: (context, state) => const TemplatesScreen(),
          ),
          GoRoute(
            path: '/recurring',
            builder: (context, state) => const RecurringTransactionsScreen(),
          ),
          GoRoute(
            path: '/forecast',
            builder: (context, state) => const CashFlowForecastScreen(),
          ),
          GoRoute(
            path: '/repayment-plan',
            builder: (context, state) => const RepaymentPlannerScreen(),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const MonthlyReportScreen(),
          ),
          GoRoute(
            path: '/people/:id',
            builder: (context, state) =>
                PersonDetailsScreen(personId: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
});

class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key, required this.child});
  final Widget child;

  static const _paths = ['/home', '/money', '/plans', '/insights', '/settings'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = GoRouterState.of(context).uri.path;
    final selectedIndex = _paths.indexWhere((path) => location == path);
    return Scaffold(
      body: SafeArea(child: child),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/people/new'),
        backgroundColor: const Color(0xFF172C65),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
        onDestinationSelected: (index) => context.go(_paths[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view_rounded),
            label: l10n.homeSubtitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            label: 'المال',
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_note_outlined),
            label: 'الخطط',
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_rounded),
            label: l10n.statistics,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            label: l10n.settings,
          ),
        ],
      ),
    );
  }
}
