-- Execute no Supabase > SQL Editor.
create table if not exists public.finance_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  rows jsonb not null default '[]'::jsonb,
  initial_balance numeric(14,2) not null default 0,
  updated_at timestamptz not null default now()
);
alter table public.finance_data enable row level security;
drop policy if exists "Cada usuário lê seus próprios dados" on public.finance_data;
create policy "Cada usuário lê seus próprios dados" on public.finance_data for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Cada usuário cria seus próprios dados" on public.finance_data;
create policy "Cada usuário cria seus próprios dados" on public.finance_data for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Cada usuário altera seus próprios dados" on public.finance_data;
create policy "Cada usuário altera seus próprios dados" on public.finance_data for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
do $$
begin
  alter publication supabase_realtime add table public.finance_data;
exception when duplicate_object then null;
when undefined_object then create publication supabase_realtime for table public.finance_data;
end $$;
