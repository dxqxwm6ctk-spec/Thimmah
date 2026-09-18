# بنية بيانات ذمّتي

## Supabase PostgreSQL

المصادقة تتم عبر Supabase Auth، لذلك يحصل تطبيق Flutter على JWT صالح وتستخدم
سياسات RLS الدالة `auth.uid()` لحصر كل سجل بالمستخدم الحالي. لا توجد بوابة
خادمية ولا service-role key داخل التطبيق.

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

يبقى SharedPreferences لتجربة الضيف والعمل المحلي. اختيار التخزين يعتمد على حالة تسجيل الدخول فقط؛ لا توجد مزامنة صامتة أو ترحيل تلقائي لبيانات محلية إلى الحساب.

## النسخ الاحتياطي

النسخ الاحتياطي المحلي مستقل عن قاعدة البيانات، ويقرأ الإصدار ١ أيضاً. يُرفض الملف الأحدث أو غير الصالح قبل أي كتابة.
