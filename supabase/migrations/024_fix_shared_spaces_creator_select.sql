-- ═══════════════════════════════════════════════════════════════════
-- إصلاح: إنشاء مساحة مشتركة كان بينرفض من RLS.
--
-- سياسة القراءة بـ019 (`shared_spaces_select`) محصورة بالأعضاء، والمنشئ
-- لسا مش عضو لحظة الإنشاء:
--   1) `insert … returning` (SupabaseSharedSpaceRepository.createSpace
--      بيعمل `.insert().select().single()`) بيحتاج الصف الجديد يعدّي
--      سياسة القراءة ← "new row violates row-level security policy".
--   2) سياسة إضافة أول عضوية (`shared_space_members_insert_creator`)
--      بتقرأ shared_spaces لتتأكد إنه هو المنشئ ← الصف مخفي عنه ← رفض.
-- النتيجة: زر «شارك المساحة» كان يفشل دايماً. تحقّقنا منه على Postgres 16
-- بنفس السياسات.
--
-- الحل: المنشئ بيشوف مساحته دايماً (نفس 023 للجمعيات).
-- ═══════════════════════════════════════════════════════════════════

drop policy if exists shared_spaces_select on public.shared_spaces;

create policy shared_spaces_select on public.shared_spaces
  for select using (created_by_user_id = (select public.firebase_uid()) or public.is_space_member(id));
