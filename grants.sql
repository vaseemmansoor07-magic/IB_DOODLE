grant usage on schema public to anon,authenticated;
grant select on settings to anon,authenticated;
grant update on settings to authenticated;
grant select on admins to authenticated;
grant select,delete on runs,suggestions to authenticated;
grant insert on suggestions to anon,authenticated;
grant usage on sequence suggestions_id_seq to anon,authenticated;
grant execute on function is_admin(),mark_changed(),start_run(text,text,int),top10(),finish_run(uuid,int) to anon,authenticated;
