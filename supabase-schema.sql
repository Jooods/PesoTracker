-- Run this entire script in Supabase SQL Editor.
-- Passwords are managed securely by Supabase Auth in auth.users.
-- public.useraccount stores the app profile only, linked by the same UUID.

create extension if not exists pgcrypto;

create table if not exists public.useraccount (
  userid uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  full_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  userid uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(trim(title)) between 1 and 100),
  description text,
  amount numeric(12,2) not null check (amount > 0),
  type_fixed_dynamic text not null check (type_fixed_dynamic in ('fixed','dynamic')),
  expense_date date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.salary (
  id uuid primary key default gen_random_uuid(),
  userid uuid not null references auth.users(id) on delete cascade,
  salary_month date not null check (salary_month = date_trunc('month', salary_month)::date),
  amount numeric(12,2) not null check (amount >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (userid, salary_month)
);

create index if not exists expenses_user_date_idx on public.expenses(userid, expense_date);
create index if not exists salary_user_month_idx on public.salary(userid, salary_month);

create or replace function public.set_updated_at()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists useraccount_set_updated_at on public.useraccount;
create trigger useraccount_set_updated_at before update on public.useraccount
for each row execute function public.set_updated_at();
drop trigger if exists expenses_set_updated_at on public.expenses;
create trigger expenses_set_updated_at before update on public.expenses
for each row execute function public.set_updated_at();
drop trigger if exists salary_set_updated_at on public.salary;
create trigger salary_set_updated_at before update on public.salary
for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.useraccount (userid, email, full_name)
  values (new.id, new.email, coalesce(new.raw_user_meta_data ->> 'full_name', ''))
  on conflict (userid) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute function public.handle_new_user();

alter table public.useraccount enable row level security;
alter table public.expenses enable row level security;
alter table public.salary enable row level security;

revoke all on table public.useraccount from anon;
revoke all on table public.expenses from anon;
revoke all on table public.salary from anon;
grant select, insert, update, delete on table public.useraccount to authenticated;
grant select, insert, update, delete on table public.expenses to authenticated;
grant select, insert, update, delete on table public.salary to authenticated;

-- Re-running is safe because policies are dropped first.
drop policy if exists "Users read own account" on public.useraccount;
drop policy if exists "Users insert own account" on public.useraccount;
drop policy if exists "Users update own account" on public.useraccount;
drop policy if exists "Users delete own account" on public.useraccount;
create policy "Users read own account" on public.useraccount for select to authenticated using ((select auth.uid()) = userid);
create policy "Users insert own account" on public.useraccount for insert to authenticated with check ((select auth.uid()) = userid);
create policy "Users update own account" on public.useraccount for update to authenticated using ((select auth.uid()) = userid) with check ((select auth.uid()) = userid);
create policy "Users delete own account" on public.useraccount for delete to authenticated using ((select auth.uid()) = userid);

drop policy if exists "Users read own expenses" on public.expenses;
drop policy if exists "Users insert own expenses" on public.expenses;
drop policy if exists "Users update own expenses" on public.expenses;
drop policy if exists "Users delete own expenses" on public.expenses;
create policy "Users read own expenses" on public.expenses for select to authenticated using ((select auth.uid()) = userid);
create policy "Users insert own expenses" on public.expenses for insert to authenticated with check ((select auth.uid()) = userid);
create policy "Users update own expenses" on public.expenses for update to authenticated using ((select auth.uid()) = userid) with check ((select auth.uid()) = userid);
create policy "Users delete own expenses" on public.expenses for delete to authenticated using ((select auth.uid()) = userid);

drop policy if exists "Users read own salary" on public.salary;
drop policy if exists "Users insert own salary" on public.salary;
drop policy if exists "Users update own salary" on public.salary;
drop policy if exists "Users delete own salary" on public.salary;
create policy "Users read own salary" on public.salary for select to authenticated using ((select auth.uid()) = userid);
create policy "Users insert own salary" on public.salary for insert to authenticated with check ((select auth.uid()) = userid);
create policy "Users update own salary" on public.salary for update to authenticated using ((select auth.uid()) = userid) with check ((select auth.uid()) = userid);
create policy "Users delete own salary" on public.salary for delete to authenticated using ((select auth.uid()) = userid);
