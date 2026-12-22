lock table public.finance_investments,public.finance_wallets in share row exclusive mode;
do $$
begin
 if exists (
  with old as (select user_id,jsonb_agg(to_jsonb(i)-'user_id'-'version' order by id) as positions from public.finance_investments i group by user_id),
  current as (select user_id,portfolio,(select coalesce(jsonb_agg(x order by x->>'id'),'[]'::jsonb) from jsonb_array_elements(portfolio->'positions') x) positions from public.finance_wallets)
  select 1 from current full join old using(user_id) where coalesce(current.positions,'[]'::jsonb) is distinct from coalesce(old.positions,'[]'::jsonb) or coalesce(jsonb_array_length(portfolio->'events'),0)>0 or coalesce((portfolio->>'goal')::numeric,0)<>0
 ) then raise exception 'A carteira foi alterada depois da migração. Preservar alterações antes da reversão.';end if;
end $$;
alter table public.finance_investments disable trigger wallet_legacy_readonly;
create or replace function public.of_wallet_legacy_guard() returns trigger language plpgsql security invoker set search_path='' as $$
begin
 if current_user in ('authenticated','anon') then raise exception 'Atualize a página para carregar a versão atual da carteira.'; end if;
 if tg_op='DELETE' then return old; end if;
 return new;
end $$;
create trigger wallet_v2_archived before insert or update or delete on public.finance_wallets for each row execute function public.of_wallet_legacy_guard();