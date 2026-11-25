import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// `intl` بيصدّر `TextDirection` خاص فيه بيتعارض مع تبع Flutter
// المستعمل تحت بـ`Directionality` — منخفيه، منحتاج `Intl` بس.
import 'package:intl/intl.dart' hide TextDirection;

import 'core/notifications/push_notification_navigation_gate.dart';
import 'core/notifications/push_notification_token_gate.dart';
import 'core/router/app_router.dart';
import 'core/security/app_lock_gate.dart';
import 'core/settings/account_mode.dart';
import 'core/settings/settings_controller.dart';
import 'core/sync/local_data_migration_gate.dart';
import 'core/sync/realtime_sync_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/payment_capture/presentation/payment_capture_controller.dart';
import 'l10n/app_localizations.dart';

class ThimmahApp extends ConsumerWidget {
  const ThimmahApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final settings = ref.watch(settingsControllerProvider);
    final isBusiness = ref.watch(accountModeProvider) == AccountMode.business;
    // بمجرد قراءتها بتتبنى وتضل حية طول عمر التطبيق، وبتدير اشتراك
    // قنوات Realtime لحالها حسب `syncPolicyProvider` — بلا أي استدعاء
    // إضافي من أي شاشة.
    ref.watch(realtimeSyncControllerProvider);
    // بيسحب رسائل الدفع الملتقطة عند الإقلاع وكل ما رجع التطبيق للمقدّمة.
    ref.watch(paymentCaptureControllerProvider.select((state) => state.pending.length));
    // لغة `intl` الافتراضية لازم تتبع لغة الواجهة: `formatMoney`/
    // `formatDate` بـ`app_page.dart` دوال عامة بلا `BuildContext`
    // (مستدعاة 136 مرة، منها كود تصدير PDF/CSV)، فبتقرأ اللغة من هون
    // بدل ما نمرّرها لكل استدعاء.
    Intl.defaultLocale = settings.languageCode;
    return MaterialApp.router(
      title: 'ذمّتي', debugShowCheckedModeBanner: false,
      theme: AppTheme.light, darkTheme: AppTheme.dark, themeMode: settings.themeMode,
      locale: Locale(settings.languageCode), supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        routerConfig: router,
        // الجسر الرسمي لحزم لسا مبنية على package:flutter/material.dart —
        // بيمرّر ThemeData وMaterialLocalizations لنسختها القديمة.
        // مؤقت عن قصد لحد ما تنتقل الحزم الخارجية لـmaterial_ui.
        // ignore: deprecated_member_use
        builder: (context, child) => MaterialUiCompatibilityBridge(child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            final focus = FocusManager.instance.primaryFocus;
            final renderObject = focus?.context?.findRenderObject();
            if (renderObject is! RenderBox || !renderObject.hasSize) return;
            final fieldRect = renderObject.localToGlobal(Offset.zero) & renderObject.size;
            if (!fieldRect.contains(event.position)) focus?.unfocus();
          },
          child: Directionality(
            textDirection: settings.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            // الوضع الفردي مصمَّم لعرض موبايل (~390px) بس — على ويندوز
            // (نافذة مكبّرة بعرض شاشة حاسوب كامل) هذا التخطيط ينكسر
            // (RenderFlex/ListTile overflow). بدل تعديل كل شاشة، منحدّ
            // أقصى عرض للمحتوى كله من هون ومنوسّطه، فكل شاشات الوضع
            // الفردي تشتغل بنفس عرض الموبايل المصمَّمة له دون أي تعديل
            // عليها، وبس تُتوسّط بمساحة فاضية على الجانبين بالشاشات
            // الواسعة.
            //
            // الوضع التجاري مختلف تماماً: شاشاته (منشأة/فواتير/ذمم)
            // مبنية أصلاً لتستفيد من عرض سطح مكتب كامل (جداول، sidebar) —
            // فما منحدّ عرضها هون، AppScaffold هو اللي بيقرر شكل التنقّل
            // (sidebar لا شريط سفلي) حسب نفس هذا العَلَم.
            child: isBusiness
                ? AppLockGate(
                    child: LocalDataMigrationGate(
                      child: PushNotificationTokenGate(
                        child: PushNotificationNavigationGate(child: child ?? const SizedBox.shrink()),
                      ),
                    ),
                  )
                : ColoredBox(
                    color: AppTheme.screenBgOn(Theme.of(context).brightness),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: AppLockGate(
                          child: LocalDataMigrationGate(
                            child: PushNotificationTokenGate(
                              child: PushNotificationNavigationGate(child: child ?? const SizedBox.shrink()),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        )),
    );
  }
}
