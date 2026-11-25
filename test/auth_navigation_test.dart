import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/features/splash/presentation/splash_duration.dart';
import 'package:thimmah/app.dart';
import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/onboarding/presentation/onboarding_screen.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';

/// يبني نفس شجرة `ThimmahApp` الحقيقية، بس مع `AuthController` حقيقي
/// (`enabled: false` — بلا لمس Firebase فعلياً) نقدر نتحكّم بحالته
/// يدوياً من الاختبار، بدل ما نضطر نقلّد `AuthController` بالكامل.
///
/// **السبب**: الفحص المطلوب هون هو سلوك `GoRouter.redirect` بـ
/// `app_router.dart` نفسه — إنه ما بينقل المستخدم لـ`/home` إلا لما
/// `authControllerProvider` توصل فعلاً لـ`AuthStatus.authenticated`،
/// وإنه يضل واقف بحالة `loading` بلا أي تنقّل. هذا بالضبط الضمانة اللي
/// بتمنع عطل "بيدخل عالتطبيق قبل ما تكمل عملية تسجيل الدخول" (تسجيل
/// Google/Apple بالذات) اللي وقّعناه لما كانت شاشة الدخول تستدعي
/// `context.go('/home')` يدوياً وتتسابق مع الـredirect التفاعلي.
Future<AuthController> _pumpApp(WidgetTester tester) async {
  // العلم متعلّم مسبقاً — هذا الملف يفحص سلوك redirect لما بعد تسجيل
  // الدخول، لا تدفق أول تشغيل (مغطّى بشكل منفصل بـfresh_install_test.dart
  // أو ما شابه لو أضيف لاحقاً).
  // guest_mode: السيناريو هون ضيف على /home بيفتح شاشة الدخول — بدون
  // العلم، المستخدم غير المسجّل بيتحوّل لـ/auth مباشرة.
  SharedPreferences.setMockInitialValues({onboardingSeenKey: true, 'guest_mode': true});
  final preferences = await SharedPreferences.getInstance();
  final auth = AuthController(false);

  await tester.pumpWidget(ProviderScope(
    overrides: [
      // شاشة البداية بتحجز 3 ثواني بالإنتاج — بصفر هون حتى
      // يوصل الاختبار للمسار الفعلي فوراً.
      splashDurationProvider.overrideWithValue(Duration.zero),
      authControllerProvider.overrideWith((ref) => auth),
      peopleRepositoryProvider.overrideWithValue(LocalPeopleRepository(preferences)),
      financeRepositoryProvider.overrideWithValue(LocalFinanceRepository(preferences)),
      sharedPreferencesProvider.overrideWithValue(preferences),
    ],
    child: const ThimmahApp(),
  ));
  await tester.pumpAndSettle();
  return auth;
}

/// بيرجّع مسار الراوتر الحالي — بيلتقط `BuildContext` طازة من الشجرة
/// الحيّة وقت الاستدعاء، بدل ما نخزّن وحدة قديمة ممكن تصير deactivated
/// بعد `pumpAndSettle` (الشجرة بتنهدم وتتبنى من جديد مع كل redirect).
String _currentPath(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).state.uri.path;

void _goTo(WidgetTester tester, String path) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);

void _pushTo(WidgetTester tester, String path) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(path);

/// كل مرة تظهر فيها الشاشة الرئيسية والمستخدم unauthenticated،
/// `_GuestReminderBanner` بيجدول مؤقّت 5 ثواني (`Timer` بـ
/// dashboard_screen.dart) حتى يخفي نفسه. `flutter_test` بيرفض ينهي أي
/// اختبار وفيه مؤقّت معلّق — فلازم نستهلكه صراحة أول ما نوصل /home
/// وunauthenticated، قبل أي تنقّل لاحق.
Future<void> _drainGuestBannerTimer(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 6));

void main() {
  group('router-driven post-login navigation (no manual context.go race)', () {
    testWidgets('stays on the auth screen while sign-in is in progress (loading)', (tester) async {
      final auth = await _pumpApp(tester);

      // نبدأ بحالة unauthenticated ونروح لشاشة الدخول يدوياً (محاكاة
      // ضغطة "تسجيل الدخول" من الواجهة الرئيسية).
      auth.state = const AuthState(status: AuthStatus.unauthenticated);
      await tester.pumpAndSettle();
      await _drainGuestBannerTimer(tester);

      _goTo(tester, '/auth');
      await tester.pumpAndSettle();
      expect(_currentPath(tester), '/auth');

      // Google/Apple sign-in بيدخل بحالة loading فوراً — الراوتر ما
      // لازم ينقل المستخدم لأي مكان طول ما الحالة هيك، حتى لو
      // authStateChanges تبع Firebase بيطلق أحداث بالخلفية.
      //
      // بنستعمل pump() بدل pumpAndSettle() هون: شاشة الدخول بتعرض
      // CircularProgressIndicator وقت busy، وهاد بيتحرّك بلا توقّف —
      // pumpAndSettle() ما بيقدر "يستقر" أبداً مع أنيميشن دائم.
      auth.state = const AuthState(status: AuthStatus.loading);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_currentPath(tester), '/auth',
          reason: 'ما لازم ينتقل المستخدم لحد ما تخلص عملية تسجيل الدخول فعلياً');
    });

    testWidgets('navigates to /home automatically once authenticated — no manual navigation needed', (tester) async {
      final auth = await _pumpApp(tester);

      auth.state = const AuthState(status: AuthStatus.unauthenticated);
      await tester.pumpAndSettle();
      await _drainGuestBannerTimer(tester);
      _goTo(tester, '/auth');
      await tester.pumpAndSettle();
      expect(_currentPath(tester), '/auth');

      auth.state = const AuthState(status: AuthStatus.loading);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // نفس اللحظة اللي Google/Apple بيرجّعوا فيها المستخدم موثّقاً —
      // بلا أي نداء يدوي لـcontext.go('/home') من الشاشة، الراوتر لحاله
      // لازم ينقل المستخدم.
      auth.state = const AuthState(status: AuthStatus.authenticated);
      await tester.pumpAndSettle();
      expect(_currentPath(tester), '/home',
          reason: 'الراوتر لازم ينقل تلقائياً فور اكتمال تسجيل الدخول، بلا حاجة لنداء يدوي من الشاشة');
    });

    testWidgets('a failed sign-in (back to unauthenticated) does not navigate away from the auth screen', (tester) async {
      final auth = await _pumpApp(tester);

      auth.state = const AuthState(status: AuthStatus.unauthenticated);
      await tester.pumpAndSettle();
      await _drainGuestBannerTimer(tester);
      _goTo(tester, '/auth');
      await tester.pumpAndSettle();

      auth.state = const AuthState(status: AuthStatus.loading);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // فشل تسجيل الدخول (كلمة سر غلط، إلغاء Google/Apple) بيرجّع
      // الحالة unauthenticated — لازم يضل المستخدم بشاشة الدخول.
      auth.state = const AuthState(status: AuthStatus.unauthenticated, error: 'فشل');
      await tester.pumpAndSettle();
      expect(_currentPath(tester), '/auth');
    });

    testWidgets(
      'KNOWN go_router LIMITATION: context.push(\'/auth\') on top of /home defeats the auto-redirect '
      '— this is exactly why every real call site must use context.go(\'/auth\'), never push',
      (tester) async {
        // هذا كان العطل الحقيقي اللي وصلنا عن طريق المستخدم: بانر
        // الضيف بالشاشة الرئيسية والزر بالإعدادات كانا يستعملان
        // context.push('/auth') — فبينضاف /auth فوق /home بمكدّس
        // التنقّل، لا يستبدله. تبيّن إن `redirect` بـgo_router بينعاد
        // تقييمه بس عن طريق `GoRouteInformationParser._redirect` اللي
        // بينربط بتغييرات المسار المُعلَنة (`go`)، مش بمطابقات push
        // الإمبراطورية (`ImperativeRouteMatch`) — فحتى مع
        // `refreshListenable` شغّال صح، الـredirect ما بيطلع المستخدم
        // من شاشة push حتى لو صار authenticated.
        //
        // الإصلاح الفعلي: dashboard_screen.dart وsettings_screen.dart
        // صاروا يستعملوا context.go('/auth') بدل push. هذا الاختبار
        // موجود عمداً ليوثّق ليش push ممنوعة هون — لو رجع حدا يستعملها
        // بالغلط بمكان جديد، هذا الاختبار بيثبت إنه فخ حقيقي.
        final auth = await _pumpApp(tester);
        auth.state = const AuthState(status: AuthStatus.unauthenticated);
        await tester.pumpAndSettle();
        await _drainGuestBannerTimer(tester);
        expect(_currentPath(tester), '/home');

        _pushTo(tester, '/auth');
        await tester.pumpAndSettle();
        expect(_currentPath(tester), '/auth');

        auth.state = const AuthState(status: AuthStatus.authenticated);
        await tester.pumpAndSettle();
        expect(_currentPath(tester), '/auth',
            reason: 'هذا التوثيق للعطل المعروف بـpush — لو صار هذا الفحص /home فجأة، '
                'يعني go_router صلّح السلوك وفينا نشيل هالتحذير وهالتعليق');
      },
    );

    testWidgets('the real app entry points (dashboard banner, settings) use go — confirmed to navigate correctly', (tester) async {
      // نفس السيناريو تماماً، بس بـgo() متل الكود الحقيقي فعلياً — هذا
      // اللي المفروض يشتغل، وبيثبت إن الإصلاح (تحويل push لـgo
      // بdashboard_screen.dart وsettings_screen.dart) كافي وحقيقي.
      final auth = await _pumpApp(tester);
      auth.state = const AuthState(status: AuthStatus.unauthenticated);
      await tester.pumpAndSettle();
      await _drainGuestBannerTimer(tester);
      expect(_currentPath(tester), '/home');

      _goTo(tester, '/auth');
      await tester.pumpAndSettle();
      expect(_currentPath(tester), '/auth');

      auth.state = const AuthState(status: AuthStatus.authenticated);
      await tester.pumpAndSettle();
      expect(_currentPath(tester), '/home',
          reason: 'go() (مو push()) من /home لـ/auth لازم يسمح للـredirect يرجّع لـ/home بعد نجاح تسجيل الدخول');
    });
  });
}
