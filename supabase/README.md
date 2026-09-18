# Supabase — التخزين

**الهوية عند Firebase. Supabase للتخزين فقط.**

المستخدم بيسجّل دخوله بجوجل أو آبل عبر Firebase Auth، وبنمرّر توكن
Firebase لـSupabase مع كل طلب. ما في حسابات Supabase ولا تسجيل دخول
عندها.

## ⚠️ خطوة إجبارية قبل ما يشتغل أي شي

**لازم تربط Firebase كمزوّد خارجي بلوحة Supabase:**

```
Supabase Dashboard
  → Authentication
  → Sign In / Providers
  → Third-Party Auth
  → Add provider → Firebase
  → حطّ Firebase Project ID
```

بلا هالربط، Supabase ما بيعرف يقرأ توكن Firebase، فـ`auth.jwt()`
بتضل فاضية وكل سياسات RLS بترفض كل صف. التطبيق بيبان **فاضي** بلا
رسالة خطأ.

هذا فشل آمن (منع الكل) لا ثغرة — بس بيعطّل التطبيق بالكامل.

## المفاتيح

بتنمرّر وقت البناء، وما بتنكتب بأي ملف داخل Git:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxxx
```

للوركفلوز: حطّهم كـGitHub Secrets بنفس الأسماء.

> المفتاح العام (publishable) مصمَّم ليتشحن جوا التطبيق — أي حدا
> بيقدر يطلّعه من الـAPK. **ما بيحمي شي لحاله**؛ الحماية كلها
> بسياسات RLS. المفتاح السرّي (`service_role`) ما بينحط بالتطبيق
> أبداً — بيتجاوز RLS بالكامل.

## الهجرات

| الملف | شو بيعمل |
|---|---|
| `001_initial_schema.sql` | الجداول والفهارس والقيود |
| `002_firebase_uid_ownership.sql` | تحويل `user_id` من `uuid` لـ`text` ليستوعب uid تبع Firebase |
| `003_firebase_jwt_rls.sql` | **إصلاح أمني** — السياسات تقرأ `auth.jwt()->>'sub'` بدل `auth.uid()` |

### ليش كان لازم `003`

السياسات الأصلية كانت:

```sql
using (user_id = auth.uid())
```

`auth.uid()` بتقرأ من **مصادقة Supabase**، والمستخدم عندنا مسجّل
بـFirebase. فبترجع `NULL` دايماً، و`user_id = NULL` بترجع `NULL`
(مش `false`) — يعني كل صف مرفوض.

والحل الخاطئ الشائع (تعطيل RLS أو `using (true)`) بيقلبها لكارثة
معاكسة: المفتاح العام موجود جوا الـAPK، فأي حدا بيقرأ بيانات كل
المستخدمين.

الصح:

```sql
using (user_id = (select public.firebase_uid()))
```

التغليف بـ`select` مقصود: بيخلّي Postgres يحسب القيمة مرة وحدة
للاستعلام كله بدل مرة لكل صف.

## التشغيل

```bash
supabase db push        # يطبّق الهجرات على المشروع البعيد
supabase migration list # يبيّن شو انطبّق
```

## الاستحقاق (الاشتراكات)

جدول `entitlements` **قراءة فقط للمالك** — ما في `for all` عمداً.

لو قدر العميل يكتب استحقاقه بيمنح حاله Pro بطلب واحد. الكاتب الوحيد
هو الخادم بمفتاح `service_role` اللي بيتجاوز RLS بحكم التصميم.

الـwebhook من RevenueCat **لسا ما انبنى** — شوف `docs/premium-roadmap.md`.
