import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../settings/settings_controller.dart';
import 'entitlement_controller.dart';

/// من وين بيقرأ التطبيق وبيكتب: محلياً أو سحابياً.
enum StorageMode {
  /// SharedPreferences على الجهاز — بلا حساب.
  local,

  /// Supabase — مسجّل دخول.
  cloud,
}

/// سياسة اختيار المستودع.
///
/// **قرار صريح**: المستودع بينختار حسب **تسجيل الدخول**، مش حسب
/// الاشتراك. يعني المستخدم المجاني المسجّل دخوله بيضل يكتب ويقرأ من
/// السحابة زي ما هو اليوم بالضبط — **إلا لو فعّل صراحة «محلي فقط»
/// من الإعدادات** (`SettingsState.localStorageOnly`)، وهو خيار
/// بيتفوّق على حالة تسجيل الدخول نفسها.
///
/// ليش؟ لأن ربط التخزين بالاشتراك بيعني إن انتهاء الاشتراك بيقطع
/// المستخدم عن بياناته — وهذا عكس وعد المنتج حرفياً:
/// «بياناتك المالية ما بتصير رهينة اشتراكك». ونفس المبدأ بيمتد
/// لخيار المستخدم نفسه: هو اللي يقرر وين تتخزن بياناته، لا التطبيق.
///
/// اللي بيتغيّر مع Pro هو **المزامنة اللحظية** (مستمعات فورية، حلّ
/// التعارضات، تعدّد الأجهزة) — مش الوصول للبيانات. المجاني بيقرأ
/// وبيكتب سحابياً عند كل عملية؛ Pro بيضيف طبقة التزامن الحيّة فوقها
/// بمرحلة لاحقة.
class SyncPolicy {
  const SyncPolicy({required this.mode, required this.realtimeSyncEnabled});

  final StorageMode mode;

  /// هل المزامنة اللحظية مفعّلة؟
  ///
  /// اليوم بترجع `false` دايماً لأن المزامنة اللحظية **لسا ما انبنت**
  /// (مرحلة لاحقة). هي موجودة هون كنقطة التبديل الوحيدة، فلما تنبني
  /// ما بنحتاج نلاحق شروطاً متفرقة.
  final bool realtimeSyncEnabled;

  /// بيانات المستخدم متاحة دايماً — بلا علاقة بالاشتراك.
  ///
  /// ثابتة `true` عمداً. لو انكتبت مرة `false` بأي مسار، بنكون كسرنا
  /// وعد المنتج. موجودة كتوثيق تنفيذي لا كخيار.
  bool get dataAccessible => true;
}

/// هل انبنت المزامنة اللحظية؟
///
/// `true` بعد بناء [RealtimeSyncController] (Sprint 8) — بترجع البوابة
/// تشتغل لحالها لمستخدمي Pro المسجّلين دخولهم فقط.
///
/// مش `const` عمداً: خلّيها قابلة للتبديل بالاختبار، وحتى ما يطوي
/// المحلّل باقي الشرط ككود ميت.
bool realtimeSyncImplemented = true;

/// السياسة الحالية.
final syncPolicyProvider = Provider<SyncPolicy>((ref) {
  final auth = ref.watch(authControllerProvider);
  final isPro = ref.watch(isProProvider);
  final signedIn = auth.status == AuthStatus.authenticated;
  final localOnly = ref.watch(settingsControllerProvider).localStorageOnly;
  final effectiveCloud = signedIn && !localOnly;

  return SyncPolicy(
    mode: effectiveCloud ? StorageMode.cloud : StorageMode.local,
    // المزامنة اللحظية بتحتاج Pro **و** حساب **و** المستخدم ما فعّل
    // «محلي فقط» — وإنها تكون مبنية أصلاً.
    realtimeSyncEnabled: realtimeSyncImplemented && isPro && effectiveCloud,
  );
});

/// هل عند المستخدم بيانات محلية تستاهل الترحيل للسحابة؟
///
/// نقطة الربط لتدفّق «عندك بيانات على هذا الجهاز — بدك تنقلها؟» اللي
/// بينعرض بعد تفعيل Pro. الترحيل نفسه **ما انبنى بعد** — شوف
/// [LocalDataMigration].
final hasLocalDataProvider = Provider<bool>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  final people = preferences.getString('thimmah.people.v1');
  final finance = preferences.getString('thimmah.finance.v1');
  return (people != null && people != '[]') || finance != null;
});

/// حدود خدمة ترحيل البيانات من المحلي للسحابة.
///
/// التنفيذ الفعلي: `SupabaseLocalDataMigration` بملف
/// `lib/core/sync/local_data_migration.dart`، ومشغّلها التفاعلي
/// `LocalDataMigrationGate` بـ`lib/core/sync/local_data_migration_gate.dart`
/// (مربوطة فوق شجرة التطبيق بـ`app.dart`، بتراقب `authControllerProvider`
/// وتعرض تأكيداً لمرة واحدة لكل مستخدم دخل وعنده بيانات محلية).
///
/// المسار المتّبع:
///   ١. اقرأ المحلي (`LocalPeopleRepository` / `LocalFinanceRepository`).
///   ٢. اقرأ السحابي — لو فيه بيانات، **اسأل المستخدم** قبل أي دمج
///      (`checkCloudData` + حوار بـ`LocalDataMigrationGate`).
///   ٣. اكتب سحابياً: استبدال كامل (`savePeople` / `save`) لو الحساب
///      فاضي، أو دمج بمعرّف السجل (`mergeIntoCloud`) لو فيه بيانات
///      سحابية أصلاً — بلا ما يفوز المحلي على نفس المعرّف.
///   ٤. المتحكّمون (`peopleControllerProvider`/`financeControllerProvider`)
///      بينعادوا التحميل بعد الترحيل مباشرة (`ref.invalidate`).
///   ٥. **لا يُحذف المحلي أبداً** — يضل نسخة احتياطية على الجهاز.
///
/// الخطوة ٥ مش تفصيل: حذف المصدر قبل التحقق هو الطريقة الكلاسيكية
/// لضياع بيانات المستخدم عند انقطاع الشبكة بالنص.
abstract interface class LocalDataMigration {
  /// ينقل بيانات هذا الجهاز لحساب المستخدم السحابي.
  Future<void> migrateToCloud();
}
