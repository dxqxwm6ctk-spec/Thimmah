-- ═══════════════════════════════════════════════════════════════════
-- ربط Edge Function shared-debt-notify تلقائياً بـtrigger على INSERT
-- بجدول shared_debt_invitations — الخطوة الثالثة والأخيرة من ثلاث
-- خطوات push الحقيقي (migration 014 خزّنت التوكنات، الدالة نفسها
-- منشورة بـsupabase/functions/shared-debt-notify).
--
-- **ليش SQL trigger لا Database Webhook من لوحة التحكم**: نفس الأثر
-- بالضبط (Database Webhooks هي أصلاً "غلاف مريح فوق trigger بيستعمل
-- pg_net" حسب توثيق Supabase الرسمي)، لكن قابل للتطبيق بـmigration
-- عادية بدل خطوة يدوية لازم تتكرر يدوياً على أي بيئة/مشروع جديد.
--
-- مفتاح service_role **ما يُكتب هون كنص صريح أبداً** — مخزَّن مسبقاً
-- بـSupabase Vault (`vault.create_secret`، مرة واحدة يدوياً خارج أي
-- migration أو ملف Git) تحت الاسم `service_role_key`، ودالة الـtrigger
-- تقرأه وقت التنفيذ فقط عبر `vault.decrypted_secrets`.
-- ═══════════════════════════════════════════════════════════════════

create extension if not exists pg_net;

create or replace function public.notify_shared_debt_invitation()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  service_key text;
  function_url text := 'https://guemijdeysdcrwceljeg.supabase.co/functions/v1/shared-debt-notify';
begin
  if new.status <> 'pending' then
    return new;
  end if;

  select decrypted_secret into service_key
    from vault.decrypted_secrets
    where name = 'service_role_key';

  if service_key is null then
    -- المفتاح ما اتخزّن بعد بـVault — ما لازم نوقف إدراج الدعوة نفسها
    -- لهالسبب (الإشعار داخل التطبيق بالعميل يضل يشتغل بغض النظر)،
    -- بس نسجّل تحذيراً واضحاً بسجلات القاعدة بدل فشل صامت تام.
    raise warning 'notify_shared_debt_invitation: service_role_key not found in vault.decrypted_secrets — push notification skipped';
    return new;
  end if;

  perform net.http_post(
    url := function_url,
    body := jsonb_build_object(
      'type', 'INSERT',
      'table', 'shared_debt_invitations',
      'schema', 'public',
      'record', jsonb_build_object(
        'id', new.id,
        'shared_debt_id', new.shared_debt_id,
        'inviter_user_id', new.inviter_user_id,
        'invitee_user_id', new.invitee_user_id,
        'status', new.status
      )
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

comment on function public.notify_shared_debt_invitation() is
  'يستدعي Edge Function shared-debt-notify (بعث push حقيقي) بعد كل INSERT بحالة pending على shared_debt_invitations. security definer لازمة للوصول لـvault.decrypted_secrets، محصورة بقراءة سر واحد محدد بالاسم — لا صلاحية أوسع.';

-- Postgres يمنح EXECUTE لـPUBLIC تلقائياً لأي دالة جديدة — بما إنها
-- security definer، هاد يعني أي عميل (anon/authenticated) يقدر
-- يستدعيها مباشرة كـRPC عادية، برّا سياق trigger حقيقي (NEW فاضية).
-- نسحب الصلاحية العامة صراحة: يبقى استدعاؤها محصوراً بالـtrigger
-- نفسه (اللي بيشتغل بصلاحية مالك الجدول، لا PUBLIC).
revoke all on function public.notify_shared_debt_invitation() from public;

drop trigger if exists shared_debt_invitations_notify on public.shared_debt_invitations;
create trigger shared_debt_invitations_notify
  after insert on public.shared_debt_invitations
  for each row execute function public.notify_shared_debt_invitation();
