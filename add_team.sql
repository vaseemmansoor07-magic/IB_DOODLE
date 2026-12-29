-- Run once in Supabase SQL Editor: stores the office bearers so the admin panel can edit them.
create table if not exists team(id bigserial primary key,yr int check(yr between 1 and 4),role text check(length(role) between 1 and 60),name text check(length(name) between 1 and 60),pos int default 0);
alter table team enable row level security;
create policy team_r on team for select using(true);
create policy team_i on team for insert with check(is_admin());
create policy team_u on team for update using(is_admin());
create policy team_d on team for delete using(is_admin());
grant select on team to anon,authenticated;
grant insert,update,delete on team to authenticated;
grant usage on sequence team_id_seq to authenticated;
