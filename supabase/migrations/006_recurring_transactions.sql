-- قواعد تكرار — تُدار عبر saveMeta مثل templates/budgets، لأن عددها
-- محدود بطبيعته (قلّة قواعد لكل مستخدم). العمليات الفعلية المتولّدة
-- منها بتُكتب كصفوف عادية بجدول finance_transactions، بمعرّف حتمي
-- (SHA-256 من ruleId+date) لا عشوائي، حتى إعادة التوليد ما تكرّرها.
create table public.recurring_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id text not null,
  name text not null check (length(trim(name)) > 0),
  amount numeric(14, 2) not null check (amount > 0),
  type text not null check (type in ('income', 'expense', 'transfer', 'debt', 'payment')),
  category_id uuid not null,
  account_id uuid not null,
  recurrence text not null check (recurrence in ('daily', 'weekly', 'monthly', 'yearly')),
  start_date timestamptz not null,
  end_date timestamptz,
  note text not null default '',
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (end_date is null or end_date >= start_date),
  foreign key (category_id, user_id) references public.finance_categories(id, user_id),
  foreign key (account_id, user_id) references public.accounts(id, user_id)
);

create trigger recurring_transactions_updated_at before update on public.recurring_transactions
  for each row execute function public.set_updated_at();

alter table public.recurring_transactions enable row level security;

create policy recurring_transactions_owner on public.recurring_transactions
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));

create index if not exists recurring_transactions_user_id_idx on public.recurring_transactions (user_id);
