-- Existing signed-in snapshots; these are not reconstructed guest visit counts.
begin;
create or replace view public.quest_registered_history with(security_invoker=true) as
 select (select count(*) from public.quest_profiles) as registered_player_profiles,
 (select count(*) from public.quest_progress p where exists(
   select 1 from jsonb_each(coalesce(p.data->'rounds','{}'::jsonb)) r
   where jsonb_typeof(r.value->'answers')='object' and r.value->'answers'<>'{}'::jsonb
 )) as signed_in_players_with_saved_answers,
 (select count(*) from public.quest_progress p cross join lateral jsonb_object_keys(coalesce(p.data->'proofs','{}'::jsonb)) proof) as saved_perfect_lesson_results,
 (select max(updated_at) from public.quest_progress) as latest_progress_save;
revoke all on public.quest_registered_history from public,anon,authenticated;
comment on view public.quest_registered_history is 'Owner-only snapshot of registered game use, including before analytics started. No guest history or unique website visitor reconstruction.';
commit;