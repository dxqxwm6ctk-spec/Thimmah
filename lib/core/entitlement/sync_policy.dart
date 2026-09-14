import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../settings/settings_controller.dart';
import 'entitlement_controller.dart';

/// من وين بيقرأ التطبيق وبيكتب: محلياً أو سحابياً.
enum StorageMode {
  /// SharedPreferences على الجهاز — بلا حساب.
  local,

  /// Firestore — مسجّل دخول.
  cloud,
}

/// سياسة اختيار المستودع.
///
/// **قرار صريح**: المستودع بينختار حسب **تسجيل الدخول**، مش حسب
/// الاشتراك. يعني المستخدم المجاني المسجّل دخوله بيضل يكتب ويقرأ من
/// السحابة زي ما هو اليوم بالضبط.
///
/// ليش؟ لأن ربط التخزين بالاشتراك بيعني إن انتهاء الاشتراك بيقطع
/// المستخدم عن بياناته — وهذا عكس وعد المنتج حرفياً:
/// «بياناتك المالية ما بتصير رهينة اشتراكك».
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
/// `false` لحد ما تنبني (P1 بـdocs/premium-roadmap.md). لما تنبني،
/// بترجع `true` وبتشتغل البوابة تحت لحالها — نقطة تبديل وحدة بدل
/// ملاحقة شروط متفرقة.
///
/// مش `const` عمداً: خلّيها قابلة للتبديل بالاختبار، وحتى ما يطوي
/// المحلّل باقي الشرط ككود ميت.
bool realtimeSyncImplemented = false;

/// السياسة الحالية.
final syncPolicyProvider = Provider<SyncPolicy>((ref) {
  final auth = ref.watch(authControllerProvider);
  final isPro = ref.watch(isProProvider);
  final signedIn = auth.status == AuthStatus.authenticated;

  return SyncPolicy(
    mode: signedIn ? StorageMode.cloud : StorageMode.local,
    // المزامنة اللحظية بتحتاج Pro **و** حساب — وإنها تكون مبنية أصلاً.
    realtimeSyncEnabled: realtimeSyncImplemented && isPro && signedIn,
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
/// **ما انبنت بعد** — مرحلة لاحقة (P1). موجودة كحدود واضحة حتى ينبني
/// الترحيل بمكان واحد بدل ما ينتشر بالشاشات.
///
/// المسار المقصود عند البناء:
///   ١. اقرأ المحلي (`LocalPeopleRepository` / `LocalFinanceRepository`).
///   ٢. اقرأ السحابي — لو فيه بيانات، **اسأل المستخدم** قبل أي دمج.
///   ٣. اكتب سحابياً عبر `savePeople` / `save` (المسار الوحيد المسموح
///      للكتابة الكاملة، حسب docs/data-architecture.md).
///   ٤. تحقّق: أعد القراءة وقارن العدد والمجاميع.
///   ٥. **لا تحذف المحلي** — بيضل نسخة احتياطية على الجهاز.
///
/// الخطوة ٥ مش تفصيل: حذف المصدر قبل التحقق هو الطريقة الكلاسيكية
/// لضياع بيانات المستخدم عند انقطاع الشبكة بالنص.
abstract interface class LocalDataMigration {
  /// ينقل بيانات هذا الجهاز لحساب المستخدم السحابي.
  Future<void> migrateToCloud();
}
