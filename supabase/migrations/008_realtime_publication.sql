-- ═══════════════════════════════════════════════════════════════════
-- تفعيل Realtime فعلياً على الجداول اللي بيشترك فيها العميل.
--
-- بلا هالملف، اشتراكات `postgres_changes` بـ`RealtimeSyncController`
-- (Sprint 8) ما بتستقبل أي حدث إطلاقاً — الاشتراك بالقناة بينجح ظاهرياً
-- بس ما في بث فعلي، لأن جدول ما ينضاف لـpublication `supabase_realtime`
-- ما بيصدر أحداث WAL لمشتركيه. هاد اكتُشف بالتحقق المباشر من قاعدة
-- بيانات الإنتاج أثناء معالجة تقرير الجاهزية للإنتاج: الـpublication
-- كانت موجودة بس فاضية من أي جدول.
--
-- **الجداول المختارة تحديداً**: نفس `peopleRealtimeTables` و
-- `financeRealtimeTables` بـ`lib/core/sync/realtime_sync_controller.dart`
-- — لا أكثر. إضافة جدول ما بيشترك فيه العميل (`entitlements`,
-- `audit_log`, `transactions`, `profiles`) بتوسّع سطح البث بلا فايدة.
--
-- **آمنة لإعادة التشغيل**: كل سطر بيتحقق أول إنه الجدول مش منضاف
-- أصلاً قبل ما يحاول يضيفه — لأن `alter publication ... add table`
-- بترمي خطأ لو الجدول موجود أصلاً بالـpublication (بعكس `create table
-- if not exists`، ما في صيغة `if not exists` لهالأمر بذاته).
-- ═══════════════════════════════════════════════════════════════════

do $$
declare
  target_table text;
begin
  foreach target_table in array array[
    'people',
    'accounts',
    'finance_categories',
    'finance_transactions',
    'bills',
    'subscriptions',
    'budgets',
    'goals',
    'templates',
    'recurring_transactions'
  ]
  loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public'
        and tablename = target_table
    ) then
      execute format('alter publication supabase_realtime add table public.%I', target_table);
    end if;
  end loop;
end;
$$;
