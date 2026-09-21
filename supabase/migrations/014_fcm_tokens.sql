-- ═══════════════════════════════════════════════════════════════════
-- تخزين توكنات FCM لكل جهاز — أساس إشعار push حقيقي لدعوات الدَّين
-- المشترك (وأي إشعار سحابي لاحق). قبل هالملف، PushNotificationService
-- بالعميل كانت تستقبل فقط — ما في أي مكان يخزّن التوكن حتى نقدر
-- نبعث له لاحقاً.
--
-- تصميم بسيط عمداً: صف واحد لكل توكن (لا لكل مستخدم) — نفس المستخدم
-- ممكن يكون عنده أكتر من جهاز، وكل جهاز إله توكن منفصل. `token` نفسه
-- مفتاح أساسي: تسجيل دخول ثاني بنفس الجهاز يستبدل الصف القديم
-- (upsert)، بلا تكرار.
-- ═══════════════════════════════════════════════════════════════════

create table public.fcm_tokens (
  token text primary key,
  user_id text not null,
  platform text not null check (platform in ('android', 'ios')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.fcm_tokens is
  'توكن FCM واحد لكل جهاز — تُستعمل من Edge Function shared-debt-notify لإرسال push حقيقي عند دعوة دَين مشترك. العميل يكتب توكنه هون بعد كل تسجيل دخول ناجح (راجع PushNotificationService.registerToken).';

create trigger fcm_tokens_set_updated_at
  before update on public.fcm_tokens
  for each row execute function public.set_updated_at();

alter table public.fcm_tokens enable row level security;

-- المستخدم يقدر يدير توكناته هو بس — لا قراءة ولا كتابة لتوكن مستخدم
-- تاني. الإرسال الفعلي (قراءة توكن المدعو لبعث إشعار له) يصير من
-- Edge Function بمفتاح service_role اللي يتجاوز RLS بحكم التصميم،
-- لا من العميل مباشرة.
create policy fcm_tokens_owner on public.fcm_tokens
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));

create index fcm_tokens_user_id_idx on public.fcm_tokens (user_id);
