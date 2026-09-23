import 'package:flutter_riverpod/flutter_riverpod.dart';

/// مدة شاشة البداية. الافتراضي 3 ثواني حسب التصميم.
///
/// **موجود كـprovider تحديداً عشان الاختبارات**: اختبارات التنقّل
/// بتشغّل التطبيق الحقيقي وبتتحقق من المسار فوراً، فشاشة بداية بتحجز
/// 3 ثواني بتخليهم كلهم يفشلوا. الاختبار بيمرّر `Duration.zero` هون
/// فتنتهي الشاشة بأول فريم، بلا ما نضطر نطفّيها بالكامل أو نغيّر
/// سلوكها الفعلي بالإنتاج.
final splashDurationProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 3000),
);
