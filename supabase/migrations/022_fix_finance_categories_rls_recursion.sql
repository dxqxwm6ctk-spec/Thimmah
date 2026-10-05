-- Fix 42P17: categories_owner queried finance_categories from its own policy.
-- The composite parent_id/user_id foreign key already enforces parent ownership.
drop policy if exists categories_owner on public.finance_categories;

create policy categories_owner on public.finance_categories
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));