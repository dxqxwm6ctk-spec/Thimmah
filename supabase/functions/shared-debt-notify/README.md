# shared-debt-notify

Edge Function تبعث إشعار push حقيقي (Firebase Cloud Messaging) لمستخدم
لما حدا يدعوه لمشاركة دَين. تُستدعى تلقائياً عبر **trigger على القاعدة**
(`migration 015`) عند أي `INSERT` بجدول `shared_debt_invitations` —
لا حاجة لربط يدوي من لوحة التحكم (Database Webhooks)، الربط كله
مطبَّق بـmigration عادية.

## الحالة الحالية

✅ الدالة منشورة، الأسرار مضبوطة، الـtrigger مربوط ومُتحقَّق منه حياً
على الإنتاج (INSERT حقيقي أطلق الدالة بنجاح، HTTP 200). **جاهزة
للاستعمال الفعلي** — أول مستخدم يسجّل دخوله ويصير عنده صف بـ
`fcm_tokens` رح يستقبل push حقيقي فور ما حدا يدعوه لدَين مشترك.

## ⚠️ ملاحظة حرجة: صيغة مفتاح service_role

هالمشروع مرحَّل لنظام مفاتيح Supabase الجديد. `SUPABASE_SERVICE_ROLE_KEY`
داخل بيئة أي Edge Function **مش الـJWT الطويل القديم** اللي تشوفه
أحياناً بلوحة Settings › API — هو فعلياً المفتاح الجديد بصيغة
`sb_secret_...` (قصير، مو JWT). اكتُشف هذا بالتجربة الفعلية أثناء
الربط الأول: استعمال الـJWT القديم بـheader `Authorization` كان يرجّع
401 دايماً رغم إنه المفتاح "صحيح" ظاهرياً.

**لو احتجت تحدّث السر المخزَّن بـVault لاحقاً** (تدوير المفتاح مثلاً):

```sql
select vault.update_secret(
  (select id from vault.secrets where name = 'service_role_key'),
  '<القيمة الجديدة بصيغة sb_secret_...>'
);
```

تقدر تتأكد من الصيغة الصحيحة الحالية بنشر نسخة تشخيصية مؤقتة من
الدالة تطبع `Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')?.slice(0, 15)`
(بدون طباعة القيمة كاملة أبداً) — هيك بالضبط اكتُشفت المشكلة أول مرة.

## البنية

### 1. مفتاح خدمة Firebase (مُنجَز)

من [Firebase Console](https://console.firebase.google.com) → Project
Settings → Service Accounts → **Generate new private key**. القيم
الثلاث (`project_id`, `client_email`, `private_key`) مضبوطة كأسرار
منفصلة — لا يُخزَّن ملف JSON نفسه بالمستودع أبداً.

```sh
npx -y supabase secrets set --project-ref guemijdeysdcrwceljeg \
  FIREBASE_PROJECT_ID=... FIREBASE_CLIENT_EMAIL=... FIREBASE_PRIVATE_KEY="..."
```

### 2. نشر الدالة (مُنجَز)

```sh
npx -y supabase functions deploy shared-debt-notify \
  --project-ref guemijdeysdcrwceljeg --use-api --no-verify-jwt
```

`--use-api` يبني وينشر بلا Docker محلي. `--no-verify-jwt` ضروري —
الدالة تتحقق من الهوية بنفسها (مقارنة `Authorization` مع
`SUPABASE_SERVICE_ROLE_KEY`)، والتحقق التلقائي تبع المنصّة على JWT
عادي كان يرفض الطلب قبل ما يوصل لكود الدالة أصلاً.

### 3. ربط الـtrigger (مُنجَز — `migration 015`)

بدل Database Webhook من لوحة التحكم، الربط مطبَّق كـtrigger عادي
بالقاعدة (`shared_debt_invitations_notify`) يستدعي `net.http_post`
مباشرة بعد كل `INSERT` بحالة `pending`. مفتاح `service_role` نفسه
**ما يُكتب بأي migration أو ملف Git أبداً** — مخزَّن بـSupabase Vault
(`vault.create_secret`، تنفيذ يدوي مرة واحدة خارج أي migration) تحت
الاسم `service_role_key`، ودالة الـtrigger تقرأه وقت التنفيذ فقط.

## التحقق

```sh
# إرسال دعوة حقيقية من التطبيق (شاشة تفاصيل دَين مشترك → "شارك هذا
# الدَّين") لحساب عنده توكن FCM مسجَّل، أو تحقّق مباشر من نتيجة آخر
# استدعاء للدالة عبر net._http_response:
npx -y supabase db query --linked --file - <<'SQL'
select id, status_code, left(content, 300) as content_preview
from net._http_response order by id desc limit 3;
SQL
```

`status_code = 200` يعني الدالة استُدعيت ونفّذت بنجاح — المحتوى
(`content_preview`) يفصّل النتيجة: `sent`/`failed`/`staleRemoved` لو
في توكنات، أو `no device tokens for invitee` لو المدعو ما سجّل جهازاً
بعد (حالة طبيعية، مش خطأ).

## لو ما وصل الإشعار فعلياً لجهاز حقيقي

1. تأكد إنه المدعو عنده صف بجدول `fcm_tokens` (سجّل دخول على جهاز
   حقيقي بعد نشر ميزة تسجيل التوكن — `PushNotificationTokenGate`).
2. راجع `net._http_response` (الأمر فوق) — `status_code` غير 200 أو
   `error_msg` يبيّن السبب مباشرة.
3. تأكد إنه إذن الإشعارات مفعّل فعلياً على جهاز الاختبار (نظام
   التشغيل، لا التطبيق فقط).
