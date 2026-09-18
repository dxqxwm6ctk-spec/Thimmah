-- قوالب عمليات جاهزة لإعادة الاستعمال — نفس نمط budgets/goals: عدد قليل،
-- بتنقرأ كلها مع بعض، تُدار عبر saveMeta لا upsertRecord.
create table public.templates (
  id uuid primary key default gen_random_uuid(),
  user_id text not null,
  name text not null check (length(trim(name)) > 0),
  amount numeric(14, 2) not null check (amount > 0),
  type text not null check (type in ('income', 'expense', 'transfer', 'debt', 'payment')),
  category_id uuid not null,
  account_id uuid not null,
  note text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (category_id, user_id) references public.finance_categories(id, user_id),
  foreign key (account_id, user_id) references public.accounts(id, user_id)
);

create trigger templates_updated_at before update on public.templates
  for each row execute function public.set_updated_at();

alter table public.templates enable row level security;

create policy templates_owner on public.templates
  for all
  using (user_id = (select public.firebase_uid()))
  with check (user_id = (select public.firebase_uid()));

create index if not exists templates_user_id_idx on public.templates (user_id);
