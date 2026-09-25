-- ═══════════════════════════════════════════════════════════════════
-- إشعارات push حقيقية للعقد المشترك (7a) — نفس بنية 015 بالضبط:
-- trigger يستدعي Edge Function shared-rent-notify عبر pg_net، ومفتاح
-- service_role يُقرأ من Vault وقت التنفيذ فقط (لا يُكتب هون أبداً).
--
-- الأحداث (الطرف الآخر فقط يُبلَّغ — لا أحد يستلم إشعاراً عن فعله هو):
--   shared_rent_contracts  قبول الدعوة، طلب تصحيح، إيقاف المشاركة
--   shared_rent_payments   إبلاغ بدفع، تسجيل دفعة، تأكيد، «لم يصلني»
--   shared_rent_requests   طلب جديد، ردّ على طلب (تغيّر الحالة)
--
-- الفاعل = `public.firebase_uid()` داخل الـtrigger نفسه — يعمل حتى
-- داخل دوال security definer (accept_rent_invite...) لأن `auth.jwt()`
-- تقرأ مطالبات الطلب الأصلي لا هوية مالك الدالة.
-- ═══════════════════════════════════════════════════════════════════

create extension if not exists pg_net;

create or replace function public.notify_shared_rent_event()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  service_key text;
  function_url text := 'https://guemijdeysdcrwceljeg.supabase.co/functions/v1/shared-rent-notify';
  event text;
  contract uuid;
  details jsonb := '{}'::jsonb;
begin
  if tg_table_name = 'shared_rent_contracts' then
    contract := new.id;
    if old.tenant_user_id is null and new.tenant_user_id is not null then
      event := 'invite_accepted';
    elsif new.correction_note is not null and new.correction_note is distinct from old.correction_note then
      event := 'invite_flagged';
      details := jsonb_build_object('note', new.correction_note);
    elsif new.status = 'stopped' and old.status = 'active' then
      event := 'sharing_stopped';
    end if;
  elsif tg_table_name = 'shared_rent_payments' then
    contract := new.contract_id;
    details := jsonb_build_object('period', new.period, 'amount', new.amount, 'payment_id', new.id);
    if tg_op = 'INSERT' then
      event := case new.status when 'reported' then 'payment_reported' when 'confirmed' then 'payment_recorded' end;
    elsif new.status is distinct from old.status then
      event := case new.status when 'confirmed' then 'payment_confirmed' when 'rejected' then 'payment_rejected' end;
    end if;
  elsif tg_table_name = 'shared_rent_requests' then
    contract := new.contract_id;
    details := jsonb_build_object('request_id', new.id, 'kind', new.kind, 'status', new.status, 'reply', new.reply, 'description', left(new.description, 200), 'created_by', new.created_by, 'payload', new.payload);
    if tg_op = 'INSERT' then
      event := 'request_created';
    elsif new.status is distinct from old.status then
      event := 'request_updated';
    end if;
  end if;

  if event is null then
    return new;
  end if;

  select decrypted_secret into service_key
    from vault.decrypted_secrets
    where name = 'service_role_key';

  if service_key is null then
    -- نفس سلوك 015: غياب السر ما يوقف العملية نفسها — التحديث يظهر
    -- داخل التطبيق عند الفتح/السحب للتحديث بغض النظر.
    raise warning 'notify_shared_rent_event: service_role_key not found in vault.decrypted_secrets — push notification skipped';
    return new;
  end if;

  perform net.http_post(
    url := function_url,
    body := jsonb_build_object(
      'event', event,
      'contract_id', contract,
      'actor_user_id', (select public.firebase_uid()),
      'details', details
    ),
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || service_key
    ),
    timeout_milliseconds := 5000
  );

  return new;
end;
$$;

comment on function public.notify_shared_rent_event() is
  'يستدعي Edge Function shared-rent-notify بعد أحداث العقد المشترك المهمّة (قبول، دفعات، طلبات). security definer للوصول لـvault.decrypted_secrets فقط.';

revoke all on function public.notify_shared_rent_event() from public;

drop trigger if exists shared_rent_contracts_notify on public.shared_rent_contracts;
create trigger shared_rent_contracts_notify
  after update on public.shared_rent_contracts
  for each row execute function public.notify_shared_rent_event();

drop trigger if exists shared_rent_payments_notify on public.shared_rent_payments;
create trigger shared_rent_payments_notify
  after insert or update on public.shared_rent_payments
  for each row execute function public.notify_shared_rent_event();

drop trigger if exists shared_rent_requests_notify on public.shared_rent_requests;
create trigger shared_rent_requests_notify
  after insert or update on public.shared_rent_requests
  for each row execute function public.notify_shared_rent_event();
