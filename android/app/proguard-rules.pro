# قواعد R8/ProGuard الإضافية للبناء الإصداري (release).
#
# google_mlkit_text_recognition: كود الإضافة بلغة Java بيرجع عاماً
# لكل أصناف التعرّف حسب اللغة (صيني/ديفاناغري/ياباني/كوري) حتى لو
# المشروع ما يعتمد إلا حزمة recognition اللاتينية فقط (pubspec.yaml
# ما فيه bundled-*). R8 بوضع الاختصار الكامل بيرفض البناء لأنه
# يلاقي مراجع لأصناف مش موجودة أصلاً بالتبعيات — هاد التحذير آمن
# نتجاهله (الأصناف هاي ما بتُستدعى فعلياً أبداً، بس الكومبايلر
# يشوف المرجع بالـbytecode).
#
# القواعد نفسها مولَّدة تلقائياً من Android Gradle Plugin
# (build/app/outputs/mapping/release/missing_rules.txt) عند أول
# محاولة بناء إصداري فشلت بهالسبب بالضبط.
-dontwarn com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions$Builder
-dontwarn com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions
-dontwarn com.google.mlkit.vision.text.devanagari.DevanagariTextRecognizerOptions$Builder
-dontwarn com.google.mlkit.vision.text.devanagari.DevanagariTextRecognizerOptions
-dontwarn com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions$Builder
-dontwarn com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions
-dontwarn com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions$Builder
-dontwarn com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions
