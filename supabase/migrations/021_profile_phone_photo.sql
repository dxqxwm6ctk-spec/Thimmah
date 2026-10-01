-- ═══════════════════════════════════════════════════════════════════
-- الملف الشخصي: رقم الهاتف وصورة الحساب.
--
-- الاسم متوفر أصلاً بـ`display_name`، والبريد بـ`email` — الحقل
-- الوحيد المفقود هو رقم الهاتف. وصورة الحساب: Google/Firebase بترجّع
-- `photoURL` مباشرة، لكن هذا رابط مؤقت عند بعض المزوّدين وما بينخزّن
-- تلقائياً — فبضيف `photo_path` لمسار الصورة المرفوعة لـSupabase
-- Storage لمّا يختار المستخدم صورة يدوياً (تختلف عن صورة جوجل).
-- ═══════════════════════════════════════════════════════════════════

alter table public.profiles
  add column if not exists phone text not null default '',
  add column if not exists photo_path text;

comment on column public.profiles.phone is 'رقم هاتف المستخدم — اختياري، يدخله يدوياً من شاشة الملف الشخصي.';
comment on column public.profiles.photo_path is 'مسار صورة الحساب داخل bucket avatars — null لو يستعمل صورة جوجل أو لا صورة إطلاقاً.';

-- ───────────────────────────────────────────────────────────────────
-- Bucket صور الحسابات — عام بالقراءة (تُعرض بأي مكان بالتطبيق برابط
-- ثابت بلا تجديد، عكس نمط `space-files` الخاص) وبالكتابة مقيّد
-- بمالك الصورة فقط. مسار الملف بيبلّش بـuid المستخدم (نفس نمط
-- rent-files/space-files) فسياسة الكتابة بتفحصه مباشرة بلا حاجة
-- لدالة مساعدة.
-- ───────────────────────────────────────────────────────────────────
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

create policy avatars_public_read on storage.objects
  for select using (bucket_id = 'avatars');

create policy avatars_owner_write on storage.objects
  for insert with check (bucket_id = 'avatars' and split_part(name, '/', 1) = (select public.firebase_uid()));

create policy avatars_owner_update on storage.objects
  for update using (bucket_id = 'avatars' and split_part(name, '/', 1) = (select public.firebase_uid()));

create policy avatars_owner_delete on storage.objects
  for delete using (bucket_id = 'avatars' and split_part(name, '/', 1) = (select public.firebase_uid()));
