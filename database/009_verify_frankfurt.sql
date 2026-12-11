begin;
do $$ declare p jsonb:='{"version":2,"level":16,"best":{},"proofs":{},"rounds":{}}'; z jsonb; ids jsonb; a jsonb; n integer; g integer; old jsonb; rejected boolean:=false; first_id text; begin
assert (select count(*) from quest_private.questions_v4)=260,'260 answers';
assert not has_table_privilege('anon','quest_private.questions_v4','select');assert not has_table_privilege('authenticated','quest_private.questions_v4','select');
for n in 1..16 loop
g:=case when n<=4 then 5+5*n else 15 end;
select jsonb_agg(id order by id),jsonb_object_agg(id,jsonb_build_object('given',answer,'correct',true)) into ids,a from (select id,answer from quest_private.questions_v4 where level=n order by id limit g) q;
p:=jsonb_set(p,array['rounds',n::text],jsonb_build_object('attempt',0,'index',g,'ids',ids,'answers',a,'words','[]'::jsonb));
p:=jsonb_set(p,array['proofs',n::text],jsonb_build_object('ids',ids,'answers',a));
end loop;
z:=quest_private.validate_progress(p,null);assert z->'best'->>'16'='15';assert z->'best'->>'4'='25';
old:=jsonb_build_object('version',2,'level',10,'best','{}'::jsonb,'proofs',(p->'proofs')-'11'-'12'-'13'-'14'-'15'-'16','rounds',(p->'rounds')-'11'-'12'-'13'-'14'-'15'-'16');
z:=quest_private.validate_progress(old,z);assert z->'rounds'->'16'->>'index'='15','Older clients must keep Frankfurt rounds';
begin perform quest_private.validate_progress(jsonb_build_object('version',2,'level',11,'best','{}'::jsonb,'proofs','{}'::jsonb,'rounds',jsonb_build_object('11',(p->'rounds')->'11')),null);exception when others then if SQLERRM='LEVEL_LOCKED' then rejected:=true;else raise;end if;end;assert rejected,'Frankfurt requires Berlin completion';
old:=jsonb_build_object('version',2,'level',1,'best','{}'::jsonb,'proofs','{}'::jsonb,'rounds',jsonb_build_object('1',jsonb_set(jsonb_set((p->'rounds')->'1','{index}','5'),'{answers}',(select jsonb_object_agg(e.key,e.value) from jsonb_each((p->'rounds')->'1'->'answers') e where e.key in(select value from jsonb_array_elements_text((p->'rounds')->'1'->'ids') with ordinality as i(value,pos) where pos<=6)))));
z:=quest_private.validate_progress(old,null);assert z->'rounds'->'1'->>'index'='5';assert z->'best'->>'1'='6';
old:=p;old:=jsonb_set(old,'{proofs}',(old->'proofs')-'16');first_id:=old->'rounds'->'16'->'ids'->>0;old:=jsonb_set(old,array['rounds','16','answers',first_id],'{"given":"wrong","correct":true}');
z:=quest_private.validate_progress(old,null);assert z->'best'->>'16'='14','Ignore forged client correctness';
raise notice 'PASS: 16 chapters, 260 answers, old saves, Frankfurt gate and canonical scores';
end $$;rollback;