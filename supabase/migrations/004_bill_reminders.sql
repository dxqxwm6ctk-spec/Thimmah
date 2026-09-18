-- الفواتير كان فيها reminder_enabled بس بلا وقت فعلي للتذكير، فما كان
-- ممكن نجدول إشعاراً محلياً إلها. هذا نفس عمود reminder_at الموجود
-- أصلاً بجدول transactions (تذكيرات الديون) — نفس الفكرة، لفواتير المال.
alter table public.bills
  add column reminder_at timestamptz;
