create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  email text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.people (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  initials text not null default '',
  color_value integer not null default 0xffe3ecff,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, user_id)
);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  person_id uuid not null,
  note text not null default '',
  amount numeric(14, 2) not null check (amount > 0),
  date timestamptz not null,
  direction text not null check (direction in ('owedToMe', 'owedByMe')),
  kind text not null check (kind in ('debt', 'payment')),
  due_date timestamptz,
  reminder_at timestamptz,
  reminder_enabled boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (person_id, user_id) references public.people(id, user_id) on delete cascade
);

create table public.accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  type text not null check (type in ('cash', 'bank', 'wallet', 'savings', 'other')),
  currency text not null default 'JOD',
  opening_balance numeric(14, 2) not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, user_id)
);

create table public.finance_categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  icon_code integer not null,
  type text not null check (type in ('income', 'expense', 'both')),
  parent_id uuid,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, user_id),
  foreign key (parent_id, user_id) references public.finance_categories(id, user_id) on delete set null
);

create table public.finance_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  amount numeric(14, 2) not null check (amount > 0),
  type text not null check (type in ('income', 'expense', 'transfer', 'debt', 'payment')),
  category_id uuid not null,
  account_id uuid not null,
  date timestamptz not null,
  note text not null default '',
  to_account_id uuid,
  person_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (category_id, user_id) references public.finance_categories(id, user_id),
  foreign key (account_id, user_id) references public.accounts(id, user_id),
  foreign key (to_account_id, user_id) references public.accounts(id, user_id),
  foreign key (person_id, user_id) references public.people(id, user_id),
  check (type <> 'transfer' or to_account_id is not null)
);

create table public.bills (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  amount numeric(14, 2) not null check (amount > 0),
  due_date timestamptz not null,
  category_id uuid not null,
  account_id uuid not null,
  recurrence text check (recurrence in ('daily', 'weekly', 'monthly', 'yearly')),
  paid boolean not null default false,
  reminder_enabled boolean not null default false,
  note text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (category_id, user_id) references public.finance_categories(id, user_id),
  foreign key (account_id, user_id) references public.accounts(id, user_id)
);

create table public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  amount numeric(14, 2) not null check (amount > 0),
  next_payment timestamptz not null,
  category_id uuid not null,
  account_id uuid not null,
  recurrence text not null check (recurrence in ('daily', 'weekly', 'monthly', 'yearly')),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (category_id, user_id) references public.finance_categories(id, user_id),
  foreign key (account_id, user_id) references public.accounts(id, user_id)
);

create table public.budgets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  category_id uuid not null,
  amount numeric(14, 2) not null check (amount > 0),
  month timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (category_id, user_id) references public.finance_categories(id, user_id)
);

create table public.goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  target_amount numeric(14, 2) not null check (target_amount > 0),
  current_amount numeric(14, 2) not null default 0 check (current_amount >= 0),
  deadline timestamptz not null,
  description text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.entitlements (
  user_id uuid primary key references auth.users(id) on delete cascade,
  status text not null default 'inactive',
  product_id text,
  expires_at timestamptz,
  will_renew boolean not null default false,
  updated_at timestamptz not null default now()
);

do $$
declare
  table_name text;
begin
  foreach table_name in array array['profiles', 'people', 'transactions', 'accounts', 'finance_categories', 'finance_transactions', 'bills', 'subscriptions', 'budgets', 'goals', 'entitlements'] loop
    execute format('create trigger %I_updated_at before update on public.%I for each row execute function public.set_updated_at()', table_name, table_name);
  end loop;
end;
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, display_name, email)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', ''), coalesce(new.email, ''))
  on conflict (id) do update set email = excluded.email, updated_at = now();
  return new;
end;
$$;

create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.people enable row level security;
alter table public.transactions enable row level security;
alter table public.accounts enable row level security;
alter table public.finance_categories enable row level security;
alter table public.finance_transactions enable row level security;
alter table public.bills enable row level security;
alter table public.subscriptions enable row level security;
alter table public.budgets enable row level security;
alter table public.goals enable row level security;
alter table public.entitlements enable row level security;

create policy profiles_owner on public.profiles for all using (id = auth.uid()) with check (id = auth.uid());
create policy people_owner on public.people for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy transactions_owner on public.transactions for all using (user_id = auth.uid() and exists (select 1 from public.people p where p.id = person_id and p.user_id = auth.uid())) with check (user_id = auth.uid() and exists (select 1 from public.people p where p.id = person_id and p.user_id = auth.uid()));
create policy accounts_owner on public.accounts for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy categories_owner on public.finance_categories for all using (user_id = auth.uid()) with check (user_id = auth.uid() and (parent_id is null or exists (select 1 from public.finance_categories p where p.id = parent_id and p.user_id = auth.uid())));
create policy finance_transactions_owner on public.finance_transactions for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy bills_owner on public.bills for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy subscriptions_owner on public.subscriptions for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy budgets_owner on public.budgets for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy goals_owner on public.goals for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy entitlements_read_owner on public.entitlements for select using (user_id = auth.uid());

create index people_user_id_idx on public.people(user_id);
create index transactions_user_person_date_idx on public.transactions(user_id, person_id, date desc);
create index finance_transactions_user_date_idx on public.finance_transactions(user_id, date desc);