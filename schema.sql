create table settings(id int primary key default 1 check(id=1),mode text default 'auto',starts timestamptz,ends timestamptz);
insert into settings values(1,'auto','2026-12-01 00:00+05:30','2026-12-25 23:59+05:30');
create table admins(uid uuid primary key,initial_hash text,changed boolean default false);
create table runs(id uuid primary key default gen_random_uuid(),name text check(length(name) between 1 and 40),dept text check(length(dept) between 1 and 40),year int check(year between 1 and 4),at timestamptz default now(),secs int,score int);
create table suggestions(id bigserial primary key,cat text check(length(cat)<50),body text check(length(body) between 5 and 1000),contact text check(length(contact)<=100),at timestamptz default now());
alter table settings enable row level security;alter table admins enable row level security;alter table runs enable row level security;alter table suggestions enable row level security;
create function is_admin() returns boolean language sql security definer set search_path=public as $$select exists(select 1 from admins where uid=auth.uid() and changed)$$;
create policy a on settings for select using(true);
create policy b on settings for update using(is_admin());
create policy c on admins for select using(uid=auth.uid());
create policy d on runs for select using(is_admin());
create policy e on runs for delete using(is_admin());
create policy f on suggestions for insert with check(true);
create policy g on suggestions for select using(is_admin());
create policy h on suggestions for delete using(is_admin());
create function mark_changed() returns void language plpgsql security definer set search_path=public as $$begin
 update admins a set changed=true from auth.users u where a.uid=auth.uid() and u.id=a.uid and u.encrypted_password<>a.initial_hash;
 if not found then raise exception 'Password has not changed'; end if; end$$;
create function limit_sug() returns trigger language plpgsql security definer set search_path=public as $$begin
 if (select count(*) from suggestions where at>now()-interval '1 minute')>=10 then raise exception 'busy'; end if; new.at=now(); return new; end$$;
create trigger t before insert on suggestions for each row execute function limit_sug();
create function start_run(n text,d text,y int) returns uuid language plpgsql security definer set search_path=public as $$declare r uuid;begin
 if (select count(*) from runs where at>now()-interval '1 minute')>=60 then raise exception 'busy'; end if;
 insert into runs(name,dept,year) values(trim(n),trim(d),y) returning id into r; return r; end$$;
create view ranked as select *,rank() over(order by score desc,secs) pos from
 (select distinct on(lower(name),lower(dept),year) id,name,dept,year,score,secs from runs where score is not null order by lower(name),lower(dept),year,score desc,secs) best;
revoke all on ranked from anon,authenticated;
create function top10() returns table(pos bigint,name text,dept text,year int,score int,secs int) language sql security definer set search_path=public as $$select pos,name,dept,year,score,secs from ranked where pos<=10 order by pos$$;
create function finish_run(run uuid,correct int) returns bigint language plpgsql security definer set search_path=public as $$declare s int;p bigint;r runs;begin
 select * into r from runs where id=run and score is null for update;
 s:=extract(epoch from now()-r.at);
 if r.id is null or correct not between 0 and 35 or s not between 20 and 200 then raise exception 'invalid'; end if;
 update runs set score=correct,secs=s where id=run;
 select 1+count(*) into p from ranked where score>correct or (score=correct and secs<s); return p; end$$;
grant usage on schema public to anon,authenticated;
grant select on settings to anon,authenticated;
grant update on settings to authenticated;
grant select on admins to authenticated;
grant select,delete on runs,suggestions to authenticated;
grant insert on suggestions to anon,authenticated;
grant usage on sequence suggestions_id_seq to anon,authenticated;
grant execute on function is_admin(),mark_changed(),start_run(text,text,int),top10(),finish_run(uuid,int) to anon,authenticated;
