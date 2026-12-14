-- Puts back the 10 sessions from Doris Yuen's first package (12 sessions),
-- which were deleted when her package was renewed.
-- Dates and trainer are the same weekly placeholders originally loaded.
-- Run once in Supabase → SQL Editor. It refuses to run twice.

do $$
declare
  cid uuid;
  old_pkg packages%rowtype;
  newest timestamptz;
begin
  select id into cid from clients where first_name ilike 'doris' and last_name ilike 'yuen' limit 1;
  if cid is null then raise exception 'Doris Yuen not found'; end if;

  if (select count(*) from packages where client_id = cid) < 2 then
    raise exception 'Doris has only one package, nothing to restore';
  end if;

  select * into old_pkg from packages where client_id = cid order by created_at asc limit 1;
  select max(created_at) into newest from packages where client_id = cid;

  if exists (select 1 from sessions where client_id = cid and created_at < newest) then
    raise exception 'Doris already has sessions from before her newest package, not restoring again';
  end if;

  insert into sessions (client_id, date, trainer, notes, created_at)
  select cid, old_pkg.date + 1 + 7 * g, 'Amy Bailey', '', old_pkg.created_at
  from generate_series(0, 9) as g;
end $$;
