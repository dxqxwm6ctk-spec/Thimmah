import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// يسجّل فشل كتابة مزامنة (مثلاً توليد معاملة متكررة، إعادة محاولة
/// عملية) بلا ما يوقف تنفيذ العملية المستدعية — نفس فلسفة سجل التدقيق:
/// الفشل هون مساعد للتشخيص، مش شرطاً لنجاح العملية الأصلية.
///
/// **الفرق عن `catch (_) {}` الصامت**: قبل هالدالة، فشل كتابة كان
/// يختفي كلياً بلا أي أثر — لا سجل محلي، لا تقرير عن بعد. هلق بيوصل
/// Crashlytics كخطأ غير قاتل (non-fatal)، فبيبين بلوحة التحكم مع تكراره
/// الفعلي بدل ما يضل مخفياً لحد ما يشتكي مستخدم.
///
/// آمنة الاستدعاء بأي سياق — حتى بالاختبارات بلا Firebase مهيّأ —
/// لأن Crashlytics نفسها بترمي لو Firebase ما انهيّأ، وهون بنلقطها.
void reportSyncFailure(String context, Object error, StackTrace stackTrace) {
  debugPrint('فشل مزامنة ($context): $error');
  try {
    FirebaseCrashlytics.instance.recordError(
      error,
      stackTrace,
      reason: 'sync failure: $context',
      fatal: false,
    );
  } catch (_) {
    // Crashlytics ما انهيّأ (Firebase معطّل، أو اختبار بلا bootstrap) —
    // الـdebugPrint فوق كافٍ هون.
  }
}
