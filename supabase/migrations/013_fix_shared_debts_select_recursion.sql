-- ═══════════════════════════════════════════════════════════════════
-- إصلاح: إرسال أي دعوة كان يفشل بـ"infinite recursion detected in
-- policy for relation shared_debt_invitations" (code 42P17).
--
-- العطل: shared_debts_select (012) تتحقق من shared_debt_invitations
-- (شرط "عندي دعوة pending لهالدَّين") داخل subquery. لكن
-- shared_debt_invitations_insert (010) نفسها تتحقق من shared_debts
-- (شرط "أنا منشئ هالدَّين") داخل subquery. Postgres بيرفض هالحلقة
-- بين سياستي RLS لجدولين مختلفين بيحتاجوا بعض، حتى لو كل شرط لحاله
-- منطقي وصحيح — قيد معروف بـPostgres RLS، مش خطأ بالمنطق نفسه.
--
-- اكتُشف بتجربة حية فعلية: إرسال دعوة من شاشة تفاصيل دَين على
-- Pixel 6 فشل مباشرة بهالخطأ.
--
-- الحل: تفكيك الحلقة بدالة security definer تتجاوز RLS داخلياً —
-- نفس أسلوب find_inviter_name (012) و find_user_by_email (009).
-- الدالة تتحقق من شرط "دعوة pending للمستخدم الحالي على هالدَّين"
-- بلا ما تُقيَّم كجزء من تقييم RLS تبع shared_debts نفسها، فما في
-- حلقة.
-- ═══════════════════════════════════════════════════════════════════

create or replace function public.has_pending_invitation_to(debt_id uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1 from public.shared_debt_invitations i
    where i.shared_debt_id = debt_id
      and i.status = 'pending'
      and i.invitee_user_id = (select public.firebase_uid())
  );
$$;

comment on function public.has_pending_invitation_to(uuid) is
  'يتحقق (بتجاوز RLS داخلياً) من وجود دعوة pending للمستخدم الحالي على دَين معيّن — يكسر حلقة RLS بين shared_debts وshared_debt_invitations.';

revoke all on function public.has_pending_invitation_to(uuid) from public;
grant execute on function public.has_pending_invitation_to(uuid) to authenticated;

drop policy if exists shared_debts_select on public.shared_debts;
create policy shared_debts_select on public.shared_debts
  for select using (
    created_by_user_id = (select public.firebase_uid())
    or counterparty_user_id = (select public.firebase_uid())
    or public.has_pending_invitation_to(id)
  );
