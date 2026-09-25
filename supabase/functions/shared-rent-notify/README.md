# shared-rent-notify

Edge Function تبعث إشعار push حقيقي (FCM) للطرف الآخر بعقد الإيجار
المشترك. تُستدعى تلقائياً عبر triggers الـmigration
`018_shared_rent_notify.sql` — لا ربط يدوي من لوحة التحكم.

| الحدث | المستلم | مثال |
|---|---|---|
| قبول الدعوة | المؤجّر | «أحمد قبل الدعوة وربط عقد شقة عبدون.» |
| «المعلومات غير صحيحة» | المؤجّر | ملاحظة التصحيح نفسها |
| إبلاغ بدفع | المؤجّر | «بانتظار تأكيدك — أحمد أبلغ بدفع إيجار تشرين الأول» |
| تسجيل/تأكيد دفعة | المستأجر | «تمّ تأكيد دفعتك — الإيصال جاهز» |
| «لم يصلني» | المستأجر | «لم تصل دفعة تشرين الأول» |
| طلب جديد (صيانة، تأجيل، تجديد، تسوية تأمين) | الطرف الآخر | |
| ردّ على طلب (قبول، رفض، متابعة، عرض مضاد، اعتراض) | الطرف الآخر | |
| إيقاف المشاركة | الطرف الآخر | |

الفاعل نفسه ما يستلم إشعاراً عن فعله أبداً.

`data.route` = `/rent/shared/<معرّف العقد المشترك>` (+ `?to=requests|renewal|deposit`)
— العميل (`RentSharedRedirectScreen`) يحدّث من الخادم ثم يفتح العقد
المحلي الصحيح، لأن معرّف العقد المحلي مختلف عند كل طرف. والإشعار
الواصل والتطبيق مفتوح يعيد تحميل العقد المشترك فوراً
(`PushNotificationService.onForegroundData`).

## النشر

نفس أسرار `shared-debt-notify` بالضبط (`FIREBASE_PROJECT_ID`،
`FIREBASE_CLIENT_EMAIL`، `FIREBASE_PRIVATE_KEY`) ونفس سر Vault
`service_role_key` — لا شي جديد يُضبط، فقط:

```sh
npx -y supabase db push --linked   # 017 + 018
npx -y supabase functions deploy shared-rent-notify \
  --project-ref guemijdeysdcrwceljeg --use-api --no-verify-jwt
```

`--no-verify-jwt` ضروري لنفس سبب `shared-debt-notify`: الدالة تتحقق
بنفسها بمقارنة `Authorization` مع `SUPABASE_SERVICE_ROLE_KEY`.
