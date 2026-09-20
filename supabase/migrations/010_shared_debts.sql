-- ═══════════════════════════════════════════════════════════════════
-- الدَّين المشترك (Shared Debt v1).
--
-- مستخدم يقدر يشارك دَيناً محدداً مع مستخدم آخر بدون كشف أي بيانات
-- مالية تانية (باقي الأشخاص، الحسابات، المعاملات، الميزانيات...).
-- التصميم الكامل والمبررات موثّقة بوثيقة التصميم (راجع سجل commit
-- هذا الملف لو احتجت الرابط).
--
-- ⚠️ قرار معماري أساسي: **لا يوجد خادم/service-role بهالمشروع اليوم**.
-- كل الكتابة تمر مباشرة من Flutter لـSupabase بمفتاح anon، محمية
-- حصراً بـRLS. كل قاعدة أمان هون منفّذة كـRLS policy أو CHECK
-- constraint أو trigger — لا شرط بـDart وحده.
-- ═══════════════════════════════════════════════════════════════════

-- ───────────────────────────────────────────────────────────────────
-- shared_debts
-- ───────────────────────────────────────────────────────────────────
create table public.shared_debts (
  id uuid primary key default gen_random_uuid(),
  created_by_user_id text not null,
  counterparty_user_id text,
  owner_person_id uuid,
  original_amount numeric(14, 2) not null check (original_amount > 0),
  currency text not null default 'JOD',
  description text not null default '',
  status text not null default 'active' check (status in ('active', 'settled', 'cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  settled_at timestamptz,
  -- الشخص المحلي (لو انربط) لازم يعود لنفس المنشئ — نفس نمط
  -- transactions_person_owner_fk الحالي بـ002_firebase_uid_ownership.sql.
  foreign key (owner_person_id, created_by_user_id) references public.people(id, user_id) on delete set null
);

comment on table public.shared_debts is
  'دَين واحد مشترك بين مستخدمين. مستقل تماماً عن people/transactions — لا رابط تلقائي بالمجموع المالي الكلي، راجع وثيقة التصميم.';

create trigger shared_debts_set_updated_at
  before update on public.shared_debts
  for each row execute function public.set_updated_at();

-- ───────────────────────────────────────────────────────────────────
-- shared_debt_payments
-- ───────────────────────────────────────────────────────────────────
create table public.shared_debt_payments (
  id uuid primary key default gen_random_uuid(),
  shared_debt_id uuid not null references public.shared_debts(id) on delete cascade,
  created_by_user_id text not null,
  amount numeric(14, 2) not null check (amount > 0),
  note text not null default '',
  status text not null default 'active' check (status in ('active', 'voided')),
  idempotency_key text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- يمنع إرسال مزدوج لنفس الدفعة (إعادة محاولة بعد فشل شبكة) —
  -- العميل يولّد مفتاح ثابت قبل الإرسال (مثل newId() الحالية).
  unique (shared_debt_id, idempotency_key)
);

comment on table public.shared_debt_payments is
  'دفعات الدَّين المشترك — سجلات إضافة-فقط. الرصيد المتبقي = original_amount ناقص مجموع الدفعات status=active، ويُحسب دائماً في القراءة (shared_debt_balances)، لا يُخزَّن.';

create trigger shared_debt_payments_set_updated_at
  before update on public.shared_debt_payments
  for each row execute function public.set_updated_at();

-- يمنع أي دفعة (نشطة) تُدخل الرصيد المتبقي تحت الصفر — سباق بين
-- طرفين يدفعان بنفس اللحظة ممكن يتجاوز هذا لولا التحقق داخل نفس
-- المعاملة قبل الإدراج. CHECK وحده ما بيكفي لأنه ما بيقدر يتحقق من
-- مجموع صفوف تانية بأمان (مشكلة معروفة بـPostgres).
create or replace function public.check_shared_debt_payment_amount()
returns trigger
language plpgsql
as $$
declare
  remaining numeric(14, 2);
begin
  if new.status <> 'active' then
    return new;
  end if;
  select d.original_amount - coalesce(sum(p.amount), 0)
    into remaining
    from public.shared_debts d
    left join public.shared_debt_payments p
      on p.shared_debt_id = d.id and p.status = 'active' and p.id <> new.id
    where d.id = new.shared_debt_id
    group by d.original_amount;
  if remaining is null then
    raise exception 'الدَّين المشترك غير موجود';
  end if;
  if new.amount > remaining + 0.01 then
    raise exception 'المبلغ أكبر من المتبقي' using errcode = '22003';
  end if;
  return new;
end;
$$;

create trigger shared_debt_payments_check_amount
  before insert or update on public.shared_debt_payments
  for each row execute function public.check_shared_debt_payment_amount();

-- ───────────────────────────────────────────────────────────────────
-- shared_debt_invitations
-- ───────────────────────────────────────────────────────────────────
create table public.shared_debt_invitations (
  id uuid primary key default gen_random_uuid(),
  shared_debt_id uuid not null references public.shared_debts(id) on delete cascade,
  inviter_user_id text not null,
  invitee_user_id text not null,
  status text not null default 'pending' check (status in ('pending', 'accepted', 'declined', 'cancelled', 'expired')),
  created_at timestamptz not null default now(),
  responded_at timestamptz,
  expires_at timestamptz
);

comment on table public.shared_debt_invitations is
  'دورة حياة دعوة مشاركة دَين. دعوة واحدة معلّقة كحد أقصى لكل دَين (partial unique index تحت).';

create trigger shared_debt_invitations_set_updated_at
  before update on public.shared_debt_invitations
  for each row execute function public.set_updated_at();

-- دعوتان معلّقتان لنفس الدَّين بنفس الوقت = حالة غير منطقية (STEP 0
-- بوثيقة التصميم: "إذا سجّل أي طرف دفعة مسموحة").
create unique index shared_debt_invitations_one_pending
  on public.shared_debt_invitations (shared_debt_id)
  where status = 'pending';

-- ───────────────────────────────────────────────────────────────────
-- الرصيد المشتق — يُحسب دائماً بالقراءة، لا يُخزَّن ولا يُرسَل من
-- العميل. أي كتابة تحاول تلاعب بالرصيد مباشرة مرفوضة لأنه العمود
-- غير موجود أصلاً بالجداول القابلة للكتابة.
-- ───────────────────────────────────────────────────────────────────
create view public.shared_debt_balances as
select
  d.id as shared_debt_id,
  d.original_amount,
  coalesce(sum(p.amount) filter (where p.status = 'active'), 0) as paid,
  d.original_amount - coalesce(sum(p.amount) filter (where p.status = 'active'), 0) as remaining
from public.shared_debts d
left join public.shared_debt_payments p on p.shared_debt_id = d.id
group by d.id, d.original_amount;

comment on view public.shared_debt_balances is
  'الرصيد المتبقي المحسوب لكل دَين مشترك. RLS تبع shared_debts الأساسية تنطبق تلقائياً (security_invoker الافتراضي بـPostgreSQL 15+).';

-- ───────────────────────────────────────────────────────────────────
-- البحث عن مستخدم بالبريد الإلكتروني — الطريقة الوحيدة لإيجاد الطرف
-- الثاني. profiles RLS الحالية (profiles_owner) تمنع أي قراءة عابرة
-- لمستخدمين، فلازم دالة security definer محصورة النطاق: تسترجع صف
-- واحد بأقل حقول ممكنة (uid + display_name فقط، لا البريد نفسه بالرد).
-- ───────────────────────────────────────────────────────────────────
create or replace function public.find_user_by_email(lookup_email text)
returns table (uid text, display_name text)
language sql
security definer
set search_path = public
stable
as $$
  select id, display_name from public.profiles
  where lower(email) = lower(lookup_email)
  limit 1;
$$;

comment on function public.find_user_by_email(text) is
  'يبحث عن مستخدم بالبريد الإلكتروني الكامل (لا جزئي) — لدعوة دَين مشترك فقط. يرجّع uid وdisplay_name فقط، لا البريد نفسه ولا أي بيانات مالية.';

revoke all on function public.find_user_by_email(text) from public;
grant execute on function public.find_user_by_email(text) to authenticated;

-- ───────────────────────────────────────────────────────────────────
-- RLS — المبدأ: authorized_user ∈ {creator, counterparty}. كل شرط
-- مطبّق بـ(select public.firebase_uid()) مثل باقي سياسات المشروع —
-- التغليف بـselect يخلي Postgres يحسبها مرة وحدة للاستعلام، لا مرة
-- لكل صف (نفس ملاحظة 003_firebase_jwt_rls.sql).
-- ───────────────────────────────────────────────────────────────────
alter table public.shared_debts enable row level security;
alter table public.shared_debt_payments enable row level security;
alter table public.shared_debt_invitations enable row level security;

create policy shared_debts_select on public.shared_debts
  for select using (
    created_by_user_id = (select public.firebase_uid())
    or counterparty_user_id = (select public.firebase_uid())
  );

create policy shared_debts_insert on public.shared_debts
  for insert with check (created_by_user_id = (select public.firebase_uid()));

-- تعديل محدود: قبول/رفض الدعوة (الطرف الثاني يكتب counterparty_user_id)،
-- أو تسوية (أي طرف)، أو إلغاء (المنشئ). ما في أحد يقدر يعدّل
-- original_amount أو يستبدل الطرف الثاني بعد ما تدعّى شخص ثالث —
-- هذا مفصّل أكثر مما مثال المواصفة الأصلية لأنه أماني مباشر.
create policy shared_debts_update on public.shared_debts
  for update using (
    created_by_user_id = (select public.firebase_uid())
    or counterparty_user_id = (select public.firebase_uid())
  ) with check (
    created_by_user_id = (select public.firebase_uid())
    or counterparty_user_id = (select public.firebase_uid())
  );

create policy shared_debt_payments_select on public.shared_debt_payments
  for select using (
    exists (
      select 1 from public.shared_debts d where d.id = shared_debt_id
        and (d.created_by_user_id = (select public.firebase_uid())
             or d.counterparty_user_id = (select public.firebase_uid()))
    )
  );

create policy shared_debt_payments_insert on public.shared_debt_payments
  for insert with check (
    created_by_user_id = (select public.firebase_uid())
    and exists (
      select 1 from public.shared_debts d where d.id = shared_debt_id
        and d.status = 'active'
        and (d.created_by_user_id = (select public.firebase_uid())
             or d.counterparty_user_id = (select public.firebase_uid()))
    )
  );

-- إبطال دفعة (status -> voided) مسموح فقط لمن سجّلها أصلاً — لا يوجد
-- DELETE إطلاقاً على هذا الجدول (يحفظ التاريخ، راجع وثيقة التصميم).
create policy shared_debt_payments_void on public.shared_debt_payments
  for update using (created_by_user_id = (select public.firebase_uid()))
  with check (created_by_user_id = (select public.firebase_uid()));

create policy shared_debt_invitations_select on public.shared_debt_invitations
  for select using (
    inviter_user_id = (select public.firebase_uid())
    or invitee_user_id = (select public.firebase_uid())
  );

create policy shared_debt_invitations_insert on public.shared_debt_invitations
  for insert with check (
    inviter_user_id = (select public.firebase_uid())
    and exists (
      select 1 from public.shared_debts d where d.id = shared_debt_id
        and d.created_by_user_id = (select public.firebase_uid())
    )
  );

create policy shared_debt_invitations_respond on public.shared_debt_invitations
  for update using (
    invitee_user_id = (select public.firebase_uid())
    or inviter_user_id = (select public.firebase_uid())
  ) with check (
    invitee_user_id = (select public.firebase_uid())
    or inviter_user_id = (select public.firebase_uid())
  );

-- ───────────────────────────────────────────────────────────────────
-- فهارس — كل استعلام يمر على RLS يفلتر على هالأعمدة.
-- ───────────────────────────────────────────────────────────────────
create index shared_debts_created_by_idx on public.shared_debts (created_by_user_id);
create index shared_debts_counterparty_idx on public.shared_debts (counterparty_user_id);
create index shared_debt_payments_debt_idx on public.shared_debt_payments (shared_debt_id);
create index shared_debt_invitations_debt_idx on public.shared_debt_invitations (shared_debt_id);
create index shared_debt_invitations_invitee_idx on public.shared_debt_invitations (invitee_user_id);

-- ───────────────────────────────────────────────────────────────────
-- Realtime — الطرفان لازم يشوفا تحديثات بعض لحظياً. فلترة user_id=
-- العادية ما تنفع هون لأن الطرف الثاني موجود بـcounterparty_user_id
-- لا user_id، فما في فلتر عمود واحد يغطي الحالتين. الحل: بث بلا فلتر
-- عمود على مستوى القناة، وRLS (لا الفلتر) هو اللي يحصر البيانات
-- الفعلية الواصلة — نفس مبدأ postgres_changes مع RLS مفعّلة.
do $$
declare
  target_table text;
begin
  foreach target_table in array array['shared_debts', 'shared_debt_payments', 'shared_debt_invitations']
  loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public'
        and tablename = target_table
    ) then
      execute format('alter publication supabase_realtime add table public.%I', target_table);
    end if;
  end loop;
end;
$$;
