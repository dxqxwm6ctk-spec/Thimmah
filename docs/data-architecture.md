# بنية بيانات ذمّتي

## Supabase PostgreSQL

المصادقة تتم عبر Firebase Auth (Google/Apple)، لا Supabase Auth. تطبيق
Flutter يمرّر توكن Firebase (`getIdToken()`) مع كل طلب عبر `accessToken`
callback عند تهيئة Supabase (`lib/core/supabase/supabase_client.dart`)،
وتستخدم سياسات RLS الدالة `public.firebase_uid()` (تقرأ `auth.jwt()->>'sub'`)
لحصر كل سجل بالمستخدم الحالي — لا `auth.uid()` التي تعود دائماً `NULL` هنا.
لا توجد بوابة خادمية ولا service-role key داخل التطبيق.

**شرط خارجي إلزامي**: هذا الربط يعمل فقط بعد ربط مشروع Firebase كمزوّد
Third-Party Auth من لوحة Supabase (Authentication → Sign In / Providers →
Third-Party Auth → Firebase). بدون هذا الربط تبقى `auth.jwt()` فارغة
وتُرفض كل الصفوف بصمت (فشل آمن: منع الكل، لا سماح للكل) — راجع
`supabase/migrations/003_firebase_jwt_rls.sql` و`supabase/README.md`.

المخطط الكامل موجود في `supabase/migrations/001_initial_schema.sql`:

```text
profiles
people
transactions                 -- ديون ودفعات الأشخاص
accounts
finance_categories
finance_transactions         -- الدخل والمصروف والتحويلات
bills
subscriptions
budgets
goals
entitlements
```

كل سجل مملوك للمستخدم عبر `user_id`، وكل الجداول مفعّل عليها Row Level Security. العلاقات تستخدم مفاتيح مركّبة تشمل `user_id` لمنع ربط سجل بمستخدم آخر. ملف `entitlements` قابل للقراءة من المستخدم فقط.

## الكتابات

المستودعات تحافظ على الواجهات الحالية:

```text
UI -> Riverpod Controller -> Repository Interface -> Supabase/PostgreSQL
```

الأشخاص ومعاملاتهم والسجلات المالية تُكتب كسجلات مستقلة. `savePeople` و`save` مخصّصتان لاستعادة النسخ الاحتياطية، بينما التحرير العادي يستخدم عمليات دقيقة. تعديل معاملة دين يستخدم `updated_at` للكشف عن تعارض جهازين.

## التخزين المحلي

يبقى SharedPreferences لتجربة الضيف والعمل المحلي. اختيار التخزين يعتمد على حالة تسجيل الدخول فقط؛ لا توجد مزامنة صامتة تلقائية.

## ترحيل بيانات الضيف عند تسجيل الدخول

`LocalDataMigrationGate` (مربوطة بـ`app.dart` فوق كل الشجرة) بتراقب
`authControllerProvider`: أول ما يوصل مستخدم `authenticated` وSupabase
جاهز، بتفحص إذا عنده بيانات محلية (`hasLocalDataProvider`) وتعرض حواراً
لمرة واحدة لكل `uid` (العلم بـSharedPreferences، مفتاح
`thimmah.migration.offered.<uid>`):

- لو الحساب السحابي فاضي: نقل كامل (`SupabaseLocalDataMigration.migrateToCloud`).
- لو الحساب السحابي عنده بيانات فعلية من جهاز تاني: دمج بمعرّف السجل
  (`mergeIntoCloud`) — أي سجل موجود بالطرفين بيفوز فيه السحاب، وأي
  سجل محلي جديد بينضاف بلا ما يمسح شي سحابي.

البيانات المحلية **ما بتنمسح أبداً** بعد الترحيل — تبقى نسخة احتياطية
على الجهاز. تفاصيل التنفيذ: `lib/core/sync/local_data_migration.dart`
و`lib/core/sync/local_data_migration_gate.dart`.

## النسخ الاحتياطي

النسخ الاحتياطي المحلي مستقل عن قاعدة البيانات، ويقرأ الإصدار ١ أيضاً. يُرفض الملف الأحدث أو غير الصالح قبل أي كتابة.
