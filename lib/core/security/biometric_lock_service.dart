import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

/// قفل محلي بالبصمة/الوجه — بلا أي اتصال بالخادم أو Supabase. النجاح
/// أو الفشل هون قرار محلي بحت من نظام التشغيل؛ ما بيغيّر ولا بيفحص أي
/// شي بجانب السحابة. **لا نخزّن ولا نتعامل مع بيانات القياس الحيوي
/// نفسها إطلاقاً** — هذا مسؤولية نظام التشغيل حصراً.
abstract interface class BiometricLockService {
  /// هل الجهاز فيه قياس حيوي مسجَّل وجاهز للاستعمال؟
  Future<bool> isAvailable();

  /// يطلب مصادقة بيومترية. `true` يعني نجحت، `false` تعني رفض/فشل/إلغاء.
  Future<bool> authenticate({required String reason});
}

class LocalBiometricLockService implements BiometricLockService {
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      return supported && canCheck;
    } catch (_) {
      // أي خطأ بفحص التوفّر (منصّة غير مدعومة، عطل بالـplugin...) —
      // نعتبرها غير متاحة، لا نكسر تشغيل التطبيق.
      return false;
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    if (kIsWeb) return false;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
      );
    } catch (_) {
      // فشل تقني (لا بصمات مسجَّلة، قفل الجهاز نفسه...) — نتعامل معه
      // كرفض، لا كخطأ يوقف التطبيق. الافتراض الآمن هون هو **رفض
      // الدخول**، لا فتحه — بعكس فلسفة entitlement (الشك = مجاني هناك،
      // لكن هون الشك بالقفل لازم يبقى قفلاً).
      return false;
    }
  }
}

class NoopBiometricLockService implements BiometricLockService {
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<bool> authenticate({required String reason}) async => true;
}
