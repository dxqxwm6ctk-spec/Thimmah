-- Firebase Authentication owns identity in this project. Supabase stores the
-- Firebase UID as text and must not reference Supabase auth.users.
drop policy if exists profiles_owner on public.profiles;
drop policy if exists people_owner on public.people;
drop policy if exists transactions_owner on public.transactions;
drop policy if exists accounts_owner on public.accounts;
drop policy if exists categories_owner on public.finance_categories;
drop policy if exists finance_transactions_owner on public.finance_transactions;
drop policy if exists bills_owner on public.bills;
drop policy if exists subscriptions_owner on public.subscriptions;
drop policy if exists budgets_owner on public.budgets;
drop policy if exists goals_owner on public.goals;
drop policy if exists entitlements_read_owner on public.entitlements;

do $$
declare
  constraint_record record;
begin
  for constraint_record in
    select
      n.nspname as schema_name,
      c.relname as table_name,
      con.conname as constraint_name
    from pg_constraint con
    join pg_class c on c.oid = con.conrelid
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relname in (
        'profiles', 'people', 'transactions', 'accounts',
        'finance_categories', 'finance_transactions', 'bills',
        'subscriptions', 'budgets', 'goals', 'entitlements'
      )
      and con.contype = 'f'
  loop
    execute format(
      'alter table %I.%I drop constraint %I',
      constraint_record.schema_name,
      constraint_record.table_name,
      constraint_record.constraint_name
    );
  end loop;
end;
$$;

alter table public.profiles alter column id type text using id::text;

alter table public.people alter column user_id type text using user_id::text;
alter table public.transactions alter column user_id type text using user_id::text;
alter table public.accounts alter column user_id type text using user_id::text;
alter table public.finance_categories alter column user_id type text using user_id::text;
alter table public.finance_transactions alter column user_id type text using user_id::text;
alter table public.bills alter column user_id type text using user_id::text;
alter table public.subscriptions alter column user_id type text using user_id::text;
alter table public.budgets alter column user_id type text using user_id::text;
alter table public.goals alter column user_id type text using user_id::text;
alter table public.entitlements alter column user_id type text using user_id::text;

alter table public.transactions
  add constraint transactions_person_owner_fk foreign key (person_id, user_id)
  references public.people(id, user_id) on delete cascade;

alter table public.finance_categories
  add constraint finance_categories_parent_owner_fk foreign key (parent_id, user_id)
  references public.finance_categories(id, user_id) on delete set null;

alter table public.finance_transactions
  add constraint finance_transactions_category_owner_fk foreign key (category_id, user_id)
  references public.finance_categories(id, user_id),
  add constraint finance_transactions_account_owner_fk foreign key (account_id, user_id)
  references public.accounts(id, user_id),
  add constraint finance_transactions_to_account_owner_fk foreign key (to_account_id, user_id)
  references public.accounts(id, user_id),
  add constraint finance_transactions_person_owner_fk foreign key (person_id, user_id)
  references public.people(id, user_id);

alter table public.bills
  add constraint bills_category_owner_fk foreign key (category_id, user_id)
  references public.finance_categories(id, user_id),
  add constraint bills_account_owner_fk foreign key (account_id, user_id)
  references public.accounts(id, user_id);

alter table public.subscriptions
  add constraint subscriptions_category_owner_fk foreign key (category_id, user_id)
  references public.finance_categories(id, user_id),
  add constraint subscriptions_account_owner_fk foreign key (account_id, user_id)
  references public.accounts(id, user_id);

alter table public.budgets
  add constraint budgets_category_owner_fk foreign key (category_id, user_id)
  references public.finance_categories(id, user_id);

create policy profiles_owner on public.profiles for all using (id = auth.uid()::text) with check (id = auth.uid()::text);
create policy people_owner on public.people for all using (user_id = auth.uid()::text) with check (user_id = auth.uid()::text);
create policy transactions_owner on public.transactions for all using (user_id = auth.uid()::text and exists (select 1 from public.people p where p.id = person_id and p.user_id = auth.uid()::text)) with check (user_id = auth.uid()::text and exists (select 1 from public.people p where p.id = person_id and p.user_id = auth.uid()::text));
create policy accounts_owner on public.accounts for all using (user_id = auth.uid()::text) with check (user_id = auth.uid()::text);
create policy categories_owner on public.finance_categories for all using (user_id = auth.uid()::text) with check (user_id = auth.uid()::text and (parent_id is null or exists (select 1 from public.finance_categories p where p.id = parent_id and p.user_id = auth.uid()::text)));
create policy finance_transactions_owner on public.finance_transactions for all using (user_id = auth.uid()::text) with check (user_id = auth.uid()::text);
create policy bills_owner on public.bills for all using (user_id = auth.uid()::text) with check (user_id = auth.uid()::text);
create policy subscriptions_owner on public.subscriptions for all using (user_id = auth.uid()::text) with check (user_id = auth.uid()::text);
create policy budgets_owner on public.budgets for all using (user_id = auth.uid()::text) with check (user_id = auth.uid()::text);
create policy goals_owner on public.goals for all using (user_id = auth.uid()::text) with check (user_id = auth.uid()::text);
create policy entitlements_read_owner on public.entitlements for select using (user_id = auth.uid()::text);