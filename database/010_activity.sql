-- Owner-only reporting; anonymous clients may submit only bounded event fields.
-- No player profiles or saved journeys are changed by this migration.
begin;
create table if not exists public.quest_activity_events (
 event_id uuid primary key,
 session_id uuid not null,
 event_type text not null check(event_type in ('play_started','lesson_started','lesson_completed')),
 level integer not null,
 created_at timestamptz not null default now(),
 unique(session_id,event_type,level),
 check((event_type='play_started' and level=0) or (event_type<>'play_started' and level between 1 and 16))
);
create index if not exists quest_activity_events_created_at on public.quest_activity_events(created_at);
alter table public.quest_activity_events enable row level security;
revoke all on public.quest_activity_events from public,anon,authenticated;

create or replace function public.record_quest_activity(p_event_id uuid,p_session_id uuid,p_event_type text,p_level integer)
returns boolean language plpgsql security definer set search_path='' as $$
declare inserted integer;
begin
 if p_event_id is null or p_session_id is null or p_event_type is null or p_level is null
 or p_event_type not in ('play_started','lesson_started','lesson_completed')
 or (p_event_type='play_started' and p_level<>0)
 or (p_event_type<>'play_started' and p_level not between 1 and 16) then raise exception 'INVALID_ACTIVITY';end if;
 -- Existing events are idempotent. At most 33 event slots exist per session.
 if p_event_type<>'play_started' and not exists(select 1 from public.quest_activity_events where session_id=p_session_id and event_type='play_started') then raise exception 'SESSION_REQUIRED';end if;
 if p_event_type='lesson_completed' and not exists(select 1 from public.quest_activity_events where session_id=p_session_id and event_type='lesson_started' and level=p_level) then raise exception 'LESSON_START_REQUIRED';end if;
 insert into public.quest_activity_events(event_id,session_id,event_type,level)
 values(p_event_id,p_session_id,p_event_type,p_level) on conflict do nothing;
 get diagnostics inserted=row_count;return inserted=1;
end;$$;
revoke all on function public.record_quest_activity(uuid,uuid,text,integer) from public;
grant execute on function public.record_quest_activity(uuid,uuid,text,integer) to anon,authenticated;

create or replace view public.quest_usage_daily with(security_invoker=true) as
 select (created_at at time zone 'Europe/Berlin')::date as day,
 count(distinct session_id) as active_play_sessions,
 count(*) filter(where event_type='play_started') as new_play_sessions,
 count(*) filter(where event_type='lesson_started') as lesson_starts,
 count(*) filter(where event_type='lesson_completed') as perfect_lesson_completions
 from public.quest_activity_events group by 1;
create or replace view public.quest_usage_by_level with(security_invoker=true) as
 select (created_at at time zone 'Europe/Berlin')::date as day,level,
 count(*) filter(where event_type='lesson_started') as sessions_starting_lesson,
 count(*) filter(where event_type='lesson_completed') as sessions_completing_lesson
 from public.quest_activity_events where level>0 group by 1,2;
create or replace view public.quest_usage_overview with(security_invoker=true) as
 select count(distinct session_id) as total_play_sessions,
 count(*) filter(where event_type='lesson_started') as lesson_starts,
 count(*) filter(where event_type='lesson_completed') as perfect_lesson_completions,
 min(created_at) as first_activity_at,max(created_at) as latest_activity_at
 from public.quest_activity_events;
revoke all on public.quest_usage_daily,public.quest_usage_by_level,public.quest_usage_overview from public,anon,authenticated;
comment on view public.quest_usage_daily is 'Owner-only usage counts in Berlin time. Sessions are page loads with gameplay interaction, not unique people. Privacy signals/ad blockers/offline use can reduce counts.';
commit;
