create function public.of_valid_investment_aportes(value jsonb) returns boolean
language plpgsql immutable security invoker set search_path='' as $$
declare e jsonb; ids text[]:=array[]::text[]; n numeric; cumulative numeric:=0;
begin
 if jsonb_typeof(value) is distinct from 'array' or jsonb_array_length(value)>1000 then return false; end if;
 for e in select x from jsonb_array_elements(value) x loop
  if jsonb_typeof(e) is distinct from 'object'
     or jsonb_typeof(e->'id') is distinct from 'string'
     or not coalesce((e->>'id') ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',false)
     or (e->>'id')=any(ids)
     or jsonb_typeof(e->'amount') is distinct from 'number'
     or jsonb_typeof(e->'date') is distinct from 'string'
     or not coalesce((e->>'date') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$',false)
     or (e->>'date')::date < date '1900-01-01'
     or not coalesce((e->>'source') in ('saldo','externo'),false)
     then return false; end if;
  n:=(e->>'amount')::numeric;
  if n<=0 or n>99999999999 or n<>trunc(n) then return false; end if;
  cumulative:=cumulative+n;
  if cumulative>4503599627370495 then return false;end if;
  ids:=array_append(ids,e->>'id');
 end loop;
 return true;
exception when others then return false;
end $$;
revoke execute on function public.of_valid_investment_aportes(jsonb) from public,anon;
grant execute on function public.of_valid_investment_aportes(jsonb) to authenticated;
alter table public.finance_investments add column aportes jsonb not null default '[]'::jsonb;
alter table public.finance_investments add constraint finance_investments_valid_aportes check(public.of_valid_investment_aportes(aportes));
grant update(aportes) on public.finance_investments to authenticated;