# shared-space-notify

Edge Function تبعث إشعار push حقيقي (FCM) لكل أعضاء مساحة مشتركة عدا
الفاعل نفسه. تُستدعى تلقائياً عبر triggers الـmigration
`020_shared_spaces_notify.sql` — لا ربط يدوي من لوحة التحكم.

| الحدث | المستلمون | مثال |
|---|---|---|
| انضمام عضو جديد | كل الأعضاء عدا المنضم | «انضمّ عضو جديد إلى رحلة العقبة» |
| مصروف جديد | كل الأعضاء عدا من أضافه | «رامي أضاف مصروف «عشاء سمك» بقيمة 85.00 د.أ» |
| تسوية مؤكَّدة | كل الأعضاء عدا المؤكِّد | «أنت أكّد تحويل 38.50 د.أ» |

`data.route` = `/spaces/shared/<معرّف المساحة على الخادم>` — العميل
(`SpaceSharedRedirectScreen`) يحدّث ثم يفتح المساحة المحلية الصحيحة،
لأن معرّف المساحة المحلي مختلف عند كل عضو.

## النشر

نفس أسرار `shared-rent-notify`/`shared-debt-notify` بالضبط — لا شي
جديد يُضبط:

```sh
npx -y supabase db push --linked   # 019 + 020
npx -y supabase functions deploy shared-space-notify \
  --project-ref guemijdeysdcrwceljeg --use-api --no-verify-jwt
```
