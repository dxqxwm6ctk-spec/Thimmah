import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ads/app_banner_ad.dart';
import '../theme/app_theme.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/account_type_screen.dart';
import '../auth/auth_controller.dart';
import '../../features/people/presentation/person_details_screen.dart';
import '../../features/people/presentation/person_form_screen.dart';
import '../../features/people/presentation/people_screen.dart';
import '../../features/people/presentation/repayment_planner_screen.dart';
import '../../features/pro/presentation/pro_screen.dart';
import '../../features/settings/presentation/audit_history_screen.dart';
import '../../features/settings/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/finance/presentation/cash_flow_forecast_screen.dart';
import '../../features/finance/presentation/categories_screen.dart';
import '../../features/finance/presentation/financial_calendar_screen.dart';
import '../../features/finance/presentation/insights_screen.dart';
import '../../features/finance/presentation/money_screen.dart';
import '../../features/finance/presentation/monthly_report_screen.dart';
import '../../features/finance/presentation/plans_screen.dart';
import '../../features/finance/presentation/reconciliation_screen.dart';
import '../../features/finance/presentation/recurring_transactions_screen.dart';
import '../../features/finance/presentation/templates_screen.dart';
import '../../features/receipts/presentation/receipt_archive_screen.dart';
import '../../features/payment_capture/presentation/captured_payments_screen.dart';
import '../../features/payment_capture/presentation/shortcuts_setup_guide_screen.dart';
import '../../features/savings_circles/presentation/savings_circle_detail_screen.dart';
import '../../features/finance/presentation/subscriptions_screen.dart';
import '../../features/goals/presentation/goal_detail_screen.dart';
import '../../features/installments/presentation/installment_detail_screen.dart';
import '../../features/installments/presentation/installment_form_screen.dart';
import '../../features/installments/presentation/installments_screen.dart';
import '../../features/savings_circles/presentation/savings_circle_form_screen.dart';
import '../../features/savings_circles/presentation/savings_circle_join_screen.dart';
import '../../features/savings_circles/presentation/savings_circles_screen.dart';
import '../../features/receipts/presentation/receipt_capture_screen.dart';
import '../../features/receipts/presentation/transaction_detail_screen.dart';
import '../../features/business/presentation/aging_report_screen.dart';
import '../../features/business/presentation/company_profile_form_screen.dart';
import '../../features/business/presentation/customer_detail_screen.dart';
import '../../features/business/presentation/customer_form_screen.dart';
import '../../features/business/presentation/customers_screen.dart';
import '../../features/business/presentation/invoices_screen.dart';
import '../../features/business/presentation/team_invite_screen.dart';
import '../../features/rent/domain/rent_models.dart';
import '../../features/rent/presentation/rent_contract_screen.dart';
import '../../features/rent/presentation/rent_deposit_screen.dart';
import '../../features/rent/presentation/rent_form_screen.dart';
import '../../features/rent/presentation/rent_invite_screen.dart';
import '../../features/rent/presentation/rent_receipt_screen.dart';
import '../../features/rent/presentation/rent_reminders_screen.dart';
import '../../features/rent/presentation/rent_renewal_screen.dart';
import '../../features/rent/presentation/rent_requests_screen.dart';
import '../../features/rent/presentation/rent_screen.dart';
import '../../features/rent/presentation/rent_shared_redirect_screen.dart';
import '../../features/rent/presentation/rent_sharing_screen.dart';
import '../../features/rent/presentation/rent_stats_screen.dart';
import '../../features/spaces/domain/space_models.dart';
import '../../features/spaces/presentation/space_archived_screen.dart';
import '../../features/spaces/presentation/space_edit_screen.dart';
import '../../features/spaces/presentation/space_entry_screen.dart';
import '../../features/spaces/presentation/space_expense_detail_screen.dart';
import '../../features/spaces/presentation/space_expense_form_screen.dart';
import '../../features/spaces/presentation/space_flat_screen.dart';
import '../../features/spaces/presentation/space_form_screen.dart';
import '../../features/spaces/presentation/space_home_screen.dart';
import '../../features/spaces/presentation/space_invite_screen.dart';
import '../../features/spaces/presentation/space_payers_screen.dart';
import '../../features/spaces/presentation/space_pot_screen.dart';
import '../../features/spaces/presentation/space_receipt_split_screen.dart';
import '../../features/spaces/presentation/space_settings_screen.dart';
import '../../features/spaces/presentation/space_settle_screen.dart';
import '../../features/spaces/presentation/space_shared_redirect_screen.dart';
import '../../features/spaces/presentation/space_stats_screen.dart';
import '../../features/spaces/presentation/space_summary_screen.dart';
import '../../features/spaces/presentation/spaces_screen.dart';
import '../../features/shared_debt/presentation/shared_debt_details_screen.dart';
import '../../features/shared_debt/presentation/shared_debt_notifications_screen.dart';
import '../../features/shared_debt/presentation/shared_debts_screen.dart';
import '../../features/splash/presentation/splash_duration.dart';
import '../../features/splash/presentation/thimmah_splash_screen.dart';
import '../../l10n/app_localizations.dart';
import '../settings/account_mode.dart';
import 'home_route_screen.dart';

/// يجسّر تغييرات `authControllerProvider` لـ`GoRouter.refreshListenable`
/// بلا ما يعيد بناء `GoRouter` نفسه.
///
/// **العطل اللي هاد بيصلّحه**: `appRouterProvider` كان `Provider<GoRouter>`
/// بيسوي `ref.watch(authControllerProvider)` مباشرة — يعني أي تغيير
/// بحالة تسجيل الدخول (حتى `loading` بمنتصف عملية Google/Apple) كان
/// بيولّد كائن `GoRouter` **جديد بالكامل**، وبما إنه `initialLocation:
/// '/home'`، الراوتر الجديد كان بيبلش من `/home` فوراً — بغض النظر
/// وين كان المستخدم واقف (شاشة الدخول) وبغض النظر عن منطق `redirect`
/// نفسه. هيك كان المستخدم "بيدخل عالتطبيق قبل ما تكمل عملية التسجيل"
/// فعلياً — مو مشكلة بمنطق `redirect`، مشكلة إنه كان بينبني راوتر
/// جديد بمنتصف العملية.
///
/// الحل: `GoRouter` واحد يتبنى مرة وحدة، و`redirect` بيقرأ الحالة
/// الحيّة وقت كل استدعاء (`ref.read`، لا قيمة ملتقطة)، و`refreshListenable`
/// بيخلي `GoRouter` يعيد تقييم `redirect` لحاله مع كل تغيير — بلا ما
/// يفقد مكان المستخدم الحالي بالشجرة.
class _AuthRouterRefresh extends ChangeNotifier {
  _AuthRouterRefresh(this._ref) {
    _authSubscription = _ref.listen<AuthState>(authControllerProvider, (_, _) => notifyListeners());
    // نفس المبدأ لعلم "شاف شاشة الترحيب": بلا هالاشتراك، تحديث
    // hasSeenOnboardingProvider بـonboarding_screen.dart._finish ما كان
    // رح يوصل لـredirect إلا بتنقّل تاني صدفة يشغّله — يعني ضغطة "لنبدأ"
    // كانت بتحفظ العلم بس تضل واقفة بمكانها لحد ما شي تاني يشغّل الراوتر.
    _onboardingSubscription = _ref.listen<bool>(hasSeenOnboardingProvider, (_, _) => notifyListeners());
    _guestSubscription = _ref.listen<bool>(guestModeProvider, (_, _) => notifyListeners());
  }
  final Ref _ref;
  late final ProviderSubscription<AuthState> _authSubscription;
  late final ProviderSubscription<bool> _onboardingSubscription;
  late final ProviderSubscription<bool> _guestSubscription;

  @override
  void dispose() {
    _authSubscription.close();
    _onboardingSubscription.close();
    _guestSubscription.close();
    super.dispose();
  }
}

class _KeyboardDismissNavigationObserver extends NavigatorObserver {
  void _dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _dismissKeyboard();
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _dismissKeyboard();
    super.didPop(route, previousRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _dismissKeyboard();
    super.didRemove(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _dismissKeyboard();
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    observers: [_KeyboardDismissNavigationObserver()],
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.uri.path;
      // شاشة البداية المتحركة: تضبط توقيتها وانتقالها بنفسها
      // (`ThimmahSplashScreen.onFinished`) وبعدين بتروح لـ`/home` يدوياً،
      // فمن هون منسيبها تماماً برة كل منطق الـredirect تحت — أي محاولة
      // رجوع (`context.go('/splash')`) ما رح تصير من أي مكان بالتطبيق
      // أصلاً، فما فيه خطر ظهورها مرتين.
      if (path == '/splash') return null;

      // أول تشغيل فقط: شاشة الترحيب قبل أي شي تاني، بما فيها شاشة
      // الدخول. بعد ما يضغط المستخدم "لنبدأ" بينحفظ العلم محلياً
      // (onboarding_screen.dart) وما ترجع تظهر.
      //
      // **مستخدم onboarded مسبقاً (العلم true) ما بيشوف أي شي جديد
      // هون إطلاقاً** — بيبقى وضعه الافتراضي فردياً (accountModeProvider
      // بيرجّع individual لو ما انكتب مفتاحه أصلاً) ويقدر يبدّل لاحقاً
      // من الإعدادات. هذا بالضبط شرط "عدم تعطيل onboarding الحالي".
      final seenOnboarding = ref.read(hasSeenOnboardingProvider);
      if (!seenOnboarding) {
        // خطوة 1 من 3: اختيار نوع الحساب — قبل أي شي، حتى قبل شاشات
        // الترحيب الثلاث الأصلية. الاختيار نفسه بيحفظ accountModeProvider
        // ويكمّل التنقّل يدوياً (account_type_screen.dart)، فهون بس
        // منضمن ما حدا يتخطاها بتنقّل مباشر لمسار تاني.
        const businessOnboardingPaths = {'/onboarding/account-type', '/onboarding/company-profile', '/onboarding/team-invite'};
        if (businessOnboardingPaths.contains(path)) return null;
        return path == '/onboarding' ? null : '/onboarding/account-type';
      }
      if (path == '/onboarding' || path.startsWith('/onboarding/')) return '/auth';

      final auth = ref.read(authControllerProvider);
      final isGuest = ref.read(guestModeProvider);
      final isAuthRoute = path == '/auth';
      if (auth.status == AuthStatus.disabled) return isAuthRoute ? '/home' : null;
      if (auth.status == AuthStatus.loading) return null;
      if (auth.status == AuthStatus.authenticated) return isAuthRoute ? '/home' : null;
      // غير مسجّل: الضيف بيتنقّل بحرية، **بما فيها /auth** — أزرار «تسجيل
      // الدخول»/«إنشاء حساب» بالإعدادات وبانر الضيف بتعمل go('/auth').
      // قبل هيك كان الضيف يرجع لـ/home فوراً وما يقدر يسجّل دخول أبداً.
      if (isGuest) return null;
      return isAuthRoute ? null : '/auth';
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => NoTransitionPage(
          // `onFinished` بيروح لـ`/home` دايماً — منطق الـredirect فوق
          // (onboarding/auth/company profile...) هو اللي بيقرر الوجهة
          // الفعلية النهائية أول ما GoRouter يعيد تقييم `/home`، تماماً
          // متل أي تنقّل عادي تاني بالتطبيق. `context.go` لا `context.push`
          // حتى ما تضل `/splash` بمكدّس التنقّل ويرجعلها زر الرجوع.
          child: ThimmahSplashScreen(
            minDuration: ref.read(splashDurationProvider),
            onFinished: () => context.go('/home'),
          ),
        ),
      ),
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: '/onboarding/account-type', builder: (context, state) => const AccountTypeScreen()),
      GoRoute(path: '/onboarding/company-profile', builder: (context, state) => const CompanyProfileFormScreen(fromOnboarding: true)),
      GoRoute(path: '/onboarding/team-invite', builder: (context, state) => const TeamInviteScreen()),
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      ShellRoute(
        builder: (context, state, child) => AppScaffold(child: child),
        observers: [_KeyboardDismissNavigationObserver()],
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeRouteScreen()),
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
          // ── وضع المنشأة: شاشات "الذمم"/"الفواتير" اللي بتستبدل تبويبَي
          // الناس/الخطط بالتنقّل السفلي (شوف AppScaffold تحت) — مسارات
          // مستقلة تماماً عن /people و/plans، ما بتلمس بياناتهم إطلاقاً.
          GoRoute(
            path: '/business/customers',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CustomersScreen()),
          ),
          GoRoute(
            path: '/business/invoices',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: InvoicesScreen()),
          ),
          GoRoute(
            path: '/business/customers/new',
            builder: (context, state) => const CustomerFormScreen(),
          ),
          GoRoute(
            path: '/business/customers/:id',
            builder: (context, state) =>
                CustomerDetailScreen(customerId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/business/aging-report',
            builder: (context, state) => const AgingReportScreen(),
          ),
          GoRoute(
            path: '/business/company-profile',
            builder: (context, state) => const CompanyProfileFormScreen(),
          ),
          GoRoute(
            path: '/business/team',
            builder: (context, state) => const TeamInviteScreen(fromOnboarding: false),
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
            path: '/audit-history',
            builder: (context, state) => const AuditHistoryScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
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
            path: '/reconcile',
            builder: (context, state) => ReconciliationScreen(accountId: state.uri.queryParameters['accountId']),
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
          // ── الإيجارات: صفحة ثانوية تُفتح من رقاقة «الإيجارات» بتبويب
          // المال (لا تبويب جديد بالشريط السفلي). المسارات الثابتة قبل
          // `/rent/:id` حتى ما يلتقطها المعامل.
          GoRoute(
            path: '/subscriptions',
            builder: (context, state) => const SubscriptionsScreen(),
          ),
          GoRoute(
            path: '/goals/:id',
            builder: (context, state) => GoalDetailScreen(goalId: state.pathParameters['id']!),
          ),
          // ── الأقساط — المسارات الثابتة قبل `/installments/:id`.
          GoRoute(
            path: '/installments',
            builder: (context, state) => const InstallmentsScreen(),
          ),
          GoRoute(
            path: '/installments/new',
            builder: (context, state) => const InstallmentFormScreen(),
          ),
          GoRoute(
            path: '/installments/:id',
            builder: (context, state) => InstallmentDetailScreen(installmentId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/installments/:id/edit',
            builder: (context, state) => InstallmentFormScreen(installmentId: state.pathParameters['id']!),
          ),
          // ── الجمعيات — المسارات الثابتة قبل `/circles/:id`.
          GoRoute(
            path: '/circles',
            builder: (context, state) => const SavingsCirclesScreen(),
          ),
          GoRoute(
            path: '/circles/new',
            builder: (context, state) => const SavingsCircleFormScreen(),
          ),
          // رابط الدعوة: thimmah://app/circles/join?code=XXXXXX
          GoRoute(
            path: '/circles/join',
            builder: (context, state) => SavingsCircleJoinScreen(initialCode: state.uri.queryParameters['code']),
          ),
          GoRoute(
            path: '/circles/:id',
            builder: (context, state) => SavingsCircleDetailScreen(circleId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/circles/:id/edit',
            builder: (context, state) => SavingsCircleFormScreen(circleId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/rent',
            builder: (context, state) => const RentScreen(),
          ),
          GoRoute(
            path: '/rent/new',
            builder: (context, state) => RentFormScreen(role: state.uri.queryParameters['role'] == 'tenant' ? RentRole.tenant : RentRole.landlord),
          ),
          GoRoute(
            path: '/rent/stats',
            builder: (context, state) => const RentStatsScreen(),
          ),
          GoRoute(
            path: '/rent/invite',
            builder: (context, state) => RentInviteScreen(initialCode: state.uri.queryParameters['code']),
          ),
          // هدف إشعارات push للعقد المشترك — يترجم معرّف الخادم للعقد المحلي.
          GoRoute(
            path: '/rent/shared/:sharedId',
            builder: (context, state) => RentSharedRedirectScreen(sharedContractId: state.pathParameters['sharedId']!, to: state.uri.queryParameters['to'], requestId: state.uri.queryParameters['request']),
          ),
          GoRoute(
            path: '/rent/:id',
            builder: (context, state) => RentContractScreen(contractId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/rent/:id/edit',
            builder: (context, state) => RentFormScreen(contractId: state.pathParameters['id']),
          ),
          GoRoute(
            path: '/rent/:id/reminders',
            builder: (context, state) => RentRemindersScreen(contractId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/rent/:id/requests',
            builder: (context, state) => RentRequestsScreen(contractId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/rent/:id/sharing',
            builder: (context, state) => RentSharingScreen(contractId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/rent/:id/renewal/:requestId',
            builder: (context, state) => RentRenewalScreen(contractId: state.pathParameters['id']!, requestId: state.pathParameters['requestId']!, answeringRequestId: state.uri.queryParameters['answering']),
          ),
          GoRoute(
            path: '/rent/:id/deposit/:requestId',
            builder: (context, state) => RentDepositScreen(contractId: state.pathParameters['id']!, requestId: state.pathParameters['requestId']!),
          ),
          GoRoute(
            path: '/rent/:id/receipt/:paymentId',
            builder: (context, state) => RentReceiptScreen(contractId: state.pathParameters['id']!, paymentId: state.pathParameters['paymentId']!, fresh: state.uri.queryParameters['fresh'] == '1'),
          ),
          // ── المساحات المشتركة: صفحة ثانوية من رقاقة «المساحات» بتبويب
          // المال، نفس نمط الإيجارات — المسارات الثابتة قبل `/spaces/:id`.
          GoRoute(
            path: '/spaces',
            builder: (context, state) => const SpacesScreen(),
          ),
          GoRoute(
            path: '/spaces/new',
            builder: (context, state) => const SpaceFormScreen(),
          ),
          GoRoute(
            path: '/spaces/invite',
            builder: (context, state) => const SpaceInviteScreen(),
          ),
          GoRoute(
            path: '/spaces/archived',
            builder: (context, state) => const SpaceArchivedScreen(),
          ),
          // هدف إشعارات push للمساحة المشتركة — يترجم معرّف الخادم للمساحة المحلية.
          GoRoute(
            path: '/spaces/shared/:sharedId',
            builder: (context, state) => SpaceSharedRedirectScreen(sharedSpaceId: state.pathParameters['sharedId']!),
          ),
          GoRoute(
            path: '/spaces/:id',
            builder: (context, state) => SpaceEntryScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/details',
            builder: (context, state) => SpaceHomeScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/flat',
            builder: (context, state) => SpaceFlatScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/pot',
            builder: (context, state) => SpacePotScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/edit',
            builder: (context, state) => SpaceEditScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/settings',
            builder: (context, state) => SpaceSettingsScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/stats',
            builder: (context, state) => SpaceStatsScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/summary',
            builder: (context, state) => SpaceSummaryScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/settle',
            builder: (context, state) => SpaceSettleScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/expense/new',
            builder: (context, state) => SpaceExpenseFormScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/expense/receipt',
            builder: (context, state) => SpaceReceiptSplitScreen(spaceId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/spaces/:id/expense/payers',
            builder: (context, state) {
              final extra = state.extra as Map<String, dynamic>?;
              return SpacePayersScreen(
                spaceId: state.pathParameters['id']!,
                total: (extra?['total'] as num?)?.toDouble() ?? 0,
                initialSinglePayerId: extra?['singlePayerId'] as String?,
                initialMultiPayers: extra?['multiPayers'] as List<ExpensePayer>?,
              );
            },
          ),
          GoRoute(
            path: '/spaces/:id/expense/:expenseId',
            builder: (context, state) => SpaceExpenseDetailScreen(spaceId: state.pathParameters['id']!, expenseId: state.pathParameters['expenseId']!),
          ),
          GoRoute(
            path: '/shared-debts',
            builder: (context, state) => const SharedDebtsScreen(),
          ),
          GoRoute(
            path: '/shared-debts/:id',
            builder: (context, state) =>
                SharedDebtDetailsScreen(sharedDebtId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const SharedDebtNotificationsScreen(),
          ),
          GoRoute(
            path: '/money/:id',
            builder: (context, state) =>
                TransactionDetailScreen(transactionId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/receipts/capture',
        builder: (context, state) => const ReceiptCaptureScreen(),
      ),
      GoRoute(
        path: '/receipts/archive',
        builder: (context, state) => const ReceiptArchiveScreen(),
      ),
      // صندوق «رسائل الدفع» — كمان هدف إشعار الالتقاط على Android
      // (thimmah://app/captures).
      GoRoute(
        path: '/captures',
        builder: (context, state) => const CapturedPaymentsScreen(),
      ),
      // دليل إعداد أتمتة «الاختصارات» على iPhone (?flow=applePay لدليل Apple Pay).
      GoRoute(
        path: '/captures/setup-guide',
        builder: (context, state) => ShortcutsSetupGuideScreen(
          initialFlow: state.uri.queryParameters['flow'] == 'applePay' ? ShortcutsGuideFlow.applePay : ShortcutsGuideFlow.messages,
        ),
      ),
      GoRoute(
        path: '/pro',
        builder: (context, state) => const ProScreen(),
      ),
    ],
  );
});

class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key, required this.child});
  final Widget child;

  static const _individualPaths = ['/home', '/people', '/money', '/plans', '/settings'];

  /// نفس مواقع التنقّل الخمسة، بس بمسارَي "الذمم"/"الفواتير" الجديدين
  /// محل "الناس"/"الخطط" بالوضع التجاري — Home وMoney وSettings بلا
  /// أي تغيير (الطلب صراحة ما يشترط شاشات مخصّصة لهم).
  ///
  /// **الإحصائيات (`/insights`) طلعت من التنقّل السفلي**: مكانها صار
  /// أيقونة برأس شاشة الرئيسية (شوف `dashboard_screen.dart` —
  /// `_privacyToggle` وجنبها أيقونة `insights_outlined`)، والمكان
  /// الخامس صار للإعدادات بدلها.
  static const _businessPaths = ['/home', '/business/customers', '/money', '/business/invoices', '/settings'];

  /// الـFAB يظهر بس بالتبويبات اللي فيها إجراء "إضافة" أساسي واحد
  /// وواضح (عميل جديد بالوضع التجاري). Money وPlans/Invoices عندهم
  /// أكتر من نوع إضافة أو أزرار إضافة inline خاصة بيهم — FAB عام
  /// بينفعش يحدد أيّها بلا التباس. Insights ماله أي إجراء إنشاء
  /// أصلاً. صفحة الرئيسية بالوضع التجاري (`CompanyHomeScreen`) عندها
  /// FAB خاص فيها ("فاتورة جديدة")، فهون منستثنيها حتى ما يصير فيه
  /// FAB مكرّر فوق فاتورة.
  ///
  /// **`/people` مستثناة عمداً**: `PeopleScreen` عندها `Scaffold`
  /// وFAB خاصّين فيها (زر "شخص +" الممتد بأسفل الشاشة) — لو ضفناها
  /// هون بيطلع فوقه زر دائري تاني بنفس الوظيفة (عطل حقيقي انلقط
  /// بالتطبيق: زرّين متلاصقين بأسفل شاشة الأشخاص).
  static const _fabPaths = {'/home', '/business/customers'};

  /// شاشات القوائم بس. الرئيسية والإعدادات بلا إعلانات، وكذلك أي شاشة
  /// إدخال أو تفاصيل.
  static const _adPaths = {'/people', '/money', '/plans'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final location = GoRouterState.of(context).uri.path;
    final isBusiness = ref.watch(accountModeProvider) == AccountMode.business;
    final paths = isBusiness ? _businessPaths : _individualPaths;
    final selectedIndex = paths.indexWhere((path) => location == path);
    final safeIndex = selectedIndex < 0 ? 0 : selectedIndex;
    // FAB "الذمم" بالوضع التجاري بيفتح نموذج عميل جديد، والرئيسية
    // التجارية عندها FAB خاص فيها ("فاتورة جديدة") — فما منكرّره هون.
    final showFab = _fabPaths.contains(location) && location != '/home';
    final brightness = Theme.of(context).brightness;
    final destinations = _destinations(l10n, isBusiness);
    final fab = showFab
        ? FloatingActionButton(
            onPressed: () => context.push(isBusiness && location == '/business/customers' ? '/business/customers/new' : '/people/new'),
            backgroundColor: AppTheme.brassOn(brightness),
            foregroundColor: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
            shape: const StadiumBorder(),
            child: const Icon(Icons.person_add_alt_1_rounded, size: 26),
          )
        : null;

    // الوضع التجاري: تخطيط سطح مكتب حقيقي — sidebar ثابت جانبي بدل
    // شريط سفلي، والمحتوى بالعرض الكامل المتبقي (بلا تحديد أقصى عرض
    // من `app.dart`، شوف تعليقها). موجود بأي منصّة طالما الوضع تجاري
    // (شوف قرار المستخدم بالمحادثة) — لا حسب المنصّة أو عرض النافذة.
    if (isBusiness) {
      return Scaffold(
        body: SafeArea(
          child: Row(children: [
            NavigationRail(
              selectedIndex: safeIndex,
              onDestinationSelected: (index) => context.go(paths[index]),
              labelType: NavigationRailLabelType.all,
              backgroundColor: AppTheme.cardBgOn(brightness),
              leading: fab == null ? null : Padding(padding: const EdgeInsets.only(bottom: 12), child: fab),
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(icon: destination.icon, selectedIcon: destination.selectedIcon!, label: Text(destination.label)),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ]),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(child: child),
      floatingActionButton: fab,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        if (_adPaths.contains(location)) const AppBannerAd(),
        NavigationBar(
          selectedIndex: safeIndex,
          onDestinationSelected: (index) => context.go(paths[index]),
          destinations: destinations,
        ),
      ]),
    );
  }

  List<NavigationDestination> _destinations(AppLocalizations l10n, bool isBusiness) => [
        NavigationDestination(
          icon: const Icon(Icons.grid_view_outlined),
          selectedIcon: const Icon(Icons.grid_view_rounded),
          label: l10n.homeSubtitle,
        ),
        NavigationDestination(
          icon: Icon(isBusiness ? Icons.groups_outlined : Icons.people_alt_outlined),
          selectedIcon: Icon(isBusiness ? Icons.groups_rounded : Icons.people_alt_rounded),
          label: isBusiness ? 'الذمم' : l10n.people,
        ),
        NavigationDestination(
          icon: const Icon(Icons.account_balance_wallet_outlined),
          selectedIcon: const Icon(Icons.account_balance_wallet_rounded),
          label: l10n.money,
        ),
        NavigationDestination(
          icon: Icon(isBusiness ? Icons.receipt_long_outlined : Icons.event_note_outlined),
          selectedIcon: Icon(isBusiness ? Icons.receipt_long_rounded : Icons.event_note_rounded),
          label: isBusiness ? 'الفواتير' : l10n.plans,
        ),
        NavigationDestination(
          icon: const Icon(Icons.settings_outlined),
          selectedIcon: const Icon(Icons.settings_rounded),
          label: l10n.settings,
        ),
      ];
}
