# توقيع إصدار أندرويد

بلا هالملف، `flutter build appbundle --release` بيوقّع بمفتاح التطوير
(debug keystore) — بينبني، بس **Google Play بيرفضه**. هاد الملف بيشرح
كيف تولّد وتضبط مفتاح التوقيع الحقيقي.

## ليش المفتاح الخاص أهم من كل شي

Google Play بيربط أول رفعة للتطبيق بالمفتاح اللي وقّعتها فيه. أي تحديث
لاحق **لازم يتوقّع بنفس المفتاح** — لو ضاع، ما في طريقة تحدّث نفس
التطبيق (`com.alhasan.thimmah`) أبداً، ولا حتى Google نفسها بتقدر تساعد
بدون برنامج [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756)
(اللي بيحل هالمشكلة لو فعّلته من البداية — يُنصح فيه).

**خذ نسخة احتياطية من ملف الـ`.jks` وكلمتي المرور (المخزن والمفتاح)
بمكان آمن خارج الجهاز — مدير كلمات مرور أو خزنة أسرار، لا Git أبداً.**

## توليد المفتاح

```sh
keytool -genkey -v -keystore android/app/thimmah-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias thimmah
```

بيسألك كلمتي مرور (للمخزن وللمفتاح). ملاحظة: صيغة `.jks` الحديثة
(PKCS12) ما بتدعم كلمتي مرور مختلفتين للمخزن والمفتاح — `keytool`
بيتجاهل `-keypass` المنفصلة ويستعمل كلمة مرور المخزن للاثنين، فخزّن
كلمة وحدة بمكان آمن.

**لا تحفظ `.jks` بأي مسار بينرفع لـGit — `.gitignore` مضبوط يستثني
`android/key.properties`، `android/*.jks`، و`android/app/*.jks`
تحديداً، بس تأكد إنك حاطه فعلاً برا نطاق Git لو غيّرت المسار.**

## الإعداد المحلي

أنشئ `android/key.properties` (مستثنى من Git):

```properties
storeFile=thimmah-release.jks
storePassword=<كلمة مرور المخزن>
keyAlias=thimmah
keyPassword=<نفس كلمة مرور المخزن>
```

⚠️ **`storeFile` نسبي لمجلد `android/app/`، لا `android/`** —
`android/app/build.gradle.kts` بيستدعي `file(storeFilePath)` من
سياق موديول `app`، فـGradle بيدوّر عن الملف جوا `android/app/`
حرفياً. لو حطّيت الـ`.jks` بمجلد `android/` العلوي، البناء بيفشل
بـ"Keystore file ... not found" رغم إنه الملف موجود فعلاً — بس
بمكان مختلف عمّا Gradle بيفتّش فيه. بعدها:

```sh
flutter build appbundle --release
```

`android/app/build.gradle.kts` بيقرأ هالملف تلقائياً ويوقّع فيه؛ لو
الملف مش موجود، بيرجع لمفتاح التطوير بصمت (بلا ما يفشل البناء) —
مقصود حتى يضل `flutter run --release` شغّال محلياً بلا إعداد، بس
**تأكد إنك شفت `signingConfig` الصحيح قبل أي رفعة فعلية للمتجر**.

## الإعداد على CI

بدل `key.properties`، مرّر متغيرات البيئة (نفس نمط أسرار iOS
بـ`.github/workflows/ios-release.yml`):

| متغيّر البيئة | القيمة |
|---|---|
| `ANDROID_KEYSTORE_PATH` | مسار الـ`.jks` بعد فكّه من سر base64 |
| `ANDROID_KEYSTORE_PASSWORD` | كلمة مرور المخزن |
| `ANDROID_KEY_ALIAS` | `thimmah` (أو الاسم المستعمل عند التوليد) |
| `ANDROID_KEY_PASSWORD` | كلمة مرور المفتاح |

مثال خطوة CI لفك الـkeystore من سر base64 قبل البناء:

```yaml
- name: فك keystore التوقيع
  env:
    ANDROID_KEYSTORE_BASE64: ${{ secrets.ANDROID_KEYSTORE_BASE64 }}
  run: echo "$ANDROID_KEYSTORE_BASE64" | base64 -d > android/app/thimmah-release.jks
```

ثم مرّر باقي المتغيرات (`ANDROID_KEYSTORE_PASSWORD` إلخ) كأسرار GitHub
Actions عادية بخطوة البناء. لا يوجد workflow أندرويد جاهز بعد — هاد
الجدول مرجع لما ينبنى واحد.
