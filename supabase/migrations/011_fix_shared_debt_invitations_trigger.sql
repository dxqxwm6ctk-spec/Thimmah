-- ═══════════════════════════════════════════════════════════════════
-- إصلاح: قبول/رفض/إلغاء أي دعوة مشاركة كان يفشل بالكامل.
--
-- العطل: migration 010 أنشأت trigger على shared_debt_invitations
-- يستدعي set_updated_at() (نفس الدالة المستعملة على shared_debts
-- وshared_debt_payments)، لكن جدول shared_debt_invitations **ما
-- عنده عمود updated_at أصلاً** — فقط created_at/responded_at/
-- expires_at. أي UPDATE على الجدول (قبول، رفض، إلغاء) كان يرمي
-- مباشرة: "record new has no field updated_at" (code 42703)،
-- واكتُشف هذا بتجربة حية فعلية لقبول دعوة على قاعدة الإنتاج.
--
-- الحل: حذف الـtrigger، لا إضافة عمود عديم الفائدة. الجدول أصلاً
-- عنده responded_at اللي يسجّل نفس المعلومة (متى استُجيب للدعوة)
-- بشكل أدق من updated_at عام — إضافة عمود ثانٍ بلا أي مستهلك فعلي
-- له (لا القراءة ولا العرض) توسيع بلا فائدة.
-- ═══════════════════════════════════════════════════════════════════

drop trigger if exists shared_debt_invitations_set_updated_at on public.shared_debt_invitations;
