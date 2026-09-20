import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/core/entitlement/entitlement_controller.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/domain/person.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';
import 'package:thimmah/features/people/presentation/person_details_screen.dart';
import 'package:thimmah/features/shared_debt/presentation/shared_debt_controller.dart';
import 'package:thimmah/l10n/app_localizations.dart';

Widget _wrap(GoRouter router) => MaterialApp.router(
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [...AppLocalizations.localizationsDelegates, ...GlobalMaterialLocalizations.delegates],
      routerConfig: router,
    );

/// يثبت إن "شارك هذا الدَّين" (Icons.group_add_outlined) موجود على
/// كل صف دين (مش دفعة) بتفاصيل الشخص، وقابل للنقر بشكل مستقل عن
/// onTap تبع الصف نفسه (اللي بيفتح ورقة الجدولة) — بدل الاعتماد على
/// تحقّق بصري يدوي بإحداثيات adb غير مضمونة.
void main() {
  testWidgets('share icon appears only on debt rows, not payment rows', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final person = Person(
      id: 'p1',
      name: 'محمد',
      initials: 'م',
      colorValue: 0xFFE3ECFF,
      transactions: [
        DebtTransaction(id: 'd1', note: 'دين جديد', amount: 100, date: DateTime(2026, 9, 20), direction: DebtDirection.owedToMe),
        DebtTransaction(id: 'p1t', note: 'دفعة', amount: 10, date: DateTime(2026, 9, 20), direction: DebtDirection.owedToMe, kind: TransactionKind.payment),
      ],
    );
    final repository = LocalPeopleRepository(preferences);
    await repository.savePeople([person]);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        peopleRepositoryProvider.overrideWithValue(repository),
        sharedPreferencesProvider.overrideWithValue(preferences),
        sharedDebtRepositoryProvider.overrideWithValue(null),
        isProProvider.overrideWithValue(true),
      ],
      child: _wrap(GoRouter(routes: [
        GoRoute(path: '/', builder: (context, state) => PersonDetailsScreen(personId: person.id)),
        GoRoute(path: '/pro', builder: (context, state) => const Scaffold(body: Text('صفحة الاشتراك'))),
        GoRoute(path: '/shared-debts/:id', builder: (context, state) => Scaffold(body: Text('shared debt ${state.pathParameters['id']}'))),
      ])),
    ));
    await tester.pumpAndSettle();

    // زر المشاركة موجود مرة وحدة بالضبط — على صف الدين، مش صف الدفعة.
    expect(find.byIcon(Icons.group_add_outlined), findsOneWidget);
  });

  testWidgets('tapping the share icon does not open the schedule sheet (independent hit target)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final person = Person(
      id: 'p1',
      name: 'محمد',
      initials: 'م',
      colorValue: 0xFFE3ECFF,
      transactions: [
        DebtTransaction(id: 'd1', note: 'دين جديد', amount: 100, date: DateTime(2026, 9, 20), direction: DebtDirection.owedToMe),
      ],
    );
    final repository = LocalPeopleRepository(preferences);
    await repository.savePeople([person]);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        peopleRepositoryProvider.overrideWithValue(repository),
        sharedPreferencesProvider.overrideWithValue(preferences),
        sharedDebtRepositoryProvider.overrideWithValue(null),
        isProProvider.overrideWithValue(true),
      ],
      child: _wrap(GoRouter(routes: [
        GoRoute(path: '/', builder: (context, state) => PersonDetailsScreen(personId: person.id)),
        GoRoute(path: '/pro', builder: (context, state) => const Scaffold(body: Text('صفحة الاشتراك'))),
        GoRoute(path: '/shared-debts/:id', builder: (context, state) => Scaffold(body: Text('shared debt ${state.pathParameters['id']}'))),
      ])),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.group_add_outlined));
    await tester.pumpAndSettle();

    // فتح ورقة الجدولة (موعد التسديد) يعني الصف كامل استقبل الضغطة
    // بدل زر المشاركة — هذا الفشل اللي هالاختبار وجد يمنعه.
    expect(find.text('موعد التسديد'), findsNothing);
  });
}
