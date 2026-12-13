begin;
do $$
declare p jsonb:='{"version":3,"level":28,"rounds":{},"proofs":{}}'; old jsonb; z jsonb; ids jsonb; a jsonb; l integer; bad boolean:=false; first_id text;
begin
 assert (select count(*) from quest_private.questions_v5)=440,'440 canonical answers';
 assert not has_table_privilege('anon','quest_private.questions_v5','select');
 assert not has_table_privilege('authenticated','quest_private.questions_v5','select');
 for l in 1..28 loop
  select jsonb_agg(id order by id),jsonb_object_agg(id,jsonb_build_object('given',answer,'correct',true)) into ids,a from (select id,answer from quest_private.questions_v5 where level=l order by id limit 15) q;
  p:=jsonb_set(p,array['rounds',l::text],jsonb_build_object('attempt',0,'index',15,'ids',ids,'answers',a,'words','[]'::jsonb));
  p:=jsonb_set(p,array['proofs',l::text],jsonb_build_object('ids',ids,'answers',a));
 end loop;
 z:=quest_private.validate_progress(p,null);assert z->'best'->>'28'='15';assert z->>'version'='3';
 old:=p;old:=jsonb_set(old,'{proofs}',(old->'proofs')-'28');first_id:=old->'rounds'->'28'->'ids'->>0;
 old:=jsonb_set(old,array['rounds','28','answers',first_id],'{"given":"wrong","correct":true}');
 z:=quest_private.validate_progress(old,null);assert z->'best'->>'28'='14','Recalculate correctness';
 old:=jsonb_build_object('version',3,'level',23,'rounds',jsonb_build_object('23',p->'rounds'->'23'),'proofs','{}'::jsonb);
 begin perform quest_private.validate_progress(old,null);exception when others then if SQLERRM='LEVEL_LOCKED' then bad:=true;else raise;end if;end;assert bad,'Hamburg remains gated';
 old:='{"version":2,"level":4,"rounds":{},"proofs":{}}';
 for l in 1..3 loop
  select jsonb_agg(id order by id),jsonb_object_agg(id,jsonb_build_object('given',answer,'correct',true)) into ids,a from (select id,answer from quest_private.questions_v5 where level=l order by id limit (5+5*l)) q;
  old:=jsonb_set(old,array['proofs',l::text],jsonb_build_object('ids',ids,'answers',a));
 end loop;
 select jsonb_agg(id order by id) into ids from quest_private.questions_v5 where level=4;
 select jsonb_object_agg(id,jsonb_build_object('given',answer,'correct',true)) into a from (select id,answer from quest_private.questions_v5 where level=4 order by id limit 5) q;
 old:=jsonb_set(old,'{rounds,4}',jsonb_build_object('attempt',0,'index',4,'ids',ids,'answers',a,'words','[]'::jsonb));
 old:=quest_private.validate_progress_legacy_v4(old,null);
 z:=quest_private.validate_progress('{"version":3,"level":4,"rounds":{},"proofs":{}}',old);
 assert z->'best'->>'1'='15','Retain old Level 1 completion';assert z->'best'->>'3'='15','Retain old Level 3 completion';
 assert z->'rounds'->'4'->>'index'='4','Resume current question';assert jsonb_array_length(z->'rounds'->'4'->'ids')=15;
 bad:=false;begin perform quest_private.validate_progress(old,z);exception when others then if SQLERRM='CLIENT_UPDATE_REQUIRED' then bad:=true;else raise;end if;end;assert bad,'Old clients cannot overwrite migrated saves';
 raise notice 'PASS: 28 levels, 15 questions, 440 canonical answers, legacy migration, score verification and gates';
end $$;
rollback;
