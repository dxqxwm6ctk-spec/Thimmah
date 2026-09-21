# shared-debt-notify

Edge Function تبعث إشعار push حقيقي (Firebase Cloud Messaging) لمستخدم
لما حدا يدعوه لمشاركة دَين — تُستدعى تلقائياً عبر **Database Webhook**
عند أي `INSERT` بجدول `shared_debt_invitations`.

## لماذا ما بتشتغل تلقائياً بلا خطوات يدوية

على عكس migrations قاعدة البيانات (تنطبق بـ`supabase db push`)، هالـ
Edge Function ونشرها والويبهوك المرتبط فيها **ثلاث خطوات منفصلة لازم
تصير يدوياً مرة وحدة** — لا صيغة SQL/migration واحدة تغطّيها كلها.

## الخطوات

### 1. مفتاح خدمة Firebase

من [Firebase Console](https://console.firebase.google.com) → Project
Settings → Service Accounts → **Generate new private key**. بينزّل
ملف JSON فيه `project_id`، `client_email`، `private_key`.

**لا تحفظ الملف نفسه بالمستودع أبداً** — بس القيم الثلاث كأسرار
منفصلة (الخطوة التالية).

### 2. نشر الدالة وضبط الأسرار

```sh
npx -y supabase functions deploy shared-debt-notify --project-ref guemijdeysdcrwceljeg

npx -y supabase secrets set --project-ref guemijdeysdcrwceljeg \
  FIREBASE_PROJECT_ID=<project_id من ملف JSON> \
  FIREBASE_CLIENT_EMAIL=<client_email من ملف JSON> \
  FIREBASE_PRIVATE_KEY="<private_key من ملف JSON، بكامل أسطره>"
```

`SUPABASE_URL` و`SUPABASE_SERVICE_ROLE_KEY` متوفّرتان تلقائياً لكل
Edge Function بمشروع Supabase — ما تحتاج ضبطهما يدوياً.

⚠️ `FIREBASE_PRIVATE_KEY` بالملف الأصلي فيه أسطر جديدة حرفية
(`-----BEGIN PRIVATE KEY-----\n...`) — لو انلصقت كسطر واحد بمتغيّر
بيئة، الكود بالدالة (`index.ts`) يستبدل `\n` الحرفية بسطر جديد فعلي
تلقائياً (`.replace(/\\n/g, '\n')`)، فما تحتاج تعديل يدوي على القيمة
نفسها — الصقها كما هي من ملف JSON.

### 3. ربط Database Webhook (يدوي، من لوحة Supabase)

من [Supabase Dashboard](https://supabase.com/dashboard/project/guemijdeysdcrwceljeg/database/hooks)
→ Database → Webhooks → **Create a new hook**:

| الحقل | القيمة |
|---|---|
| Name | `shared_debt_invitation_created` |
| Table | `public.shared_debt_invitations` |
| Events | `Insert` فقط |
| Type | Supabase Edge Functions |
| Edge Function | `shared-debt-notify` |
| HTTP Method | `POST` |
| Timeout | 5000ms (كافية — الدالة بتنتظر رد FCM حقيقي) |

الويبهوك بيرسل تلقائياً `Authorization: Bearer <service_role key>` —
هذا بالضبط اللي الدالة تتحقق منه أول شي (`shared-debt-notify/index.ts`)
لترفض أي طلب غير موثّق.

## التحقق

بعد الربط، جرّب إرسال دعوة دَين مشترك حقيقية من التطبيق (شاشة تفاصيل
دَين مشترك → "شارك هذا الدَّين") لحساب عنده توكن FCM مسجَّل (سجّل دخول
مرة واحدة على جهاز حقيقي بعد نشر هالميزة). راجع سجلات الدالة:

```sh
npx -y supabase functions logs shared-debt-notify --project-ref guemijdeysdcrwceljeg
```

## لو ما وصل الإشعار

1. تأكد إنه المدعو عنده صف بجدول `fcm_tokens` (سجّل دخول على جهاز
   حقيقي بعد نشر ميزة تسجيل التوكن — `PushNotificationTokenGate`).
2. راجع سجلات الدالة (الأمر فوق) — أخطاء FCM (مفتاح خدمة غلط،
   مشروع Firebase غير مطابق) تظهر هناك بوضوح.
3. تأكد إنه الويبهوك مفعّل فعلاً بلوحة التحكم (Database → Webhooks) —
   تعطيله بالخطأ يعني ما في أي استدعاء للدالة إطلاقاً، بلا أي خطأ
   ظاهر بأي مكان.
