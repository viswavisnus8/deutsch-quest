alter table quest_private.questions_v5 drop constraint questions_v5_level_check;
alter table quest_private.questions_v5 add constraint questions_v5_level_check check(level between 1 and 40);
alter table quest_private.lesson_passes drop constraint lesson_passes_level_check;
alter table quest_private.lesson_passes add constraint lesson_passes_level_check check(level between 1 and 40);
insert into quest_private.questions_v5(id,level,answer) values
('adventure-35-01',35,'The neighbour accepted a parcel for you.'),
('adventure-35-02',35,'Für wen ist das Paket?'),
('adventure-35-03',35,'Bending the parcel.'),
('adventure-35-04',35,'unter'),
('adventure-35-05',35,'Ich kenne niemanden mit diesem Namen.'),
('adventure-35-06',35,'On the second floor.'),
('adventure-35-07',35,'Könntest du es bis morgen aufbewahren?'),
('adventure-35-08',35,'Around 6:30.'),
('adventure-35-09',35,'Ich habe geklingelt, aber niemand hat geöffnet.'),
('adventure-35-10',35,'dass'),
('adventure-35-11',35,'The cardboard box only.'),
('adventure-35-12',35,'Ich habe aus Versehen das falsche Paket mitgenommen.'),
('adventure-35-13',35,'An identity document to show.'),
('adventure-35-14',35,'der'),
('adventure-35-15',35,'Jetzt ist das Rätsel gelöst!'),
('adventure-36-01',36,'Funktioniert das Radio noch?'),
('adventure-36-02',36,'You can negotiate the price.'),
('adventure-36-03',36,'Würden Sie es mir für fünfzehn Euro verkaufen?'),
('adventure-36-04',36,'The cable.'),
('adventure-36-05',36,'Darf ich es kurz ausprobieren?'),
('adventure-36-06',36,'Cash only.'),
('adventure-36-07',36,'das'),
('adventure-36-08',36,'It is barely visible.'),
('adventure-36-09',36,'Ich nehme es, wenn Sie das Kabel dazulegen.'),
('adventure-36-10',36,'It was passed down from the seller''s grandmother.'),
('adventure-36-11',36,'Wie alt ist die Kamera ungefähr?'),
('adventure-36-12',36,'obwohl'),
('adventure-36-13',36,'The two books together.'),
('adventure-36-14',36,'Danke, ich überlege es mir noch.'),
('adventure-36-15',36,'Das war ein echtes Schnäppchen!'),
('adventure-37-01',37,'Entschuldigung, ich hatte einen Kaffee bestellt.'),
('adventure-37-02',37,'Whether the seat is available.'),
('adventure-37-03',37,'Könnte ich Hafermilch statt normaler Milch bekommen?'),
('adventure-37-04',37,'Cake is available while supplies last.'),
('adventure-37-05',37,'To pay for it.'),
('adventure-37-06',37,'zahlen'),
('adventure-37-07',37,'Takeaway or drinking it here.'),
('adventure-37-08',37,'Gibt es davon auch eine kleine Portion?'),
('adventure-37-09',37,'Dieses Getränk gehört nicht zu unserer Bestellung.'),
('adventure-37-10',37,'als'),
('adventure-37-11',37,'Fifteen minutes.'),
('adventure-37-12',37,'Sind in diesem Gebäck Nüsse enthalten?'),
('adventure-37-13',37,'They hung it up at the back.'),
('adventure-37-14',37,'der'),
('adventure-37-15',37,'Vielen Dank, jetzt passt alles.'),
('adventure-38-01',38,'Ich habe meinen Rucksack im Zug liegen lassen.'),
('adventure-38-02',38,'The stop where you got off.'),
('adventure-38-03',38,'Er ist dunkelblau und hat einen roten Reißverschluss.'),
('adventure-38-04',38,'Hand found items in at the service desk.'),
('adventure-38-05',38,'wo'),
('adventure-38-06',38,'In the side pocket.'),
('adventure-38-07',38,'Wie kann ich das Fundbüro erreichen?'),
('adventure-38-08',38,'As soon as something is found.'),
('adventure-38-09',38,'War dein Portemonnaie auch darin?'),
('adventure-38-10',38,'mit dem'),
('adventure-38-11',38,'A distinctive feature.'),
('adventure-38-12',38,'Vorne ist ein kleiner Stern.'),
('adventure-38-13',38,'Starting tomorrow.'),
('adventure-38-14',38,'Darf jemand anderes ihn für mich abholen?'),
('adventure-38-15',38,'Was für eine Erleichterung!'),
('adventure-39-01',39,'Keep the surprise secret for now.'),
('adventure-39-02',39,'Wer bringt den Kuchen mit?'),
('adventure-39-03',39,'bevor'),
('adventure-39-04',39,'Take care of the drinks.'),
('adventure-39-05',39,'Hast du Lust mitzukommen?'),
('adventure-39-06',39,'By Friday.'),
('adventure-39-07',39,'der'),
('adventure-39-08',39,'Join the others a little later.'),
('adventure-39-09',39,'Schade, ich kann nicht kommen. Viel Spaß euch!'),
('adventure-39-10',39,'Their own cups.'),
('adventure-39-11',39,'desto'),
('adventure-39-12',39,'You to delay her for ten more minutes.'),
('adventure-39-13',39,'Ich bringe etwas Selbstgemachtes mit.'),
('adventure-39-14',39,'The location is indoors; the party still happens.'),
('adventure-39-15',39,'gerechnet'),
('adventure-40-01',40,'At the library.'),
('adventure-40-02',40,'Walk past the fountain.'),
('adventure-40-03',40,'links'),
('adventure-40-04',40,'Opposite the bakery.'),
('adventure-40-05',40,'A tree.'),
('adventure-40-06',40,'You have probably walked too far.'),
('adventure-40-07',40,'zurück'),
('adventure-40-08',40,'The door with the red handle.'),
('adventure-40-09',40,'The windows.'),
('adventure-40-10',40,'Der Code muss acht sein.'),
('adventure-40-11',40,'unter'),
('adventure-40-12',40,'Neither a key nor a phone.'),
('adventure-40-13',40,'Splitting into smaller groups.'),
('adventure-40-14',40,'Turn the sheet of paper over.'),
('adventure-40-15',40,'Allein hätten wir das nicht geschafft.');
CREATE OR REPLACE FUNCTION public.quest_answer(p_level integer, p_attempt integer, p_question text, p_given text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare owner_id uuid:=auth.uid(); previous jsonb;
begin
 if owner_id is null then raise exception 'AUTH_REQUIRED';end if;
 if not exists(select 1 from public.quest_profiles where user_id=owner_id) then raise exception 'PROFILE_REQUIRED';end if;
 select data into previous from public.quest_progress where user_id=owner_id;
 if p_level is null or p_level<1 or p_level>40 or (p_level>1 and not(coalesce(previous->'proofs','{}'::jsonb)?((p_level-1)::text))) then raise exception 'LEVEL_LOCKED';end if;
 return quest_private.check_heart_answer(owner_id,p_level,p_attempt,p_question,p_given);
end $function$
;
CREATE OR REPLACE FUNCTION quest_private.validate_progress(payload jsonb, previous jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
 chapter integer; n integer; pos integer; cursor_index integer; attempt integer; selected_level integer;
 proof jsonb; r jsonb; ids jsonb; answers jsonb; checked jsonb; words jsonb;
 rounds jsonb:='{}'; proofs jsonb:='{}'; best jsonb:='{}'; score integer; chapter_best integer; valid_count integer;
 question_id text; given_text text; canonical text; from_previous boolean;
begin
 if payload->>'version'='2' then
  if previous->>'version'='3' then raise exception 'CLIENT_UPDATE_REQUIRED';end if;
  return quest_private.validate_progress_legacy_v4(payload,previous);
 end if;
 if payload is null or octet_length(payload::text)>200000 or payload->>'version' is distinct from '3'
 or jsonb_typeof(payload->'rounds') is distinct from 'object' or jsonb_typeof(payload->'proofs') is distinct from 'object'
 or coalesce(payload->>'level','') !~ '^([1-9]|[1-3][0-9]|40)$' then raise exception 'INVALID_PROGRESS';end if;
 selected_level:=(payload->>'level')::integer;
 for chapter in 1..40 loop
  chapter_best:=0;
  proof:=coalesce(nullif(payload->'proofs'->chapter::text,'null'::jsonb),previous->'proofs'->chapter::text);
  if proof is not null and proof<>'null'::jsonb then
   if jsonb_typeof(proof->'ids') is distinct from 'array' or jsonb_typeof(proof->'answers') is distinct from 'object' then raise exception 'INVALID_PROOF';end if;
   ids:=proof->'ids';answers:=proof->'answers';n:=jsonb_array_length(ids);
   -- Grandfather completed first-four chapters only after checking every original answer.
   if not(n=15 or (chapter<=4 and n=5+5*chapter)) or (select count(distinct value) from jsonb_array_elements_text(ids))<>n then raise exception 'INVALID_PROOF';end if;
   select count(*) into valid_count from jsonb_array_elements_text(ids) i join quest_private.questions_v5 q on q.id=i.value and q.level=chapter where answers->i.value->>'given'=q.answer;
   if valid_count<>n then
    if n<>15 or not coalesce((
      exists(select 1 from quest_private.lesson_passes lp where lp.user_id=auth.uid() and lp.level=chapter and lp.proof->'ids'=ids and lp.proof->'answers'=answers)
      or (payload->'rounds'->chapter::text->>'index'='15' and payload->'rounds'->chapter::text->'ids'=ids and payload->'rounds'->chapter::text->'answers'=answers
          and exists(select 1 from quest_private.hearts h where h.user_id=auth.uid() and h.remaining>0))),false) then raise exception 'INVALID_PROOF';end if;
   end if;
   checked:='{}';
   for question_id in select value from jsonb_array_elements_text(ids) loop
    select q.answer into canonical from quest_private.questions_v5 q where q.id=question_id;
    given_text:=answers->question_id->>'given';if given_text is null or length(given_text)>500 then raise exception 'INVALID_PROOF';end if;
    checked:=checked||jsonb_build_object(question_id,jsonb_build_object('given',given_text,'correct',given_text=canonical));
   end loop;
   proofs:=proofs||jsonb_build_object(chapter::text,jsonb_build_object('ids',ids,'answers',checked)||case when valid_count<>n then '{"passed_with_hearts":true}'::jsonb else '{}'::jsonb end);chapter_best:=case when n=15 then valid_count else 15 end;
  end if;
  from_previous:=payload->'rounds'->chapter::text is null;
  r:=coalesce(nullif(payload->'rounds'->chapter::text,'null'::jsonb),previous->'rounds'->chapter::text);
  if r is not null and r<>'null'::jsonb then
   if jsonb_typeof(r->'ids') is distinct from 'array' or jsonb_typeof(r->'answers') is distinct from 'object'
    or coalesce(r->>'index','')!~'^(0|[1-9][0-9]*)$' or coalesce(r->>'attempt','')!~'^(0|[1-9][0-9]*)$' then raise exception 'INVALID_ROUND';end if;
   ids:=r->'ids';answers:=r->'answers';cursor_index:=(r->>'index')::integer;attempt:=(r->>'attempt')::integer;
   if from_previous and previous->>'version'='2' and chapter<=4 and jsonb_array_length(ids)=5+5*chapter then
    select jsonb_agg(value order by ord) into ids from jsonb_array_elements_text(ids) with ordinality i(value,ord) where ord<=15;
    for question_id in select q.id from quest_private.questions_v5 q where q.level=chapter and not(ids?q.id) order by q.id loop
     exit when jsonb_array_length(ids)=15;ids:=ids||jsonb_build_array(question_id);
    end loop;
    select coalesce(jsonb_object_agg(key,value),'{}'::jsonb) into answers from jsonb_each(answers) where ids?key;
    cursor_index:=least(15,cursor_index);
   end if;
   if jsonb_array_length(ids)<>15 or cursor_index>15 or attempt>100000 or (select count(distinct value) from jsonb_array_elements_text(ids))<>15 then raise exception 'INVALID_ROUND';end if;
   select count(*) into valid_count from jsonb_array_elements_text(ids) i join quest_private.questions_v5 q on q.id=i.value and q.level=chapter;
   if valid_count<>15 then raise exception 'INVALID_QUESTION_SET';end if;
   if exists(select 1 from jsonb_object_keys(answers) k where not(ids?k)) then raise exception 'INVALID_ANSWER';end if;
   checked:='{}';score:=0;
   for pos in 0..14 loop
    question_id:=ids->>pos;
    if pos<cursor_index and answers->question_id is null then raise exception 'MISSING_ANSWER';end if;
    if answers->question_id is not null then
     if pos>cursor_index or jsonb_typeof(answers->question_id->'given') is distinct from 'string' then raise exception 'INVALID_ANSWER';end if;
     given_text:=answers->question_id->>'given';if length(given_text)>500 then raise exception 'INVALID_ANSWER';end if;
     select q.answer into canonical from quest_private.questions_v5 q where q.id=question_id;
     checked:=checked||jsonb_build_object(question_id,jsonb_build_object('given',given_text,'correct',given_text=canonical));
     if given_text=canonical then score:=score+1;end if;
    end if;
   end loop;
   chapter_best:=greatest(chapter_best,score);words:=coalesce(r->'words','[]'::jsonb);
   if cursor_index=15 then words:='[]';end if;
   if jsonb_typeof(words) is distinct from 'array' or jsonb_array_length(words)>15 then raise exception 'INVALID_DRAFT';end if;
   if exists(select 1 from jsonb_array_elements_text(words) w where w.value!~'^(0|[1-9][0-9]?)$') then raise exception 'INVALID_DRAFT';end if;
   rounds:=rounds||jsonb_build_object(chapter::text,jsonb_build_object('attempt',attempt,'index',cursor_index,'ids',ids,'answers',checked,'words',words));
   if cursor_index=15 and score=15 then proofs:=proofs||jsonb_build_object(chapter::text,jsonb_build_object('ids',ids,'answers',checked));end if;
  end if;
  if chapter>1 and (rounds?chapter::text or proofs?chapter::text or chapter_best>0) and not(proofs?((chapter-1)::text)) then raise exception 'LEVEL_LOCKED';end if;
  best:=best||jsonb_build_object(chapter::text,chapter_best);
 end loop;
 if not(rounds?selected_level::text) then raise exception 'MISSING_CURRENT_ROUND';end if;
 if selected_level>1 and not(proofs?((selected_level-1)::text)) then raise exception 'LEVEL_LOCKED';end if;
 return jsonb_build_object('version',3,'level',selected_level,'best',best,'proofs',proofs,'rounds',rounds);
end $function$
;

