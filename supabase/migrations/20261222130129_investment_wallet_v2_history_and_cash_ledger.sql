create table public.finance_wallets (
 user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
 version uuid not null default gen_random_uuid(),
 portfolio jsonb not null default '{"positions":[],"events":[],"goal":0,"snapshots":[]}'::jsonb,
 constraint wallet_shape check(jsonb_typeof(portfolio)='object' and jsonb_typeof(portfolio->'positions')='array' and jsonb_typeof(portfolio->'events')='array' and jsonb_typeof(portfolio->'snapshots')='array' and jsonb_typeof(portfolio->'goal')='number' and octet_length(portfolio::text)<=8000000)
);
alter table public.finance_wallets enable row level security;
revoke all on public.finance_wallets from public,anon,authenticated;
grant select,insert on public.finance_wallets to authenticated;
grant update(version,portfolio) on public.finance_wallets to authenticated;
create policy own_wallet on public.finance_wallets for all to authenticated using ((select auth.uid())=user_id and (select public.of_active())) with check ((select auth.uid())=user_id and (select public.of_active()));
lock table public.finance_investments in share row exclusive mode;
insert into public.finance_wallets(user_id,portfolio)
select user_id,jsonb_build_object('positions',jsonb_agg(to_jsonb(i)-'user_id'-'version' order by id),'events','[]'::jsonb,'goal',0,'snapshots','[]'::jsonb)
from public.finance_investments i group by user_id;
-- The old table remains available as an unchanged archive. Prevent outdated tabs from writing to the old format.
create function public.of_wallet_legacy_guard() returns trigger language plpgsql security invoker set search_path='' as $$
begin
 if current_user in ('authenticated','anon') then raise exception 'Atualize o aplicativo para usar a nova carteira.'; end if;
 if tg_op='DELETE' then return old; end if;
 return new;
end $$;
revoke execute on function public.of_wallet_legacy_guard() from public,anon,authenticated;
create trigger wallet_legacy_readonly before insert or update or delete on public.finance_investments for each row execute function public.of_wallet_legacy_guard();
