import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// توقيع الإصدار — القيم الحقيقية بملف `android/key.properties` (مستثنى من
// Git، نفس نمط `ios_signing/`)، أو من متغيرات بيئة عند البناء بـCI.
// الشرح الكامل وأمر توليد الـkeystore بـ`android/RELEASE_SIGNING.md`.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

fun signingProperty(propertyKey: String, envVar: String): String? =
    keystoreProperties.getProperty(propertyKey) ?: System.getenv(envVar)

android {
    namespace = "com.alhasan.thimmah"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.alhasan.thimmah"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            val storeFilePath = signingProperty("storeFile", "ANDROID_KEYSTORE_PATH")
            if (storeFilePath != null) {
                storeFile = file(storeFilePath)
                storePassword = signingProperty("storePassword", "ANDROID_KEYSTORE_PASSWORD")
                keyAlias = signingProperty("keyAlias", "ANDROID_KEY_ALIAS")
                keyPassword = signingProperty("keyPassword", "ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // بيستعمل توقيع الإصدار الحقيقي لو `key.properties` موجود أو
            // متغيرات البيئة معرّفة (CI)؛ غير هيك بيرجع لمفتاح التطوير حتى
            // يضل `flutter run --release` شغّال محلياً بلا إعداد إضافي —
            // **هذا المسار الاحتياطي غير صالح للنشر على المتجر إطلاقاً**.
            signingConfig = if (signingProperty("storeFile", "ANDROID_KEYSTORE_PATH") != null) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // قواعد ProGuard/R8 الإضافية — أهمها تجاهل مراجع ML Kit
            // للغات نصّية غير مستعملة (راجع proguard-rules.pro). بلا
            // هالسطر، R8 بوضع الاختصار الافتراضي لـFlutter release
            // بيرفض البناء بالكامل بخطأ "Missing classes detected".
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

flutter {
    source = "../.."
}
