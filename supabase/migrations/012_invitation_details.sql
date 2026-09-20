-- ═══════════════════════════════════════════════════════════════════
-- إظهار تفاصيل حقيقية على بطاقة الدعوة الواردة: اسم المُرسِل ومبلغ
-- الدَّين ووصفه — بدل بطاقة عمياء "دعوة لمشاركة دَين" بلا أي سياق.
--
-- المشكلة: shared_debts_select الحالية (010) تسمح بقراءة الصف فقط
-- لمن هو created_by_user_id أو counterparty_user_id فعلياً — والمدعو
-- (invitee) لسا ما انربط بـcounterparty_user_id (هذا بالضبط بيصير
-- عند القبول، لا قبله). فالمدعو ما يقدر يقرأ shared_debts نفسها ولا
-- يعرف اسم من دعاه، قبل ما يقبل بشكل أعمى.
--
-- الحل جزءان، كلاهما محصور بحالة "دعوة معلّقة موجّهة لي فعلاً" —
-- لا فتح باب عام لتصفح دُيون/مستخدمين آخرين:
-- ═══════════════════════════════════════════════════════════════════

-- 1) توسيع القراءة: المدعو يقدر يقرأ shared_debts فقط لو عنده دعوة
--    pending فعلية لنفس الصف. لا يفتح أي دَين آخر لنفس المُرسِل.
drop policy if exists shared_debts_select on public.shared_debts;
create policy shared_debts_select on public.shared_debts
  for select using (
    created_by_user_id = (select public.firebase_uid())
    or counterparty_user_id = (select public.firebase_uid())
    or exists (
      select 1 from public.shared_debt_invitations i
      where i.shared_debt_id = id
        and i.status = 'pending'
        and i.invitee_user_id = (select public.firebase_uid())
    )
  );

-- 2) اسم المُرسِل: دالة أضيق من find_user_by_email (009) — تاخذ uid
--    مُرسِل وترجّع اسمه **فقط** لو عند المستدعي دعوة pending فعلية
--    منه. ما تسمح بحث حر عن أي مستخدم بالـuid، بعكس find_user_by_email
--    اللي بالبريد وبلا هالقيد (لأنها لبدء دعوة جديدة، لا لعرض دعوة
--    وصلت أصلاً).
create or replace function public.find_inviter_name(inviter_uid text)
returns text
language sql
security definer
set search_path = public
stable
as $$
  select p.display_name from public.profiles p
  where p.id = inviter_uid
    and exists (
      select 1 from public.shared_debt_invitations i
      where i.inviter_user_id = inviter_uid
        and i.status = 'pending'
        and i.invitee_user_id = (select public.firebase_uid())
    )
  limit 1;
$$;

comment on function public.find_inviter_name(text) is
  'اسم مُرسِل دعوة معلّقة موجّهة للمستدعي فعلاً — لا بحث حر عن أي مستخدم.';

revoke all on function public.find_inviter_name(text) from public;
grant execute on function public.find_inviter_name(text) to authenticated;
