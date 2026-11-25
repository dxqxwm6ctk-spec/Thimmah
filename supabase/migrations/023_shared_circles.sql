-- ═══════════════════════════════════════════════════════════════════
-- الجمعيات المشتركة — كل أعضاء الجمعية بيشوفوها على جهازهم: ترتيب
-- القبض، مين دفع بكل دور، ومين قبض.
--
-- نفس مبادئ 019 (المساحات): لا service-role، كل الأمان RLS ودوال
-- security definer محصورة. الفرق: بيانات الجمعية صغيرة (أعضاء + دفعات)
-- فمخزّنة كـjsonb بصف واحد (`payload`) بنفس شكل `SavingsCircle.toJson`
-- بالتطبيق، مع `version` لكشف التعديل المتزامن.
--
-- الصلاحيات:
--   • المنظّم (is_admin) بيعدّل كل شي (الإعدادات، الأعضاء، أي دفعة، القبض).
--   • العضو بيعلّم/بيلغي **دفعته هو بس** عبر set_circle_payment.
--   • كل عضو مربوط بخانة عضو واحدة داخل payload.members (member_id).
-- ═══════════════════════════════════════════════════════════════════

create table public.shared_circles (
  id uuid primary key default gen_random_uuid(),
  created_by_user_id text not null,
  payload jsonb not null,
  version integer not null default 1,
  invite_code text unique,
  invite_expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (jsonb_typeof(payload) = 'object'),
  check (jsonb_typeof(payload -> 'members') = 'array')
);

comment on table public.shared_circles is
  'جمعية مشتركة — payload بشكل SavingsCircle.toJson (اسم، دفعة، تكرار، أعضاء بترتيب القبض، دفعات، أدوار منتهية).';

create trigger shared_circles_set_updated_at
  before update on public.shared_circles
  for each row execute function public.set_updated_at();

create table public.shared_circle_members (
  id uuid primary key default gen_random_uuid(),
  circle_id uuid not null references public.shared_circles(id) on delete cascade,
  user_id text not null,
  -- معرّف خانة العضو داخل payload.members — null للمنظّم اللي مش عضو بالجمعية.
  member_id text,
  display_name text not null default '',
  status text not null default 'active' check (status in ('active', 'left')),
  is_admin boolean not null default false,
  joined_at timestamptz not null default now(),
  unique (circle_id, user_id)
);

-- خانة العضو الواحدة ما بيحجزها أكثر من مستخدم فعّال.
create unique index shared_circle_members_slot
  on public.shared_circle_members (circle_id, member_id)
  where member_id is not null and status = 'active';

comment on table public.shared_circle_members is
  'عضوية جمعية — مستخدم فعلي مربوط بخانة عضو بالـpayload.';

-- ───────────────────────────────────────────────────────────────────
-- دوال العضوية — security definer لكسر حلقات RLS (درس 013/019).
-- ───────────────────────────────────────────────────────────────────
create or replace function public.circle_membership(circle uuid)
returns table (membership_id uuid, member_id text, is_admin boolean)
language sql
security definer
set search_path = public
stable
as $$
  select m.id, m.member_id, m.is_admin
  from public.shared_circle_members m
  where m.circle_id = circle
    and m.user_id = (select public.firebase_uid())
    and m.status = 'active';
$$;

revoke all on function public.circle_membership(uuid) from public;
grant execute on function public.circle_membership(uuid) to authenticated;

create or replace function public.is_circle_member(circle uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (select 1 from public.circle_membership(circle));
$$;

revoke all on function public.is_circle_member(uuid) from public;
grant execute on function public.is_circle_member(uuid) to authenticated;

create or replace function public.is_circle_admin(circle uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (select 1 from public.circle_membership(circle) where is_admin);
$$;

revoke all on function public.is_circle_admin(uuid) from public;
grant execute on function public.is_circle_admin(uuid) to authenticated;

-- ───────────────────────────────────────────────────────────────────
-- RLS
-- ───────────────────────────────────────────────────────────────────
alter table public.shared_circles enable row level security;
alter table public.shared_circle_members enable row level security;

-- المنشئ بيشوف جمعيته حتى قبل صف عضويته: `insert … returning` بالتطبيق
-- وسياسة إضافة عضويته الأولى (تحت) بيقروا الصف قبل ما يصير عضو.
create policy shared_circles_select on public.shared_circles
  for select using (created_by_user_id = (select public.firebase_uid()) or public.is_circle_member(id));

create policy shared_circles_insert on public.shared_circles
  for insert with check (created_by_user_id = (select public.firebase_uid()));

create policy shared_circles_update on public.shared_circles
  for update using (public.is_circle_admin(id)) with check (public.is_circle_admin(id));

create policy shared_circles_delete on public.shared_circles
  for delete using (public.is_circle_admin(id));

create policy shared_circle_members_select on public.shared_circle_members
  for select using (public.is_circle_member(circle_id));

-- المنشئ بيضيف نفسه أول عضو (منظّم) مباشرة بعد الإنشاء؛ أي عضو تالٍ
-- بينضاف فقط عبر accept_circle_invite.
create policy shared_circle_members_insert_creator on public.shared_circle_members
  for insert with check (
    user_id = (select public.firebase_uid())
    and is_admin
    and exists (select 1 from public.shared_circles c where c.id = circle_id and c.created_by_user_id = user_id)
  );

-- ───────────────────────────────────────────────────────────────────
-- دفعة العضو لنفسه — بدون صلاحية تعديل باقي الجمعية.
-- ───────────────────────────────────────────────────────────────────
create or replace function public.set_circle_payment(circle uuid, round_index integer, paid boolean)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  my_member text;
  payment_key text;
  current_paid jsonb;
  new_version integer;
begin
  select member_id into my_member from public.circle_membership(circle);
  if my_member is null then
    raise exception 'أنت مش عضو بهالجمعية' using errcode = '42501';
  end if;
  if round_index < 0 or round_index >= (select jsonb_array_length(payload -> 'members') from public.shared_circles where id = circle) then
    raise exception 'رقم الدور غير صحيح' using errcode = '22023';
  end if;
  payment_key := round_index::text || ':' || my_member;

  select coalesce(payload -> 'paid', '[]'::jsonb) into current_paid
    from public.shared_circles where id = circle for update;

  -- نشيل المفتاح دايماً ثم نضيفه لو مدفوع — بلا تكرار.
  select coalesce(jsonb_agg(item), '[]'::jsonb) into current_paid
    from jsonb_array_elements(current_paid) item
   where item <> to_jsonb(payment_key);
  if paid then
    current_paid := current_paid || to_jsonb(payment_key);
  end if;

  update public.shared_circles
     set payload = jsonb_set(payload, '{paid}', current_paid),
         version = version + 1
   where id = circle
  returning version into new_version;
  return new_version;
end;
$$;

revoke all on function public.set_circle_payment(uuid, integer, boolean) from public;
grant execute on function public.set_circle_payment(uuid, integer, boolean) to authenticated;

-- ───────────────────────────────────────────────────────────────────
-- حفظ المنظّم مع كشف التعديل المتزامن — بيرجّع null لو النسخة تغيّرت
-- (عضو علّم دفعة بنفس اللحظة)، والتطبيق بيعيد التحميل ويطلب إعادة المحاولة.
-- ───────────────────────────────────────────────────────────────────
create or replace function public.save_shared_circle(circle uuid, new_payload jsonb, expected_version integer)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  new_version integer;
begin
  if not public.is_circle_admin(circle) then
    raise exception 'التعديل للمنظّم فقط' using errcode = '42501';
  end if;
  -- coalesce: مفتاح ناقص بيرجّع null، و`null <> 'array'` مش true فبيعدّي بلا رفض.
  if coalesce(jsonb_typeof(new_payload), '') <> 'object' or coalesce(jsonb_typeof(new_payload -> 'members'), '') <> 'array' then
    raise exception 'بيانات الجمعية غير صالحة' using errcode = '22023';
  end if;
  update public.shared_circles
     set payload = new_payload,
         version = version + 1
   where id = circle and version = expected_version
  returning version into new_version;

  -- عضو انحذفت خانته من الجمعية بيفقد ربطه (بيضل يشوفها كمراقب لحد ما يغادر).
  if new_version is not null then
    update public.shared_circle_members m
       set member_id = null
     where m.circle_id = circle
       and m.member_id is not null
       and not exists (
         select 1 from jsonb_array_elements(new_payload -> 'members') item
          where item ->> 'id' = m.member_id
       );
  end if;
  return new_version;
end;
$$;

revoke all on function public.save_shared_circle(uuid, jsonb, integer) from public;
grant execute on function public.save_shared_circle(uuid, jsonb, integer) to authenticated;

-- ───────────────────────────────────────────────────────────────────
-- الدعوة — المدعو بيختار أي عضو هو من القائمة (الخانات غير المحجوزة).
-- ───────────────────────────────────────────────────────────────────
create or replace function public.get_circle_invite(code text)
returns table (id uuid, name text, contribution numeric, frequency text, members jsonb, claimed jsonb, creator_name text)
language sql
security definer
set search_path = public
stable
as $$
  select c.id,
         c.payload ->> 'name',
         (c.payload ->> 'contribution')::numeric,
         c.payload ->> 'frequency',
         (select coalesce(jsonb_agg(jsonb_build_object('id', item ->> 'id', 'name', item ->> 'name')), '[]'::jsonb)
            from jsonb_array_elements(c.payload -> 'members') item),
         (select coalesce(jsonb_agg(m.member_id), '[]'::jsonb)
            from public.shared_circle_members m
           where m.circle_id = c.id and m.status = 'active' and m.member_id is not null),
         coalesce((select p.display_name from public.profiles p where p.id = c.created_by_user_id), '')
  from public.shared_circles c
  where upper(c.invite_code) = upper(trim(code))
    and (c.invite_expires_at is null or c.invite_expires_at > now())
  limit 1;
$$;

revoke all on function public.get_circle_invite(text) from public;
grant execute on function public.get_circle_invite(text) to authenticated;

create or replace function public.accept_circle_invite(code text, member_slot text, display_name text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  me text := (select public.firebase_uid());
  target uuid;
  target_payload jsonb;
begin
  if me is null then
    raise exception 'سجّل الدخول أولاً' using errcode = '42501';
  end if;
  select c.id, c.payload into target, target_payload
    from public.shared_circles c
   where upper(c.invite_code) = upper(trim(code))
     and (c.invite_expires_at is null or c.invite_expires_at > now());
  if target is null then
    raise exception 'الدعوة غير صالحة أو انتهت صلاحيتها' using errcode = 'P0002';
  end if;
  if not exists (select 1 from jsonb_array_elements(target_payload -> 'members') item where item ->> 'id' = member_slot) then
    raise exception 'العضو غير موجود بالجمعية' using errcode = '22023';
  end if;
  if exists (
    select 1 from public.shared_circle_members m
     where m.circle_id = target and m.member_id = member_slot and m.status = 'active' and m.user_id <> me
  ) then
    raise exception 'هذا العضو انضم من حساب ثاني' using errcode = '23505';
  end if;

  insert into public.shared_circle_members (circle_id, user_id, member_id, display_name, status, is_admin)
  values (target, me, member_slot, coalesce(nullif(trim(display_name), ''), ''), 'active', false)
  on conflict (circle_id, user_id) do update
    set member_id = excluded.member_id, status = 'active', display_name = excluded.display_name;
  return target;
end;
$$;

revoke all on function public.accept_circle_invite(text, text, text) from public;
grant execute on function public.accept_circle_invite(text, text, text) to authenticated;

create or replace function public.leave_shared_circle(circle uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.shared_circle_members
     set status = 'left', member_id = null
   where circle_id = circle and user_id = (select public.firebase_uid()) and status = 'active' and not is_admin;
end;
$$;

revoke all on function public.leave_shared_circle(uuid) from public;
grant execute on function public.leave_shared_circle(uuid) to authenticated;

-- ───────────────────────────────────────────────────────────────────
-- Realtime
-- ───────────────────────────────────────────────────────────────────
alter publication supabase_realtime add table public.shared_circles;
alter publication supabase_realtime add table public.shared_circle_members;
