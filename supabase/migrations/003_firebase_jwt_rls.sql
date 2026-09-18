-- ═══════════════════════════════════════════════════════════════════
-- إصلاح أمني: السياسات كانت بتفحص `auth.uid()` والهوية عند Firebase.
--
-- العطل: `auth.uid()` بتقرأ من مصادقة Supabase، والمستخدم عندنا
-- بيسجّل دخوله بـFirebase. يعني بترجع NULL دايماً، و`user_id = NULL`
-- بترجع NULL (مش false) — فكل صف بينرفض وما بيشتغل التطبيق إطلاقاً.
--
-- والأخطر إن الحل الخاطئ الشائع (تعطيل RLS أو سياسة `using (true)`)
-- بيقلبها لكارثة معاكسة: المفتاح العام موجود جوا الـAPK، فأي حدا
-- بيطلّعه وبيقرأ بيانات كل المستخدمين.
--
-- الحل: Supabase بتقبل JWT من مزوّد خارجي (Third-Party Auth). عند
-- ربط Firebase باللوحة، بيوصل التوكن وبيصير `auth.jwt()->>'sub'`
-- يساوي uid تبع Firebase — وهو نفسه المخزّن بـ`user_id`.
--
-- ⚠️ مطلوب خارجياً قبل ما تشتغل هالسياسات:
--    Supabase Dashboard → Authentication → Sign In / Providers
--    → Third-Party Auth → Add provider → Firebase
--    وحطّ Firebase Project ID هناك.
-- بلا هالربط بتضل `auth.jwt()` فاضية وبيضل كل شي مرفوض (وهذا
-- الفشل الآمن: منع الكل، لا سماح للكل).
-- ═══════════════════════════════════════════════════════════════════

-- معرّف المستخدم الحالي من توكن Firebase.
--
-- `stable` لأن قيمتها ثابتة خلال الاستعلام الواحد — بتخلّي المخطِّط
-- ينفّذها مرة وحدة بدل مرة لكل صف، وهذا فرق حقيقي بالأداء مع RLS.
create or replace function public.firebase_uid()
returns text
language sql
stable
as $$
  select nullif(auth.jwt() ->> 'sub', '')::text;
$$;

comment on function public.firebase_uid() is
  'uid تبع Firebase من الـJWT. بترجع NULL لو ما في توكن صالح — فبتنرفض كل الصفوف.';

drop policy if exists profiles_owner on public.profiles;
drop policy if exists people_owner on public.people;
drop policy if exists transactions_owner on public.transactions;
drop policy if exists accounts_owner on public.accounts;
drop policy if exists categories_owner on public.finance_categories;
drop policy if exists finance_transactions_owner on public.finance_transactions;
drop policy if exists bills_owner on public.bills;
drop policy if exists subscriptions_owner on public.subscriptions;
drop policy if exists budgets_owner on public.budgets;
drop policy if exists goals_owner on public.goals;
drop policy if exists entitlements_read_owner on public.entitlements;

-- ملاحظة: `(select public.firebase_uid())` مقصودة بهالشكل.
-- التغليف بـselect بيخلّي Postgres يحسبها مرة وحدة للاستعلام كله
-- بدل مرة لكل صف — الفرق بيوصل لأضعاف على الجداول الكبيرة.

create policy profiles_owner on public.profiles
  for all
  using (id = (select public.firebase_uid()))
  with check (id = (select public.firebase_uid()));

create policy people_owner on public.people
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));

create policy transactions_owner on public.transactions
  for all
  using (user_id = (select public.firebase_uid()))
  with check (
    user_id = (select public.firebase_uid())
    -- المعاملة لازم تتبع شخصاً يملكه نفس المستخدم: بلا هالفحص بيقدر
    -- يعلّق معاملة على شخص غيره.
    and exists (
      select 1 from public.people p
      where p.id = person_id and p.user_id = (select public.firebase_uid())
    )
  );

create policy accounts_owner on public.accounts
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));

create policy categories_owner on public.finance_categories
  for all
  using (user_id = (select public.firebase_uid()))
  with check (
    user_id = (select public.firebase_uid())
    and (
      parent_id is null
      or exists (
        select 1 from public.finance_categories p
        where p.id = parent_id and p.user_id = (select public.firebase_uid())
      )
    )
  );

create policy finance_transactions_owner on public.finance_transactions
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));

create policy bills_owner on public.bills
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));

create policy subscriptions_owner on public.subscriptions
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));

create policy budgets_owner on public.budgets
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));

create policy goals_owner on public.goals
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));

-- ═══════════════════════════════════════════════════════════════════
-- الاستحقاق: قراءة فقط للمالك، وما في كتابة لأي عميل.
--
-- ما في `for all` هون عمداً. لو قدر العميل يكتب استحقاقه، بيقدر
-- يمنح حاله Pro بطلب واحد. الكاتب الوحيد هو الخادم بمفتاح
-- service_role اللي بيتجاوز RLS بحكم التصميم.
-- ═══════════════════════════════════════════════════════════════════
create policy entitlements_read_owner on public.entitlements
  for select
  using (user_id = (select public.firebase_uid()));

-- فهارس على أعمدة الملكية: كل استعلام بيمرّ على RLS بيفلتر عليها،
-- وبلا فهرس بيصير sequential scan على كل جدول مع كل قراءة.
create index if not exists people_user_id_idx on public.people (user_id);
create index if not exists transactions_user_id_idx on public.transactions (user_id);
create index if not exists accounts_user_id_idx on public.accounts (user_id);
create index if not exists finance_categories_user_id_idx on public.finance_categories (user_id);
create index if not exists finance_transactions_user_id_idx on public.finance_transactions (user_id);
create index if not exists bills_user_id_idx on public.bills (user_id);
create index if not exists subscriptions_user_id_idx on public.subscriptions (user_id);
create index if not exists budgets_user_id_idx on public.budgets (user_id);
create index if not exists goals_user_id_idx on public.goals (user_id);
create index if not exists entitlements_user_id_idx on public.entitlements (user_id);
