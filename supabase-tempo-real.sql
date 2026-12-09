-- Rode UMA vez no Supabase: SQL Editor > New query > Run.
-- Liga o tempo real da tabela de lançamentos (sem isso, os outros aparelhos não recebem a mudança na hora).

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'finance_data'
  ) then
    alter publication supabase_realtime add table public.finance_data;
  end if;
end $$;

alter table public.finance_data replica identity full;
