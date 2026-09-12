import 'dart:math';

/// توليد معرّفات فريدة للسجلات.
///
/// ليش مش `DateTime.now().microsecondsSinceEpoch` زي ما كان:
/// عمليتان في نفس الميكروثانية بتطلعوا بنفس المعرّف. وهذا بيصير فعلاً عند
/// استيراد نسخة احتياطية (حلقة سريعة) أو نقر مزدوج على زر الحفظ. وبما إنه
/// Firestore بيستعمل المعرّف كاسم مستند مع `set()`، السجل الثاني بيكتب فوق
/// الأول بصمت — يعني دَين بينمحي بلا أي خطأ.
///
/// وما استعملنا حزمة `uuid` لأن المطلوب هون أسطر معدودة، و`Random.secure()`
/// جاية من `dart:math` بالـSDK نفسه. (`uuid` موجودة كاعتمادية غير مباشرة
/// لكن الاعتماد عليها بهالشكل هشّ — ممكن تختفي مع أي ترقية.)
///
/// الصيغة UUID v4 حسب RFC 4122: 128 بت عشوائية ما عدا نسخة المعرّف
/// وبتّي الـvariant.
String newId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));

  bytes[6] = (bytes[6] & 0x0f) | 0x40; // النسخة 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // variant RFC 4122

  final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}'
      '-${hex.substring(16, 20)}-${hex.substring(20)}';
}
