-- ═══════════════════════════════════════════════════════════════════
-- الإيجار المشترك (7a · «عقد واحد، يراه الطرفان»).
--
-- المؤجّر يشارك عقد إيجار مع المستأجر برمز دعوة. بعد الربط:
--   • المستأجر يُبلغ بالدفع ويرفق إثباتاً، والمؤجّر يؤكّد أو يرفض.
--   • الطلبات (صيانة، تأجيل دفعة، تجديد، تسوية تأمين) تجري داخل العقد.
--   • كل طرف يرى هذا العقد فقط — لا حساباته ولا عقاراته الأخرى.
--
-- نفس المبدأ المعماري لـ010_shared_debts.sql: لا service-role، كل
-- قاعدة أمان RLS أو trigger أو دالة security definer محصورة النطاق.
-- ═══════════════════════════════════════════════════════════════════

-- ───────────────────────────────────────────────────────────────────
-- shared_rent_contracts
-- ───────────────────────────────────────────────────────────────────
create table public.shared_rent_contracts (
  id uuid primary key default gen_random_uuid(),
  landlord_user_id text not null,
  tenant_user_id text,
  landlord_name text not null default '',
  tenant_name text not null default '',
  property_name text not null,
  property_type text not null default 'apartment',
  unit text not null default '',
  monthly_rent numeric(14, 2) not null check (monthly_rent > 0),
  currency text not null default 'JOD',
  start_date date not null,
  end_date date not null,
  due_day int not null default 1 check (due_day between 1 and 28),
  deposit numeric(14, 2) not null default 0 check (deposit >= 0),
  share_receipts boolean not null default true,
  share_contract_file boolean not null default true,
  allow_payment_reports boolean not null default true,
  allow_requests boolean not null default true,
  auto_send_receipt boolean not null default true,
  contract_file_path text,
  -- ملاحظة المستأجر لما يضغط «المعلومات غير صحيحة» بدل القبول (V2).
  correction_note text,
  invite_code text unique,
  invite_expires_at timestamptz,
  status text not null default 'pending' check (status in ('pending', 'active', 'stopped', 'closed')),
  linked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (end_date > start_date),
  check (tenant_user_id is null or tenant_user_id <> landlord_user_id)
);

comment on table public.shared_rent_contracts is
  'عقد إيجار مشترك بين مؤجّر ومستأجر. نسخة الشروط المتفق عليها فقط — لا حسابات ولا بيانات مالية أخرى لأي طرف.';

create trigger shared_rent_contracts_set_updated_at
  before update on public.shared_rent_contracts
  for each row execute function public.set_updated_at();

-- ───────────────────────────────────────────────────────────────────
-- عضوية العقد — security definer لكسر حلقات RLS بين الجداول (نفس درس
-- 013_fix_shared_debts_select_recursion.sql) وللاستعمال بسياسات Storage.
-- ───────────────────────────────────────────────────────────────────
create or replace function public.rent_contract_role(contract uuid)
returns text
language sql
security definer
set search_path = public
stable
as $$
  select case
    when c.landlord_user_id = (select public.firebase_uid()) then 'landlord'
    when c.tenant_user_id = (select public.firebase_uid()) and c.status in ('active', 'stopped', 'closed') then 'tenant'
    else null
  end
  from public.shared_rent_contracts c
  where c.id = contract;
$$;

revoke all on function public.rent_contract_role(uuid) from public;
grant execute on function public.rent_contract_role(uuid) to authenticated;

-- ───────────────────────────────────────────────────────────────────
-- shared_rent_payments — إبلاغ المستأجر وتأكيد المؤجّر
-- ───────────────────────────────────────────────────────────────────
create table public.shared_rent_payments (
  id uuid primary key default gen_random_uuid(),
  contract_id uuid not null references public.shared_rent_contracts(id) on delete cascade,
  period date not null,
  amount numeric(14, 2) not null check (amount > 0),
  method text,
  reference text not null default '',
  proof_path text,
  reported_by text not null,
  status text not null default 'reported' check (status in ('reported', 'confirmed', 'rejected')),
  receipt_number text,
  paid_at timestamptz,
  idempotency_key text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  confirmed_at timestamptz,
  unique (contract_id, idempotency_key)
);

create index shared_rent_payments_contract on public.shared_rent_payments (contract_id, period);

create trigger shared_rent_payments_set_updated_at
  before update on public.shared_rent_payments
  for each row execute function public.set_updated_at();

-- ───────────────────────────────────────────────────────────────────
-- shared_rent_requests — صيانة، تأجيل، تجديد، تسوية تأمين، أخرى
-- ───────────────────────────────────────────────────────────────────
create table public.shared_rent_requests (
  id uuid primary key default gen_random_uuid(),
  contract_id uuid not null references public.shared_rent_contracts(id) on delete cascade,
  created_by text not null,
  kind text not null check (kind in ('maintenance', 'postpone', 'renewal', 'deposit', 'other')),
  description text not null default '',
  priority text not null default 'normal' check (priority in ('normal', 'urgent')),
  status text not null default 'open' check (status in ('open', 'in_progress', 'done', 'accepted', 'rejected', 'countered', 'disputed')),
  payload jsonb not null default '{}'::jsonb,
  reply text not null default '',
  photo_paths text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  responded_at timestamptz
);

create index shared_rent_requests_contract on public.shared_rent_requests (contract_id, created_at desc);

create trigger shared_rent_requests_set_updated_at
  before update on public.shared_rent_requests
  for each row execute function public.set_updated_at();

-- الرد على طلب يغيّر الحالة/الرد فقط — نوع الطلب ومنشئه وعقده ثابتة.
-- الحمولة يعدّلها منشئ الطلب فقط، باستثناء مفاتيح الرد المعروفة
-- (counter_rent للتفاوض على التجديد، disputed_index للاعتراض على بند).
create or replace function public.guard_shared_rent_request_update()
returns trigger
language plpgsql
as $$
begin
  if new.kind <> old.kind or new.created_by <> old.created_by or new.contract_id <> old.contract_id then
    raise exception 'لا يمكن تعديل نوع الطلب أو منشئه';
  end if;
  if new.payload is distinct from old.payload
     and old.created_by <> (select public.firebase_uid())
     and (new.payload - 'counter_rent' - 'disputed_index') is distinct from (old.payload - 'counter_rent' - 'disputed_index') then
    raise exception 'لا يمكن تعديل تفاصيل طلب أنشأه الطرف الآخر';
  end if;
  return new;
end;
$$;

create trigger shared_rent_requests_guard_update
  before update on public.shared_rent_requests
  for each row execute function public.guard_shared_rent_request_update();

-- ───────────────────────────────────────────────────────────────────
-- RLS
-- ───────────────────────────────────────────────────────────────────
alter table public.shared_rent_contracts enable row level security;
alter table public.shared_rent_payments enable row level security;
alter table public.shared_rent_requests enable row level security;

create policy shared_rent_contracts_select on public.shared_rent_contracts
  for select using (
    landlord_user_id = (select public.firebase_uid())
    or tenant_user_id = (select public.firebase_uid())
  );

create policy shared_rent_contracts_insert on public.shared_rent_contracts
  for insert with check (
    landlord_user_id = (select public.firebase_uid())
    and tenant_user_id is null
    and status = 'pending'
  );

-- المؤجّر وحده يعدّل الشروط والصلاحيات مباشرة. المستأجر يمرّ عبر
-- الدوال تحت (قبول الدعوة، قبول التجديد، الموافقة على التأمين).
create policy shared_rent_contracts_update on public.shared_rent_contracts
  for update using (landlord_user_id = (select public.firebase_uid()))
  with check (landlord_user_id = (select public.firebase_uid()));

create policy shared_rent_payments_select on public.shared_rent_payments
  for select using (public.rent_contract_role(contract_id) is not null);

-- المستأجر يُبلغ (reported) فقط، وفقط لو المؤجّر سمح بالإبلاغ.
-- المؤجّر يسجّل دفعة مؤكّدة مباشرة لما يستلم بنفسه.
create policy shared_rent_payments_insert on public.shared_rent_payments
  for insert with check (
    reported_by = (select public.firebase_uid())
    and (
      (public.rent_contract_role(contract_id) = 'landlord' and status = 'confirmed')
      or (
        public.rent_contract_role(contract_id) = 'tenant'
        and status = 'reported'
        and exists (
          select 1 from public.shared_rent_contracts c
          where c.id = contract_id and c.allow_payment_reports and c.status = 'active'
        )
      )
    )
  );

-- التأكيد/الرفض للمؤجّر وحده.
create policy shared_rent_payments_update on public.shared_rent_payments
  for update using (public.rent_contract_role(contract_id) = 'landlord')
  with check (public.rent_contract_role(contract_id) = 'landlord');

create policy shared_rent_requests_select on public.shared_rent_requests
  for select using (public.rent_contract_role(contract_id) is not null);

-- التجديد وتسوية التأمين يقترحها المؤجّر؛ الصيانة والتأجيل والأخرى
-- يرسلها المستأجر (لو الطلبات مسموحة).
create policy shared_rent_requests_insert on public.shared_rent_requests
  for insert with check (
    created_by = (select public.firebase_uid())
    and status = 'open'
    and (
      (kind in ('renewal', 'deposit') and public.rent_contract_role(contract_id) = 'landlord')
      or (
        kind in ('maintenance', 'postpone', 'other')
        and public.rent_contract_role(contract_id) = 'tenant'
        and exists (
          select 1 from public.shared_rent_contracts c
          where c.id = contract_id and c.allow_requests and c.status = 'active'
        )
      )
    )
  );

create policy shared_rent_requests_update on public.shared_rent_requests
  for update using (public.rent_contract_role(contract_id) is not null)
  with check (public.rent_contract_role(contract_id) is not null);

-- ───────────────────────────────────────────────────────────────────
-- دورة الدعوة
-- ───────────────────────────────────────────────────────────────────

-- معاينة الدعوة قبل القبول (V2) — حقول الشروط فقط.
create or replace function public.get_rent_invite(code text)
returns table (
  id uuid, landlord_name text, property_name text, unit text,
  monthly_rent numeric, start_date date, end_date date, due_day int,
  deposit numeric, created_at timestamptz, invite_expires_at timestamptz
)
language sql
security definer
set search_path = public
stable
as $$
  select c.id, c.landlord_name, c.property_name, c.unit, c.monthly_rent,
         c.start_date, c.end_date, c.due_day, c.deposit, c.created_at, c.invite_expires_at
  from public.shared_rent_contracts c
  where upper(c.invite_code) = upper(trim(code))
    and c.status = 'pending'
    and c.tenant_user_id is null
    and (c.invite_expires_at is null or c.invite_expires_at > now())
    and c.landlord_user_id <> (select public.firebase_uid())
  limit 1;
$$;

revoke all on function public.get_rent_invite(text) from public;
grant execute on function public.get_rent_invite(text) to authenticated;

create or replace function public.accept_rent_invite(code text, display_name text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  me text := (select public.firebase_uid());
  contract_id uuid;
begin
  if me is null then
    raise exception 'سجّل الدخول أولاً';
  end if;
  update public.shared_rent_contracts c
     set tenant_user_id = me,
         tenant_name = coalesce(nullif(trim(display_name), ''), c.tenant_name),
         status = 'active',
         linked_at = now(),
         invite_code = null,
         invite_expires_at = null
   where upper(c.invite_code) = upper(trim(code))
     and c.status = 'pending'
     and c.tenant_user_id is null
     and (c.invite_expires_at is null or c.invite_expires_at > now())
     and c.landlord_user_id <> me
  returning c.id into contract_id;
  if contract_id is null then
    raise exception 'الدعوة غير صالحة أو انتهت صلاحيتها' using errcode = 'P0002';
  end if;
  return contract_id;
end;
$$;

revoke all on function public.accept_rent_invite(text, text) from public;
grant execute on function public.accept_rent_invite(text, text) to authenticated;

-- «المعلومات غير صحيحة» — يرجع الدعوة للمؤجّر مع ملاحظة بدل رفض نهائي.
create or replace function public.flag_rent_invite(code text, note text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.shared_rent_contracts c
     set invite_code = null,
         invite_expires_at = null,
         correction_note = left(coalesce(nullif(trim(note), ''), 'المعلومات غير صحيحة'), 280)
   where upper(c.invite_code) = upper(trim(code))
     and c.status = 'pending'
     and c.tenant_user_id is null
     and c.landlord_user_id <> (select public.firebase_uid());
end;
$$;

revoke all on function public.flag_rent_invite(text, text) from public;
grant execute on function public.flag_rent_invite(text, text) to authenticated;

-- المستأجر يفكّ الربط (V9) — نفس أثر «إيقاف المشاركة» عند المؤجّر:
-- لا يُحذف شيء، فقط يتوقف التحديث بين الطرفين.
create or replace function public.leave_rent_contract(contract uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.shared_rent_contracts
     set status = 'stopped'
   where id = contract
     and tenant_user_id = (select public.firebase_uid())
     and status = 'active';
end;
$$;

revoke all on function public.leave_rent_contract(uuid) from public;
grant execute on function public.leave_rent_contract(uuid) to authenticated;

-- المستأجر يقبل عرض التجديد (V7) — يحدّث شروط العقد ذرّياً.
create or replace function public.accept_rent_renewal(request uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  r public.shared_rent_requests;
  new_end date;
begin
  select * into r from public.shared_rent_requests where id = request for update;
  if r.id is null or r.kind <> 'renewal' or r.status not in ('open', 'countered') then
    raise exception 'طلب التجديد غير موجود أو مغلق';
  end if;
  if public.rent_contract_role(r.contract_id) is distinct from 'tenant' then
    raise exception 'قبول التجديد للمستأجر فقط';
  end if;
  new_end := ((r.payload ->> 'start')::date + make_interval(months => (r.payload ->> 'months')::int) - interval '1 day')::date;
  update public.shared_rent_contracts
     set monthly_rent = (r.payload ->> 'rent')::numeric,
         end_date = new_end,
         deposit = coalesce((r.payload ->> 'deposit')::numeric, deposit)
   where id = r.contract_id;
  update public.shared_rent_requests
     set status = 'accepted', responded_at = now()
   where id = request;
end;
$$;

revoke all on function public.accept_rent_renewal(uuid) from public;
grant execute on function public.accept_rent_renewal(uuid) to authenticated;

-- المستأجر يوافق على تسوية التأمين (V8) — يُغلق العقد عند الطرفين.
create or replace function public.approve_rent_deposit(request uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  r public.shared_rent_requests;
begin
  select * into r from public.shared_rent_requests where id = request for update;
  if r.id is null or r.kind <> 'deposit' or r.status not in ('open', 'disputed') then
    raise exception 'التسوية غير موجودة أو مغلقة';
  end if;
  if public.rent_contract_role(r.contract_id) is distinct from 'tenant' then
    raise exception 'الموافقة على التسوية للمستأجر فقط';
  end if;
  update public.shared_rent_requests set status = 'accepted', responded_at = now() where id = request;
  update public.shared_rent_contracts set status = 'closed' where id = r.contract_id;
end;
$$;

revoke all on function public.approve_rent_deposit(uuid) from public;
grant execute on function public.approve_rent_deposit(uuid) to authenticated;

-- ───────────────────────────────────────────────────────────────────
-- المرفقات (إثبات الدفع، صور الصيانة، ملف العقد) — مسار كل ملف يبدأ
-- بمعرّف العقد: rent-files/<contract_id>/<file>. العضوية بالعقد هي
-- الصلاحية الوحيدة للقراءة والرفع.
-- ───────────────────────────────────────────────────────────────────
insert into storage.buckets (id, name, public)
values ('rent-files', 'rent-files', false)
on conflict (id) do nothing;

create or replace function public.rent_file_contract(object_name text)
returns uuid
language sql
immutable
as $$
  select case
    when split_part(object_name, '/', 1) ~ '^[0-9a-f-]{36}$' then split_part(object_name, '/', 1)::uuid
    else null
  end;
$$;

create policy rent_files_select on storage.objects
  for select using (
    bucket_id = 'rent-files'
    and public.rent_contract_role(public.rent_file_contract(name)) is not null
  );

create policy rent_files_insert on storage.objects
  for insert with check (
    bucket_id = 'rent-files'
    and public.rent_contract_role(public.rent_file_contract(name)) is not null
  );
