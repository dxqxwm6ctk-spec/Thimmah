-- سجل التدقيق كان يخزّن الجملة المعروضة جاهزة بالعربي (`summary`)،
-- فكان السطر بيضل بلغة وقت كتابته للأبد — مستخدم بدّل للإنجليزي
-- بيشوف سجلاً عربياً، وبالعكس.
--
-- الحل: نخزّن الحدث كرمز ثابت (`event`) + قيمه (`args`)، والجملة
-- تُبنى وقت العرض حسب لغة الواجهة (`lib/core/audit/audit_summary.dart`).
--
-- **حذف `summary` مباشرة بلا ترحيل**: التطبيق لسه ما أُطلق وما فيه
-- بيانات حقيقية بالسجل. لو كان فيه، كان لازم عمود انتقالي وترحيل
-- تدريجي بدل حذف فوري.
alter table public.audit_log drop column summary;

alter table public.audit_log
  add column event text not null default 'transactionUpdated',
  add column args jsonb not null default '{}'::jsonb;

-- القيم المسموحة = `AuditEvent` بـ`lib/core/audit/audit_entry.dart`.
-- أي رمز جديد لازم ينضاف هون وهناك معاً.
alter table public.audit_log
  add constraint audit_log_event_check check (event in (
    'personCreated', 'personRenamed', 'personDeleted',
    'debtCreated', 'paymentRecorded', 'debtSettled',
    'accountCreated',
    'transactionCreated', 'transactionUpdated', 'transactionDeleted',
    'recurringRuleCreated', 'recurringRuleDeleted'
  ));

-- الافتراضي كان بس لتمرير الأعمدة الموجودة وقت التعديل؛ الكتابات
-- الجديدة لازم تمرّر الحدث صراحة.
alter table public.audit_log alter column event drop default;
