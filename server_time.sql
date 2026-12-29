-- Run once in Supabase SQL Editor: lets the page use the server's clock instead of the visitor's device clock.
create or replace function server_time() returns timestamptz language sql stable as $$select now()$$;
grant execute on function server_time() to anon,authenticated;
