import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// هل Supabase متاح بهالجلسة؟ بينحدد بـ`main` وقت الإقلاع.
///
/// المستودعات بتسأله قبل ما تختار السحابة: بلا إعداد بيضل التخزين
/// محلياً بدل ما تنهار القراءة عند أول شاشة.
final supabaseEnabledProvider = StateProvider<bool>((ref) => false);

/// إعداد Supabase — بينمرّر وقت البناء.
///
/// المفتاح العام (publishable / anon) مصمَّم ليتشحن جوا التطبيق، بس
/// **ما بيحمي شي لحاله**: أي حدا بيقدر يطلّعه من الـAPK. الحماية
/// الفعلية بسياسات RLS على الجداول.
///
///   flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///               --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxx
class SupabaseConfig {
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xfsmleirqyumvritagat.supabase.co',
  );
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: 'sb_publishable_uhYMH7BgHmS4QC4cSccf7Q_73-Q63VM',
    ),
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}

SupabaseClient get supabaseClient => Supabase.instance.client;

/// هل انهيّأ Supabase فعلاً؟
///
/// الشيفرة اللي بتلمس السحابة لازم تسأل هون أول. `Supabase.instance`
/// بترمي لو ما انهيّأ، وهذا بيحوّل «ما في إعداد» لانهيار.
bool get isSupabaseReady => _initialized;
bool _initialized = false;

/// هل Supabase مفعّل؟
/// معطّل حالياً — الحفظ محلي بالكامل بناءً على طلب المستخدم لتجنب أخطاء الإضافة ("تعذر الإضافة").
const bool enableSupabase = false;

/// تهيئة Supabase — **ما بترمي أبداً**.
///
/// الرمي هون بيقتل التطبيق عند الإقلاع (`main` بتموت قبل `runApp`)،
/// والنتيجة شاشة سوداء بلا أي تفسير للمستخدم. بدل هيك بنرجّع `false`
/// وبيكمّل التطبيق شغّال محلياً — نفس سلوك `FirebaseBootstrap` القديم.
///
/// بيرجّع `true` لو صار جاهز للاستعمال.
Future<bool> initializeSupabase() async {
  if (!enableSupabase) {
    debugPrint('Supabase معطّل: التطبيق يعمل بالتخزين المحلي فقط.');
    return false;
  }
  if (_initialized) return true;
  if (!SupabaseConfig.isConfigured) {
    debugPrint(
      'Supabase غير مهيّأ: ما انمرّر SUPABASE_URL أو SUPABASE_PUBLISHABLE_KEY. '
      'التطبيق رح يشتغل بالتخزين المحلي فقط.',
    );
    return false;
  }
  try {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
      // الهوية عند Firebase: بنمرّر توكنه مع كل طلب بدل جلسة Supabase.
      //
      // بلا هالـcallback بتوصل الطلبات بلا توكن، و`auth.jwt()` بتضل
      // فاضية، وسياسات RLS بترفض كل صف — التطبيق بيبان «فاضي» بلا
      // أي رسالة خطأ.
      //
      // `getIdToken()` بتجدّد التوكن لحالها قبل انتهائه، فما منخزّنه.
      accessToken: () async {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) return null;
        try {
          return await user.getIdToken();
        } on FirebaseAuthException catch (error) {
          debugPrint('تعذّر جلب توكن Firebase: ${error.code}');
          return null;
        }
      },
    );
    _initialized = true;
    return true;
  } catch (error) {
    // فشل شبكة أو إعداد غلط ما بيوقف التطبيق: بيضل يشتغل محلياً.
    debugPrint('فشلت تهيئة Supabase: $error');
    return false;
  }
}
