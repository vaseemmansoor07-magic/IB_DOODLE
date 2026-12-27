-- Run once in Supabase SQL Editor. Clears old game entries and switches to the two New Year games.
delete from runs;
alter table runs add column if not exists game text default 'catch';
update settings set mode='auto',starts='2026-12-28 00:00+05:30',ends='2027-01-01 23:59+05:30';
drop function if exists top10(),start_run(text,text,int),finish_run(uuid,int);drop view if exists ranked;
create view ranked as select *,rank() over(partition by game order by score desc,case when game='maze' then secs else 0 end) pos from
 (select distinct on(game,lower(name),lower(dept),year) id,game,name,dept,year,score,secs from runs where score is not null order by game,lower(name),lower(dept),year,score desc,secs) best;
revoke all on ranked from anon,authenticated;
create function top10(g text) returns table(pos bigint,name text,dept text,year int,score int,secs int) language sql security definer set search_path=public as $$select pos,name,dept,year,score,secs from ranked where game=g and pos<=10 order by pos$$;
create function start_run(n text,d text,y int,g text) returns uuid language plpgsql security definer set search_path=public as $$declare r uuid;begin
 if g not in('catch','maze') then raise exception 'bad'; end if;
 if (select count(*) from runs where at>now()-interval '1 minute')>=60 then raise exception 'busy'; end if;
 insert into runs(name,dept,year,game) values(trim(n),trim(d),y,g) returning id into r; return r; end$$;
create function finish_run(run uuid,pts int) returns bigint language plpgsql security definer set search_path=public as $$declare s int;p bigint;r runs;begin
 select * into r from runs where id=run and score is null for update;
 s:=extract(epoch from now()-r.at);
 if r.id is null or pts<0 or pts>(case when r.game='catch' then 3000 else 1000 end) or s not between (case when r.game='catch' then 55 else 8 end) and (case when r.game='catch' then 80 else 200 end) then raise exception 'invalid'; end if;
 update runs set score=pts,secs=s where id=run;
 select 1+count(*) into p from ranked where game=r.game and (score>pts or (score=pts and r.game='maze' and secs<s)); return p; end$$;
grant execute on function top10(text),start_run(text,text,int,text),finish_run(uuid,int) to anon,authenticated;
