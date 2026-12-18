begin;
alter table public.quest_activity_events drop constraint quest_activity_events_event_type_check;
alter table public.quest_activity_events add constraint quest_activity_events_event_type_check
 check(event_type in ('play_started','lesson_started','lesson_completed','lesson_finished'));
alter table public.quest_activity_events drop constraint quest_activity_level_range;
alter table public.quest_activity_events add constraint quest_activity_level_range
 check((event_type='play_started' and level=0) or (event_type<>'play_started' and level between 1 and 1000));

create or replace function public.record_quest_activity(p_event_id uuid,p_session_id uuid,p_event_type text,p_level integer)
returns boolean language plpgsql security definer set search_path='' as $$
declare inserted integer;
begin
 if p_event_id is null or p_session_id is null or p_event_type is null or p_level is null
 or p_event_type not in ('play_started','lesson_started','lesson_completed','lesson_finished')
 or (p_event_type='play_started' and p_level<>0)
 or (p_event_type<>'play_started' and not exists(select 1 from quest_private.questions_v5 where level=p_level))
 then raise exception 'INVALID_ACTIVITY';end if;
 if p_event_type<>'play_started' and not exists(select 1 from public.quest_activity_events where session_id=p_session_id and event_type='play_started') then raise exception 'SESSION_REQUIRED';end if;
 if p_event_type in ('lesson_completed','lesson_finished') and not exists(select 1 from public.quest_activity_events where session_id=p_session_id and event_type='lesson_started' and level=p_level) then raise exception 'LESSON_START_REQUIRED';end if;
 insert into public.quest_activity_events(event_id,session_id,event_type,level)
 values(p_event_id,p_session_id,p_event_type,p_level) on conflict do nothing;
 get diagnostics inserted=row_count;return inserted=1;
end;$$;
revoke all on function public.record_quest_activity(uuid,uuid,text,integer) from public;
grant execute on function public.record_quest_activity(uuid,uuid,text,integer) to anon,authenticated;

create or replace view public.quest_usage_overview with(security_invoker=true) as
 select count(distinct session_id) as total_play_sessions,
 count(*) filter(where event_type='lesson_started') as lesson_starts,
 count(*) filter(where event_type='lesson_completed') as perfect_lesson_completions,
 min(created_at) as first_activity_at,max(created_at) as latest_activity_at,
 count(distinct (session_id,level)) filter(where event_type in ('lesson_finished','lesson_completed')) as lesson_finishes
 from public.quest_activity_events;
create or replace view public.quest_usage_daily with(security_invoker=true) as
 select (created_at at time zone 'Europe/Berlin')::date as day,
 count(distinct session_id) as active_play_sessions,
 count(*) filter(where event_type='play_started') as new_play_sessions,
 count(*) filter(where event_type='lesson_started') as lesson_starts,
 count(*) filter(where event_type='lesson_completed') as perfect_lesson_completions,
 count(distinct (session_id,level)) filter(where event_type in ('lesson_finished','lesson_completed')) as lesson_finishes
 from public.quest_activity_events group by 1;
create or replace view public.quest_usage_by_level with(security_invoker=true) as
 select (created_at at time zone 'Europe/Berlin')::date as day,level,
 count(*) filter(where event_type='lesson_started') as sessions_starting_lesson,
 count(*) filter(where event_type='lesson_completed') as sessions_completing_lesson,
 count(distinct session_id) filter(where event_type in ('lesson_finished','lesson_completed')) as sessions_finishing_lesson
 from public.quest_activity_events where level>0 group by 1,2;
create or replace view public.quest_registered_history with(security_invoker=true) as
 select (select count(*) from public.quest_profiles) as registered_player_profiles,
 (select count(*) from public.quest_progress p where exists(
   select 1 from jsonb_each(coalesce(p.data->'rounds','{}'::jsonb)) r
   where jsonb_typeof(r.value->'answers')='object' and r.value->'answers'<>'{}'::jsonb
 )) as signed_in_players_with_saved_answers,
 (select count(*) from public.quest_progress p cross join lateral jsonb_each(coalesce(p.data->'proofs','{}'::jsonb)) proof
   where jsonb_array_length(proof.value->'ids')>0 and not exists(
     select 1 from jsonb_array_elements_text(proof.value->'ids') id
     where (proof.value->'answers'->id->>'correct') is distinct from 'true'
   )) as saved_perfect_lesson_results,
 (select max(updated_at) from public.quest_progress) as latest_progress_save,
 (select count(*) from public.quest_progress p cross join lateral jsonb_object_keys(coalesce(p.data->'proofs','{}'::jsonb)) proof) as saved_completed_lesson_results;
revoke all on public.quest_usage_overview,public.quest_usage_daily,public.quest_usage_by_level,public.quest_registered_history from public,anon,authenticated;
commit;

