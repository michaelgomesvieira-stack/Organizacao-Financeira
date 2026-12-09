-- Rode UMA vez no Supabase: SQL Editor > New query > Run.
-- E-mail do administrador já preenchido: michaelgomesvieira@gmail.com

create table if not exists public.app_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  created_at timestamptz not null default now(),
  mensalidade date
);

alter table public.app_users enable row level security;

drop policy if exists "ver proprio ou admin" on public.app_users;
create policy "ver proprio ou admin" on public.app_users for select
  using (auth.uid() = user_id or lower(auth.jwt() ->> 'email') = 'michaelgomesvieira@gmail.com');

drop policy if exists "criar proprio" on public.app_users;
create policy "criar proprio" on public.app_users for insert
  with check (auth.uid() = user_id and mensalidade is null);

drop policy if exists "admin atualiza" on public.app_users;
create policy "admin atualiza" on public.app_users for update
  using (lower(auth.jwt() ->> 'email') = 'michaelgomesvieira@gmail.com')
  with check (lower(auth.jwt() ->> 'email') = 'michaelgomesvieira@gmail.com');

-- Traz os usuários que já existem hoje (ex.: os 2 cadastrados)
insert into public.app_users (user_id, email, created_at)
select id, email, created_at from auth.users
on conflict (user_id) do nothing;
