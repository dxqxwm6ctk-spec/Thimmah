import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:thimmah/l10n/app_localizations.dart';
import 'package:thimmah/core/entitlement/entitlement_controller.dart';
import 'package:thimmah/core/entitlement/feature_gate.dart';

Widget _wrap(Widget child, {required bool isPro}) => ProviderScope(
      overrides: [isProProvider.overrideWithValue(isPro)],
      child: MaterialApp.router(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        routerConfig: GoRouter(routes: [
          GoRoute(path: '/', builder: (context, state) => Scaffold(body: child)),
          GoRoute(path: '/pro', builder: (context, state) => const Scaffold(body: Text('صفحة الاشتراك'))),
        ]),
      ),
    );

void main() {
  group('FeatureGate widget', () {
    testWidgets('renders the child for a subscriber', (tester) async {
      await tester.pumpWidget(_wrap(
        const FeatureGate(feature: PremiumFeature.pdfExport, child: Text('محتوى محمي')),
        isPro: true,
      ));
      expect(find.text('محتوى محمي'), findsOneWidget);
      expect(find.byType(LockedFeatureCard), findsNothing);
    });

    testWidgets('renders the default LockedFeatureCard for a free user', (tester) async {
      await tester.pumpWidget(_wrap(
        const FeatureGate(feature: PremiumFeature.pdfExport, child: Text('محتوى محمي')),
        isPro: false,
      ));
      expect(find.text('محتوى محمي'), findsNothing);
      expect(find.byType(LockedFeatureCard), findsOneWidget);
      expect(find.text(PremiumFeature.pdfExport.title), findsOneWidget);
    });

    testWidgets('renders a custom locked widget when provided', (tester) async {
      await tester.pumpWidget(_wrap(
        FeatureGate(feature: PremiumFeature.pdfExport, locked: const Text('بديل مخصّص'), child: const Text('محتوى محمي')),
        isPro: false,
      ));
      expect(find.text('بديل مخصّص'), findsOneWidget);
      expect(find.byType(LockedFeatureCard), findsNothing);
    });

    testWidgets('an unimplemented feature stays locked even for a subscriber', (tester) async {
      await tester.pumpWidget(_wrap(
        const FeatureGate(feature: PremiumFeature.advancedFilters, child: Text('محتوى محمي')),
        isPro: true,
      ));
      expect(find.text('محتوى محمي'), findsNothing);
      expect(find.byType(LockedFeatureCard), findsOneWidget);
    });

    testWidgets('tapping the upgrade button on a locked card navigates to /pro', (tester) async {
      await tester.pumpWidget(_wrap(
        const FeatureGate(feature: PremiumFeature.pdfExport, child: Text('محتوى محمي')),
        isPro: false,
      ));
      await tester.tap(find.text('اعرف عن Pro'));
      await tester.pumpAndSettle();
      expect(find.text('صفحة الاشتراك'), findsOneWidget);
    });
  });

  group('LockedFeatureCard compact mode', () {
    testWidgets('compact mode renders as a ListTile and navigates to /pro on tap', (tester) async {
      await tester.pumpWidget(_wrap(
        const LockedFeatureCard(feature: PremiumFeature.csvExport, compact: true),
        isPro: false,
      ));
      expect(find.byType(ListTile), findsOneWidget);
      expect(find.text(PremiumFeature.csvExport.title), findsOneWidget);
      await tester.tap(find.byType(ListTile));
      await tester.pumpAndSettle();
      expect(find.text('صفحة الاشتراك'), findsOneWidget);
    });
  });

  group('requireFeature', () {
    testWidgets('returns true and shows no sheet for a subscriber', (tester) async {
      bool? result;
      await tester.pumpWidget(_wrap(
        Consumer(builder: (context, ref, _) => ElevatedButton(
          onPressed: () async { result = await requireFeature(context, ref, PremiumFeature.pdfExport); },
          child: const Text('تنفيذ'),
        )),
        isPro: true,
      ));
      await tester.tap(find.text('تنفيذ'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.byType(LockedFeatureCard), findsNothing);
    });

    testWidgets('shows a locked-feature sheet for a free user, then resolves to false once dismissed', (tester) async {
      bool? result;
      await tester.pumpWidget(_wrap(
        Consumer(builder: (context, ref, _) => ElevatedButton(
          onPressed: () async { result = await requireFeature(context, ref, PremiumFeature.pdfExport); },
          child: const Text('تنفيذ'),
        )),
        isPro: false,
      ));
      await tester.tap(find.text('تنفيذ'));
      await tester.pumpAndSettle();
      // requireFeature بيضل معلّقاً (result لسا null) لحد ما تنسكّر الورقة —
      // showModalBottomSheet بترجّع مستقبلها بس عند الإغلاق.
      expect(result, isNull);
      expect(find.byType(LockedFeatureCard), findsOneWidget);
      expect(find.text(PremiumFeature.pdfExport.title), findsOneWidget);

      // إغلاق الورقة بلا ترقية — نفس سلوك مستخدم بيقرر يرجع بلا اشتراك.
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('the locked sheet names the specific feature requested', (tester) async {
      await tester.pumpWidget(_wrap(
        Consumer(builder: (context, ref, _) => ElevatedButton(
          onPressed: () => requireFeature(context, ref, PremiumFeature.debtPlanner),
          child: const Text('تنفيذ'),
        )),
        isPro: false,
      ));
      await tester.tap(find.text('تنفيذ'));
      await tester.pumpAndSettle();
      expect(find.text(PremiumFeature.debtPlanner.title), findsOneWidget);
    });
  });
}
