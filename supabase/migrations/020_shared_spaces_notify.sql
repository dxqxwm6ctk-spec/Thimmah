-- ═══════════════════════════════════════════════════════════════════
-- إشعارات push حقيقية للمساحات المشتركة (8a) — نفس بنية 018 بالضبط:
-- trigger يستدعي Edge Function shared-space-notify عبر pg_net، ومفتاح
-- service_role يُقرأ من Vault وقت التنفيذ فقط.
--
-- الفرق عن shared_rent (طرفان): هون N عضواً، فالمستلمون كل الأعضاء
-- عدا الفاعل نفسه — تحسبهم الدالة (Edge Function) من shared_space_members،
-- لا الـtrigger (تبسيط: الـtrigger يمرّر الحدث والفاعل فقط).
-- ═══════════════════════════════════════════════════════════════════

create extension if not exists pg_net;

create or replace function public.notify_shared_space_event()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  service_key text;
  function_url text := 'https://guemijdeysdcrwceljeg.supabase.co/functions/v1/shared-space-notify';
  event text;
  target_space uuid;
  actor text;
  details jsonb := '{}'::jsonb;
begin
  if tg_table_name = 'shared_space_members' then
    target_space := new.space_id;
    actor := new.user_id;
    if tg_op = 'INSERT' and new.status = 'active' then
      event := 'member_joined';
      details := jsonb_build_object('display_name', new.display_name);
    end if;
  elsif tg_table_name = 'shared_space_expenses' then
    target_space := new.space_id;
    actor := new.created_by;
    details := jsonb_build_object('title', new.title, 'amount', new.amount, 'is_gift', new.is_gift);
    if tg_op = 'INSERT' then
      event := 'expense_added';
    end if;
  elsif tg_table_name = 'shared_space_settlements' then
    target_space := new.space_id;
    actor := new.confirmed_by;
    details := jsonb_build_object('amount', new.amount, 'from_member_id', new.from_member_id, 'to_member_id', new.to_member_id);
    if tg_op = 'INSERT' then
      event := 'settlement_confirmed';
    end if;
  end if;

  if event is null then
    return new;
  end if;

  select decrypted_secret into service_key
    from vault.decrypted_secrets
    where name = 'service_role_key';

  if service_key is null then
    raise warning 'notify_shared_space_event: service_role_key not found in vault.decrypted_secrets — push notification skipped';
    return new;
  end if;

  perform net.http_post(
    url := function_url,
    body := jsonb_build_object('event', event, 'space_id', target_space, 'actor_user_id', actor, 'details', details),
    headers := jsonb_build_object('Content-Type', 'application/json', 'Authorization', 'Bearer ' || service_key),
    timeout_milliseconds := 5000
  );

  return new;
end;
$$;

comment on function public.notify_shared_space_event() is
  'يستدعي Edge Function shared-space-notify بعد أحداث المساحة المهمّة (عضو جديد، مصروف، تسوية). security definer للوصول لـvault.decrypted_secrets فقط.';

revoke all on function public.notify_shared_space_event() from public;

drop trigger if exists shared_space_members_notify on public.shared_space_members;
create trigger shared_space_members_notify
  after insert on public.shared_space_members
  for each row execute function public.notify_shared_space_event();

drop trigger if exists shared_space_expenses_notify on public.shared_space_expenses;
create trigger shared_space_expenses_notify
  after insert on public.shared_space_expenses
  for each row execute function public.notify_shared_space_event();

drop trigger if exists shared_space_settlements_notify on public.shared_space_settlements;
create trigger shared_space_settlements_notify
  after insert on public.shared_space_settlements
  for each row execute function public.notify_shared_space_event();
