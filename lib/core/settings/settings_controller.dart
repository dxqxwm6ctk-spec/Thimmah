import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ThemeChoice { system, light, dark }

class SettingsState {
  const SettingsState({this.themeChoice = ThemeChoice.system, this.hideAmounts = false, this.languageCode = 'ar', this.biometricLockEnabled = false, this.localStorageOnly = false});
  final ThemeChoice themeChoice;
  final bool hideAmounts;
  final String languageCode;

  /// قفل التطبيق ببصمة/وجه — اختياري ومطفّى افتراضياً، وقرار محلي بحت
  /// بلا علاقة بالحساب أو الاشتراك. الحفاظ على بيانات اعتماد بيومترية
  /// نفسها من مسؤولية نظام التشغيل، لا هالتطبيق.
  final bool biometricLockEnabled;

  /// المستخدم اختار صراحة إبقاء بيانات هذا الجهاز محلية فقط، حتى لو
  /// مسجّل دخوله — بدل الافتراض التلقائي (مسجّل دخول = سحابي دايماً).
  ///
  /// **افتراضي `false` عمداً**: مستخدم مسجّل دخوله جديد لازم يضل
  /// سلوكه الحالي (كتابة سحابية تلقائية) بلا أي تغيير صامت — هذا
  /// خيار يفعّله المستخدم بنفسه من الإعدادات، مش حالة افتراضية جديدة.
  final bool localStorageOnly;

  ThemeMode get themeMode => switch (themeChoice) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
      };

  SettingsState copyWith({ThemeChoice? themeChoice, bool? hideAmounts, String? languageCode, bool? biometricLockEnabled, bool? localStorageOnly}) => SettingsState(themeChoice: themeChoice ?? this.themeChoice, hideAmounts: hideAmounts ?? this.hideAmounts, languageCode: languageCode ?? this.languageCode, biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled, localStorageOnly: localStorageOnly ?? this.localStorageOnly);
}

final settingsControllerProvider = StateNotifierProvider<SettingsController, SettingsState>((ref) {
  return SettingsController(ref.watch(sharedPreferencesProvider));
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden');
});

class SettingsController extends StateNotifier<SettingsState> {
  SettingsController(this.preferences) : super(_read(preferences));
  final SharedPreferences preferences;

  static SettingsState _read(SharedPreferences preferences) => SettingsState(
        themeChoice: ThemeChoice.values.firstWhere((choice) => choice.name == preferences.getString('thimmah.theme') , orElse: () => ThemeChoice.system),
        hideAmounts: preferences.getBool('thimmah.hideAmounts') ?? false,
        languageCode: preferences.getString('thimmah.language') ?? 'ar',
        biometricLockEnabled: preferences.getBool('thimmah.biometricLock') ?? false,
        localStorageOnly: preferences.getBool('thimmah.localStorageOnly') ?? false,
      );

  Future<void> setTheme(ThemeChoice choice) async {
    state = state.copyWith(themeChoice: choice);
    await preferences.setString('thimmah.theme', choice.name);
  }

  Future<void> setHideAmounts(bool value) async {
    state = state.copyWith(hideAmounts: value);
    await preferences.setBool('thimmah.hideAmounts', value);
  }

  Future<void> setBiometricLockEnabled(bool value) async {
    state = state.copyWith(biometricLockEnabled: value);
    await preferences.setBool('thimmah.biometricLock', value);
  }

  Future<void> setLanguage(String code) async {
    if (code != 'ar' && code != 'en') return;
    state = state.copyWith(languageCode: code);
    await preferences.setString('thimmah.language', code);
  }

  /// يبدّل مكان حفظ بيانات هذا الجهاز: محلي فقط، أو مزامنة مع الحساب.
  ///
  /// **لا يحذف ولا ينقل أي بيانات بنفسه** — بس يبدّل أي مستودع
  /// (`peopleRepositoryProvider`/`financeRepositoryProvider`) بيقرأ
  /// ويكتب منه لاحقاً (`syncPolicyProvider` بيراقب هالحقل). النقل
  /// الفعلي للبيانات (لو المستخدم بدّه يرفع المحلي للسحاب بعد التفعيل)
  /// مسؤولية `SupabaseLocalDataMigration` عبر زر «مزامنة الآن».
  Future<void> setLocalStorageOnly(bool value) async {
    state = state.copyWith(localStorageOnly: value);
    await preferences.setBool('thimmah.localStorageOnly', value);
  }
}
