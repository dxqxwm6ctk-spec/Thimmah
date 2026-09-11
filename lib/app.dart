import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/settings/settings_controller.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

class ThimmahApp extends ConsumerWidget {
  const ThimmahApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final settings = ref.watch(settingsControllerProvider);
    return MaterialApp.router(
      title: 'ذمّتي', debugShowCheckedModeBanner: false,
      theme: AppTheme.light, darkTheme: AppTheme.dark, themeMode: settings.themeMode,
      locale: Locale(settings.languageCode), supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [...AppLocalizations.localizationsDelegates, ...GlobalMaterialLocalizations.delegates],
        routerConfig: router,
        builder: (context, child) => Directionality(textDirection: settings.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr, child: child ?? const SizedBox.shrink()),
    );
  }
}