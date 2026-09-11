# ذمّتي

تطبيق عربي لإدارة الأشخاص والديون والمالية.

## Firebase

Firebase اختياري أثناء التطوير. عند غياب إعداداته يستمر التطبيق بوضع MVP المحلي.

التهيئة الرسمية تستخدم ملف `generated_firebase_options.dart` الذي ينشئه FlutterFire CLI، ولا يُنشأ هذا الملف يدوياً بقيم تخمينية.

لتمكين Firebase Web، مرر القيم التي يوفرها Firebase وقت البناء، من دون إضافتها إلى المستودع:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
```text
--dart-define=FIREBASE_PROJECT_ID=...
--dart-define=FIREBASE_API_KEY=...
--dart-define=FIREBASE_APP_ID=...
--dart-define=FIREBASE_MESSAGING_SENDER_ID=...
--dart-define=FIREBASE_AUTH_DOMAIN=...
--dart-define=FIREBASE_STORAGE_BUCKET=...
```

لـAndroid وiOS، ضع ملفات Firebase الرسمية التي ينشئها FlutterFire CLI خارج Git (`google-services.json` و`GoogleService-Info.plist`). القيم غير موجودة في هذا المستودع عمدًا.

بعد تفعيل Email/Password Authentication، انشر القواعد:

```text
firebase deploy --only firestore:rules
```

المستخدم الموثق يستخدم Firestore تحت `users/{uid}`، والمستخدم غير الموثق يستمر بالتخزين المحلي.

لتفعيل تسجيل الدخول الاجتماعي، فعّل Google وApple من Firebase Authentication. يجب كذلك تفعيل Sign in with Apple في Apple Developer وربط Service ID وTeam ID وKey ID وprivate key داخل إعدادات Apple provider في Firebase. هذه القيم تبقى خارج المستودع.
