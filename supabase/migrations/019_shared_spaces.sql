-- ═══════════════════════════════════════════════════════════════════
-- المساحات المشتركة (8a) — دفتر ذمّة جماعي بين N أعضاء (رحلة، سكن
-- مشترك، عائلة...). كل مصروف يُقسَّم لحظة إضافته، والتسوية المبسّطة
-- (simplifyDebts، الحساب Dart لا SQL) تُشتق دائماً من الأرصدة الصافية.
--
-- نفس المبدأ المعماري لـ010/017: لا service-role، كل قاعدة أمان RLS
-- أو trigger أو دالة security definer محصورة النطاق. الفرق الجوهري
-- عن الدَّين/الإيجار المشترك (طرفان فقط): هون N عضواً، فعضوية المساحة
-- جدول منفصل (`shared_space_members`) لا عمودين ثابتين.
-- ═══════════════════════════════════════════════════════════════════

-- ───────────────────────────────────────────────────────────────────
-- shared_spaces
-- ───────────────────────────────────────────────────────────────────
create table public.shared_spaces (
  id uuid primary key default gen_random_uuid(),
  created_by_user_id text not null,
  name text not null,
  kind text not null default 'other' check (kind in ('trip', 'flat', 'family', 'friends', 'project', 'other')),
  mode text not null default 'splitAndSettle' check (mode in ('splitAndSettle', 'sharedPot')),
  start_date date,
  end_date date,
  budget numeric(14, 2) check (budget is null or budget > 0),
  currency text not null default 'JOD',
  archived boolean not null default false,
  invite_code text unique,
  invite_expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.shared_spaces is
  'مساحة مشتركة واحدة — شروط عامة فقط (اسم، نوع، مدة، ميزانية). العضوية والمصاريف بجداول منفصلة.';

create trigger shared_spaces_set_updated_at
  before update on public.shared_spaces
  for each row execute function public.set_updated_at();

-- ───────────────────────────────────────────────────────────────────
-- shared_space_members — عضو واحد لكل صف. الضيوف (بلا حساب eventual)
-- ما ينضاف هون أبداً — هم محليون فقط عند اللي دعاهم حتى يقبلوا ويصيروا
-- أعضاء حقيقيين، تماماً متل بند "الضيف" بوثيقة التصميم.
-- ───────────────────────────────────────────────────────────────────
create table public.shared_space_members (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.shared_spaces(id) on delete cascade,
  user_id text not null,
  display_name text not null default '',
  status text not null default 'active' check (status in ('invited', 'active', 'left')),
  is_admin boolean not null default false,
  pot_target_amount numeric(14, 2) check (pot_target_amount is null or pot_target_amount > 0),
  joined_at timestamptz not null default now(),
  unique (space_id, user_id)
);

comment on table public.shared_space_members is
  'عضوية مساحة — صف واحد لكل مستخدم فعلي بمساحة معيّنة. الضيوف بلا حساب لا يظهرون هون أبداً.';

-- عضوية المستخدم الحالي بمساحة — security definer لكسر حلقات RLS
-- (نفس درس 013/017) وللاستعمال بسياسات باقي الجداول والتخزين.
create or replace function public.space_membership(space uuid)
returns table (member_id uuid, is_admin boolean)
language sql
security definer
set search_path = public
stable
as $$
  select m.id, m.is_admin
  from public.shared_space_members m
  where m.space_id = space
    and m.user_id = (select public.firebase_uid())
    and m.status = 'active';
$$;

revoke all on function public.space_membership(uuid) from public;
grant execute on function public.space_membership(uuid) to authenticated;

create or replace function public.is_space_member(space uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (select 1 from public.space_membership(space));
$$;

revoke all on function public.is_space_member(uuid) from public;
grant execute on function public.is_space_member(uuid) to authenticated;

create or replace function public.is_space_admin(space uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (select 1 from public.space_membership(space) where is_admin);
$$;

revoke all on function public.is_space_admin(uuid) from public;
grant execute on function public.is_space_admin(uuid) to authenticated;

-- ───────────────────────────────────────────────────────────────────
-- shared_space_expenses — مصروف واحد. الدافعون والحصص كـjsonb
-- (member_id → مبلغ) لا جداول فرعية: عدد الأعضاء صغير دائماً (2–15)،
-- وقراءة/كتابة مصروف كامل بصف واحد أبسط من join معقّد بلا فائدة حقيقية.
-- ───────────────────────────────────────────────────────────────────
create table public.shared_space_expenses (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.shared_spaces(id) on delete cascade,
  title text not null,
  amount numeric(14, 2) not null check (amount > 0),
  date date not null,
  category text not null default 'other',
  split_type text not null default 'equal' check (split_type in ('equal', 'exact', 'shares', 'forEveryoneElse')),
  payers jsonb not null default '{}'::jsonb,
  shares jsonb not null default '{}'::jsonb,
  is_gift boolean not null default false,
  created_by text not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index shared_space_expenses_space on public.shared_space_expenses (space_id, date desc) where deleted_at is null;

create trigger shared_space_expenses_set_updated_at
  before update on public.shared_space_expenses
  for each row execute function public.set_updated_at();

-- ───────────────────────────────────────────────────────────────────
-- shared_space_pot_entries — حركة صندوق واحدة (S10).
-- ───────────────────────────────────────────────────────────────────
create table public.shared_space_pot_entries (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.shared_spaces(id) on delete cascade,
  member_id uuid not null references public.shared_space_members(id) on delete cascade,
  type text not null check (type in ('deposit', 'withdrawal')),
  amount numeric(14, 2) not null check (amount > 0),
  note text not null default '',
  date date not null default current_date,
  created_by text not null,
  created_at timestamptz not null default now()
);

create index shared_space_pot_entries_space on public.shared_space_pot_entries (space_id, created_at desc);

-- ───────────────────────────────────────────────────────────────────
-- shared_space_settlements — تسوية مؤكَّدة فعلاً (S8). خطة التحويلات
-- المقترحة نفسها لا تُخزَّن أبداً — تُشتق دائماً بالعميل من الأرصدة.
-- ───────────────────────────────────────────────────────────────────
create table public.shared_space_settlements (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.shared_spaces(id) on delete cascade,
  from_member_id uuid not null references public.shared_space_members(id) on delete cascade,
  to_member_id uuid not null references public.shared_space_members(id) on delete cascade,
  amount numeric(14, 2) not null check (amount > 0),
  method text,
  note text not null default '',
  confirmed_by text not null,
  confirmed_at timestamptz not null default now(),
  check (from_member_id <> to_member_id)
);

create index shared_space_settlements_space on public.shared_space_settlements (space_id, confirmed_at desc);

-- ───────────────────────────────────────────────────────────────────
-- RLS — كل الجداول محصورة بعضوية المساحة فقط.
-- ───────────────────────────────────────────────────────────────────
alter table public.shared_spaces enable row level security;
alter table public.shared_space_members enable row level security;
alter table public.shared_space_expenses enable row level security;
alter table public.shared_space_pot_entries enable row level security;
alter table public.shared_space_settlements enable row level security;

create policy shared_spaces_select on public.shared_spaces
  for select using (public.is_space_member(id));

create policy shared_spaces_insert on public.shared_spaces
  for insert with check (created_by_user_id = (select public.firebase_uid()));

create policy shared_spaces_update on public.shared_spaces
  for update using (public.is_space_admin(id)) with check (public.is_space_admin(id));

create policy shared_space_members_select on public.shared_space_members
  for select using (public.is_space_member(space_id));

-- المنشئ يضيف نفسه أول عضو (مشرف) مباشرة بعد إنشاء المساحة؛ أي عضو
-- تالٍ يُضاف فقط عبر accept_space_invite (security definer تحت).
create policy shared_space_members_insert_creator on public.shared_space_members
  for insert with check (
    user_id = (select public.firebase_uid())
    and exists (select 1 from public.shared_spaces s where s.id = space_id and s.created_by_user_id = user_id)
  );

create policy shared_space_members_update on public.shared_space_members
  for update using (public.is_space_admin(space_id) or user_id = (select public.firebase_uid()))
  with check (public.is_space_admin(space_id) or user_id = (select public.firebase_uid()));

create policy shared_space_expenses_select on public.shared_space_expenses
  for select using (public.is_space_member(space_id));

create policy shared_space_expenses_insert on public.shared_space_expenses
  for insert with check (public.is_space_member(space_id) and created_by = (select public.firebase_uid()));

-- تعديل/حذف ناعم لمن أنشأ المصروف أو أي مشرف — نفس صلاحية تعديل
-- الفاتورة بميزة المنشأة.
create policy shared_space_expenses_update on public.shared_space_expenses
  for update using (public.is_space_member(space_id) and (created_by = (select public.firebase_uid()) or public.is_space_admin(space_id)))
  with check (public.is_space_member(space_id));

create policy shared_space_pot_select on public.shared_space_pot_entries
  for select using (public.is_space_member(space_id));

create policy shared_space_pot_insert on public.shared_space_pot_entries
  for insert with check (public.is_space_member(space_id) and created_by = (select public.firebase_uid()));

create policy shared_space_settlements_select on public.shared_space_settlements
  for select using (public.is_space_member(space_id));

-- أي عضو طرف بالتحويل (دافع أو مستلم) يقدر يؤكّده — نفس منطق تسوية
-- الدَّين المشترك (أي طرف يقدر يسوّي، بلا موافقة الطرفين v1).
create policy shared_space_settlements_insert on public.shared_space_settlements
  for insert with check (
    public.is_space_member(space_id)
    and confirmed_by = (select public.firebase_uid())
    and exists (
      select 1 from public.shared_space_members m
      where m.space_id = shared_space_settlements.space_id
        and m.user_id = (select public.firebase_uid())
        and m.id in (from_member_id, to_member_id)
    )
  );

-- ───────────────────────────────────────────────────────────────────
-- دورة الدعوة — نفس نمط accept_rent_invite (017)، بس تنشئ صف عضوية
-- جديد بدل تحديث عمود ثابت (N أعضاء لا طرف ثانٍ واحد).
-- ───────────────────────────────────────────────────────────────────

create or replace function public.get_space_invite(code text)
returns table (id uuid, name text, kind text, mode text, member_count bigint, creator_name text, invite_expires_at timestamptz)
language sql
security definer
set search_path = public
stable
as $$
  select s.id, s.name, s.kind, s.mode,
         (select count(*) from public.shared_space_members m where m.space_id = s.id and m.status = 'active'),
         coalesce((select p.display_name from public.profiles p where p.id = s.created_by_user_id), ''),
         s.invite_expires_at
  from public.shared_spaces s
  where upper(s.invite_code) = upper(trim(code))
    and (s.invite_expires_at is null or s.invite_expires_at > now())
    and not exists (
      select 1 from public.shared_space_members m
      where m.space_id = s.id and m.user_id = (select public.firebase_uid())
    )
  limit 1;
$$;

revoke all on function public.get_space_invite(text) from public;
grant execute on function public.get_space_invite(text) to authenticated;

create or replace function public.accept_space_invite(code text, display_name text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  me text := (select public.firebase_uid());
  target_space uuid;
begin
  if me is null then
    raise exception 'سجّل الدخول أولاً';
  end if;
  select id into target_space
    from public.shared_spaces
   where upper(invite_code) = upper(trim(code))
     and (invite_expires_at is null or invite_expires_at > now());
  if target_space is null then
    raise exception 'الدعوة غير صالحة أو انتهت صلاحيتها' using errcode = 'P0002';
  end if;
  insert into public.shared_space_members (space_id, user_id, display_name, status, is_admin)
  values (target_space, me, coalesce(nullif(trim(display_name), ''), ''), 'active', false)
  on conflict (space_id, user_id) do update set status = 'active';
  return target_space;
end;
$$;

revoke all on function public.accept_space_invite(text, text) from public;
grant execute on function public.accept_space_invite(text, text) to authenticated;

-- عضو يترك مساحة بنفسه — لا يحذف أي مصروف أو حركة سابقة، فقط يوقف
-- عضويته (نفس مبدأ leave_rent_contract بـ018).
create or replace function public.leave_shared_space(space uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.shared_space_members
     set status = 'left'
   where space_id = space and user_id = (select public.firebase_uid()) and status = 'active';
end;
$$;

revoke all on function public.leave_shared_space(uuid) from public;
grant execute on function public.leave_shared_space(uuid) to authenticated;

-- ───────────────────────────────────────────────────────────────────
-- المرفقات (صور الفواتير المقسومة) — نفس نمط rent-files (017).
-- ───────────────────────────────────────────────────────────────────
insert into storage.buckets (id, name, public)
values ('space-files', 'space-files', false)
on conflict (id) do nothing;

create or replace function public.space_file_space(object_name text)
returns uuid
language sql
immutable
as $$
  select case
    when split_part(object_name, '/', 1) ~ '^[0-9a-f-]{36}$' then split_part(object_name, '/', 1)::uuid
    else null
  end;
$$;

create policy space_files_select on storage.objects
  for select using (bucket_id = 'space-files' and public.is_space_member(public.space_file_space(name)));

create policy space_files_insert on storage.objects
  for insert with check (bucket_id = 'space-files' and public.is_space_member(public.space_file_space(name)));

-- ───────────────────────────────────────────────────────────────────
-- Realtime
-- ───────────────────────────────────────────────────────────────────
alter publication supabase_realtime add table public.shared_spaces;
alter publication supabase_realtime add table public.shared_space_members;
alter publication supabase_realtime add table public.shared_space_expenses;
alter publication supabase_realtime add table public.shared_space_pot_entries;
alter publication supabase_realtime add table public.shared_space_settlements;
