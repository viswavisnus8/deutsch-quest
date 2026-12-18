-- Private, idempotent learning telemetry. Legacy anonymous totals remain separate.
create table quest_private.activity_players_v3 (
 browser_id uuid primary key,
 claimed_by uuid references auth.users(id) on delete set null,
 created_at timestamptz not null default now()
);
create table quest_private.activity_events_v3 (
 event_id uuid primary key,
 browser_id uuid not null references quest_private.activity_players_v3(browser_id),
 user_id uuid references auth.users(id) on delete set null,
 session_id uuid not null,
 attempt_key text not null check(attempt_key ~ '^[a-f0-9]{64}$'),
 level integer not null,
 mode text not null check(mode in ('lesson','practice')),
 answered integer not null check(answered between 1 and 15),
 correct integer not null check(correct between 0 and answered),
 finished boolean not null,
 passed boolean not null,
 occurred_at timestamptz not null,
 received_at timestamptz not null default now(),
 check(not finished or answered=15),
 check(not passed or (finished and mode='lesson'))
);
create index activity_events_v3_browser on quest_private.activity_events_v3(browser_id);
create index activity_events_v3_user on quest_private.activity_events_v3(user_id);
create index activity_events_v3_time on quest_private.activity_events_v3(occurred_at);
alter table quest_private.activity_players_v3 enable row level security;
alter table quest_private.activity_events_v3 enable row level security;
revoke all on quest_private.activity_players_v3,quest_private.activity_events_v3 from public,anon,authenticated;

create function public.record_quest_activity_v3(p_events jsonb)
returns integer language plpgsql security definer set search_path='' as $$
declare e jsonb; b uuid; u uuid:=auth.uid(); n integer:=0; inserted integer;
begin
 if jsonb_typeof(p_events) is distinct from 'array' or jsonb_array_length(p_events)>30 or jsonb_array_length(p_events)<1 or octet_length(p_events::text)>40000 then
   raise exception 'INVALID_ACTIVITY_BATCH';
 end if;
 for e in select value from jsonb_array_elements(p_events) loop
   if e->>'event_id' is null or e->>'browser_id' is null or e->>'session_id' is null
      or coalesce(e->>'attempt_key','') !~ '^[a-f0-9]{64}$'
      or coalesce(e->>'mode','') not in ('lesson','practice')
      or not exists(select 1 from quest_private.questions_v5 where level=(e->>'level')::integer)
      or (e->>'answered')::integer not between 1 and 15
      or (e->>'correct')::integer not between 0 and (e->>'answered')::integer
      or e->>'finished' is null or e->>'passed' is null
      or e->>'occurred_at' is null
      or ((e->>'finished')::boolean and (e->>'answered')::integer<>15)
      or ((e->>'passed')::boolean and (not (e->>'finished')::boolean or e->>'mode'<>'lesson')) then
       raise exception 'INVALID_ACTIVITY';
   end if;
   b:=(e->>'browser_id')::uuid;
   insert into quest_private.activity_players_v3(browser_id,claimed_by) values(b,u)
     on conflict(browser_id) do update set claimed_by=coalesce(quest_private.activity_players_v3.claimed_by,excluded.claimed_by);
   insert into quest_private.activity_events_v3(event_id,browser_id,user_id,session_id,attempt_key,level,mode,answered,correct,finished,passed,occurred_at)
   values((e->>'event_id')::uuid,b,u,(e->>'session_id')::uuid,e->>'attempt_key',(e->>'level')::integer,e->>'mode',
      (e->>'answered')::integer,(e->>'correct')::integer,(e->>'finished')::boolean,(e->>'passed')::boolean,
      greatest(now()-interval '30 days',least(now(),(e->>'occurred_at')::timestamptz))) on conflict(event_id) do nothing;
   get diagnostics inserted=row_count;n:=n+inserted;
 end loop;
 return n;
end;$$;
revoke all on function public.record_quest_activity_v3(jsonb) from public;
grant execute on function public.record_quest_activity_v3(jsonb) to anon,authenticated;

create view public.quest_play_attempts with(security_invoker=true) as
 select case when coalesce(e.user_id,b.claimed_by) is not null then 'account:'||coalesce(e.user_id,b.claimed_by)::text else 'guest:'||e.browser_id::text end as player_key,
 coalesce(e.user_id,b.claimed_by) is not null as signed_in, e.attempt_key,e.level,e.mode,
 min(e.occurred_at) as started_at,max(e.occurred_at) as last_played_at,
 max(e.answered) as answered,max(e.correct) as correct,bool_or(e.finished) as finished,
 bool_or(e.passed) as passed,bool_or(e.finished and e.correct=15) as perfect
 from quest_private.activity_events_v3 e join quest_private.activity_players_v3 b using(browser_id)
 group by 1,2,3,4,5;
create view public.quest_player_overview with(security_invoker=true) as
 select count(distinct player_key) as unique_players,
 count(distinct player_key) filter(where signed_in) as signed_in_players,
 count(distinct player_key) filter(where not signed_in) as guest_browsers,
 count(*) as lesson_attempts,count(*) filter(where finished) as finished_attempts,
 count(*) filter(where passed) as passed_lessons,count(*) filter(where perfect) as perfect_attempts,
 count(distinct player_key) filter(where finished) as players_finishing_lessons,
 count(*) filter(where mode='practice') as practice_attempts,
 min(started_at) as tracking_since,max(last_played_at) as last_played_at
 from public.quest_play_attempts;
create view public.quest_player_daily with(security_invoker=true) as
 select (e.occurred_at at time zone 'Europe/Berlin')::date as day,
 count(distinct case when coalesce(e.user_id,b.claimed_by) is not null then 'account:'||coalesce(e.user_id,b.claimed_by)::text else 'guest:'||e.browser_id::text end) as unique_players,
 count(distinct e.session_id) as sessions,
 count(distinct (case when coalesce(e.user_id,b.claimed_by) is not null then 'account:'||coalesce(e.user_id,b.claimed_by)::text else 'guest:'||e.browser_id::text end,e.attempt_key,e.mode)) as active_attempts,
 count(distinct (case when coalesce(e.user_id,b.claimed_by) is not null then 'account:'||coalesce(e.user_id,b.claimed_by)::text else 'guest:'||e.browser_id::text end,e.attempt_key,e.mode)) filter(where e.finished) as finishes_recorded
 from quest_private.activity_events_v3 e join quest_private.activity_players_v3 b using(browser_id) group by 1;
create view public.quest_player_levels with(security_invoker=true) as
 select level,count(distinct player_key) as unique_players,count(*) as attempts,
 count(*) filter(where finished) as finished_attempts,count(*) filter(where passed) as passed_lessons,
 count(*) filter(where mode='practice') as practice_attempts from public.quest_play_attempts group by level;
revoke all on public.quest_play_attempts,public.quest_player_overview,public.quest_player_daily,public.quest_player_levels from public,anon,authenticated;

