-- سجل تدقيق — يسجّل إنشاء/تعديل/حذف/تسوية/تسديد على السجلّات المالية
-- والديون. **إضافة فقط**: ما في سياسة UPDATE ولا DELETE للعميل إطلاقاً
-- (نفس نمط entitlements بـ003) — حتى لو تطبيق معدَّل حاول يمحي أو
-- يبدّل سطراً بسجله، RLS بترفض. القراءة فقط لصاحب السجل.
--
-- المحتوى (action, entityType, entityId, summary) بيكتبه العميل مباشرة
-- عند كل عملية موجودة أصلاً بالتطبيق — مو عبر trigger. هذا قرار مقصود:
-- الالتقاط بمستوى التطبيق قادر يسجّل سياقاً مفهوماً ("تسوية حساب" لا
-- مجرّد "INSERT على finance_transactions")، والحماية الحقيقية (منع
-- التلاعب) بتيجي من سياسات RLS أدناه لا من مكان الكتابة.
create table public.audit_log (
  id uuid primary key default gen_random_uuid(),
  user_id text not null,
  action text not null check (action in ('created', 'updated', 'deleted', 'settled', 'reconciled')),
  entity_type text not null,
  entity_id text not null,
  summary text not null check (length(trim(summary)) > 0),
  metadata jsonb,
  created_at timestamptz not null default now()
);

alter table public.audit_log enable row level security;

create policy audit_log_read_owner on public.audit_log
  for select
  using (user_id = (select public.firebase_uid()));

create policy audit_log_insert_owner on public.audit_log
  for insert
  with check (user_id = (select public.firebase_uid()));

create index if not exists audit_log_user_id_created_at_idx on public.audit_log (user_id, created_at desc);
