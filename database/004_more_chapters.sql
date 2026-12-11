-- Add chapters without deleting or rewriting player records.
begin;
create table if not exists quest_private.questions_v2(id text primary key,level integer not null check(level between 1 and 4),answer text not null);
alter table quest_private.questions_v2 enable row level security;
revoke all on quest_private.questions_v2 from public,anon,authenticated;
insert into quest_private.questions_v2(id,level,answer) values
('morning',1,'Guten Morgen.'),
('name',1,'Ich heiße Maya.'),
('home',1,'wohne'),
('time',1,'19:30'),
('book',1,'das Buch'),
('ticket',1,'Fünf Euro fünfzig.'),
('thanks',1,'Vielen Dank!'),
('speak',1,'Ich kann Deutsch sprechen.'),
('origin',1,'Ich komme aus Indien.'),
('age',1,'bin'),
('evening',1,'Guten Abend.'),
('live-build',1,'Wir lernen Deutsch.'),
('have',1,'Hast'),
('sign',1,'The café is closed on Tuesday.'),
('train',1,'der Zug'),
('tomorrow',1,'Tomorrow'),
('request',1,'Entschuldigung!'),
('call-build',1,'Ich heiße Ben.'),
('entrance',1,'At the entrance'),
('from',1,'aus'),
('bridge-platform',2,'Platform three'),
('bridge-destination',2,'Wir fahren nach Berlin.'),
('bridge-open',2,'Wednesday at 14:00'),
('bridge-article',2,'den'),
('bridge-where',2,'Wo ist der Bahnhof?'),
('bridge-meeting',2,'Wir treffen uns um drei Uhr.'),
('bridge-delay',2,'14:10'),
('bridge-plural',2,'zwei Fahrkarten'),
('bridge-can',2,'Können'),
('bridge-weekend',2,'Saturday'),
('bridge-right',2,'Right'),
('bridge-water',2,'Ich hätte gern Wasser.'),
('bridge-since',2,'I am at home today.'),
('bridge-have-time',2,'haben'),
('bridge-last',2,'A good journey'),
('garden-path',3,'Left'),
('garden-flowers',3,'die Blumen'),
('garden-location',3,'unter'),
('garden-build',3,'Der Garten ist sehr schön.'),
('garden-hours',3,'It closes at 18:00 today.'),
('garden-have',3,'haben'),
('garden-no',3,'Ich habe kein Ticket.'),
('garden-water',3,'Sie'),
('garden-can',3,'Kannst du mir helfen?'),
('garden-time',3,'03:15'),
('garden-favourite',3,'mag'),
('garden-there',3,'Die Bank ist dort.'),
('garden-accusative',3,'den'),
('garden-weather',3,'A jacket'),
('garden-permission',3,'Darf ich hier sitzen?'),
('garden-together',3,'Wir gehen morgen in den Garten.'),
('garden-comparison',3,'größer'),
('garden-meeting',3,'At the fountain'),
('garden-cost',3,'Children'),
('garden-recap',3,'Heute besuche ich den Garten.'),
('clock-reason',4,'Verspätung hat'),
('clock-perfect',4,'Gestern habe ich das Museum besucht.'),
('clock-travel',4,'sind'),
('clock-appointment',4,'15:30'),
('clock-build',4,'Ich muss heute früher gehen.'),
('clock-dative',4,'dem'),
('clock-experience',4,'I have lived here for three years and still do.'),
('clock-condition',4,'bleiben'),
('clock-return',4,'The return journey'),
('clock-polite',4,'Könnten Sie mir bitte den Plan geben?'),
('clock-connector',4,'aber'),
('clock-lost',4,'Ich habe meinen Schlüssel verloren.'),
('clock-between',4,'17:00'),
('clock-before',4,'vor'),
('clock-own',4,'ihre'),
('clock-review',4,'ist'),
('clock-closed',4,'It reopens from Monday.'),
('clock-best',4,'leichter'),
('clock-schedule',4,'Wir treffen uns vor dem Museum.'),
('clock-howlong',4,'Wie lange dauert die Führung?'),
('clock-separable',4,'an'),
('clock-although',4,'A contrast: I am tired, but I am still coming.'),
('clock-choice',4,'Weißt du, wann der Film beginnt?'),
('clock-enough',4,'At least ten minutes before'),
('clock-finale',4,'Wenn ich Zeit habe, komme ich mit.')
on conflict(id) do update set level=excluded.level,answer=excluded.answer;
create or replace function quest_private.validate_progress(payload jsonb, previous jsonb)
returns jsonb language plpgsql set search_path = '' as $$
declare
  chapter integer; goal integer; cursor_index integer; attempt integer;
  r jsonb; proof jsonb; ids jsonb; answers jsonb; checked_answers jsonb; words jsonb;
  rounds jsonb := '{}'::jsonb; proofs jsonb := '{}'::jsonb; best jsonb := '{}'::jsonb;
  given_text text; question_id text; canonical text; correct_count integer; valid_count integer;
  old_best integer; chapter_best integer; selected_level integer; question_position integer;
begin
  if payload is null or octet_length(payload::text)>100000
     or payload->>'version' is distinct from '2'
     or jsonb_typeof(payload->'rounds') is distinct from 'object'
     or jsonb_typeof(payload->'proofs') is distinct from 'object'
     or coalesce(payload->>'level','') not in ('1','2','3','4') then
    raise exception 'INVALID_PROGRESS';
  end if;
  selected_level := (payload->>'level')::integer;
  for chapter in 1..4 loop
    goal := 5+5*chapter;
    old_best := least(goal,greatest(0,coalesce((previous->'best'->>chapter::text)::integer,0)));
    chapter_best := old_best;
    proof := payload->'proofs'->chapter::text;
    if proof is not null and proof <> 'null'::jsonb then
      if jsonb_typeof(proof->'ids') is distinct from 'array' or jsonb_typeof(proof->'answers') is distinct from 'object' then raise exception 'INVALID_PROOF'; end if;
      ids := proof->'ids'; answers := proof->'answers';
      if jsonb_array_length(ids)<>goal or (select count(distinct value) from jsonb_array_elements_text(ids))<>goal then raise exception 'INVALID_PROOF'; end if;
      select count(*) into valid_count from jsonb_array_elements_text(ids) i
      join quest_private.questions_v2 q on q.id=i.value and q.level=chapter
      where answers->i.value->>'given'=q.answer;
      if valid_count<>goal then raise exception 'INVALID_PROOF'; end if;
      checked_answers := '{}'::jsonb;
      for question_id in select value from jsonb_array_elements_text(ids) loop
        select q.answer into canonical from quest_private.questions_v2 q where q.id=question_id;
        checked_answers := checked_answers || jsonb_build_object(question_id,jsonb_build_object('given',canonical,'correct',true));
      end loop;
      proofs := proofs || jsonb_build_object(chapter::text,jsonb_build_object('ids',ids,'answers',checked_answers));
      chapter_best := goal;
    elsif previous->'proofs'->chapter::text is not null then
      proofs := proofs || jsonb_build_object(chapter::text,previous->'proofs'->chapter::text);
    end if;

    r := payload->'rounds'->chapter::text;
    if r is not null and r <> 'null'::jsonb then
      if jsonb_typeof(r->'ids') is distinct from 'array' or jsonb_typeof(r->'answers') is distinct from 'object'
         or coalesce(r->>'index','') !~ '^(0|[1-9][0-9]*)$' or coalesce(r->>'attempt','') !~ '^(0|[1-9][0-9]*)$' then raise exception 'INVALID_ROUND'; end if;
      ids := r->'ids'; answers := r->'answers'; cursor_index := (r->>'index')::integer; attempt := (r->>'attempt')::integer;
      if jsonb_array_length(ids)<>goal or cursor_index>goal or attempt>100000
         or (select count(distinct value) from jsonb_array_elements_text(ids))<>goal then raise exception 'INVALID_ROUND'; end if;
      select count(*) into valid_count from jsonb_array_elements_text(ids) i join quest_private.questions_v2 q on q.id=i.value and q.level=chapter;
      if valid_count<>goal then raise exception 'INVALID_QUESTION_SET'; end if;
      if exists(select 1 from jsonb_object_keys(answers) as answer_key(value) where not (ids ? answer_key.value)) then raise exception 'INVALID_ANSWER'; end if;
      checked_answers := '{}'::jsonb; correct_count := 0;
      for question_position in 0..goal-1 loop
        question_id := ids->>question_position;
        if question_position<cursor_index and answers->question_id is null then raise exception 'MISSING_ANSWER'; end if;
        if answers->question_id is not null then
          if question_position>cursor_index or jsonb_typeof(answers->question_id->'given') is distinct from 'string' then raise exception 'INVALID_ANSWER'; end if;
          given_text := answers->question_id->>'given';
          if length(given_text)>500 then raise exception 'INVALID_ANSWER'; end if;
          select q.answer into canonical from quest_private.questions_v2 q where q.id=question_id;
          checked_answers := checked_answers || jsonb_build_object(question_id,jsonb_build_object('given',given_text,'correct',given_text=canonical));
          if given_text=canonical then correct_count:=correct_count+1; end if;
        end if;
      end loop;
      chapter_best := greatest(chapter_best,correct_count);
      words := coalesce(r->'words','[]'::jsonb);
      if jsonb_typeof(words) is distinct from 'array' or jsonb_array_length(words)>15 then raise exception 'INVALID_DRAFT'; end if;
      if exists(select 1 from jsonb_array_elements_text(words) w where w.value !~ '^(0|[1-9][0-9]?)$') then raise exception 'INVALID_DRAFT'; end if;
      rounds := rounds || jsonb_build_object(chapter::text,jsonb_build_object('attempt',attempt,'index',cursor_index,'ids',ids,'answers',checked_answers,'words',words));
      if cursor_index=goal and correct_count=goal then
        proofs := proofs || jsonb_build_object(chapter::text,jsonb_build_object('ids',ids,'answers',checked_answers));
      end if;
    end if;
    if chapter>1 and (rounds ? (chapter::text) or proofs ? (chapter::text) or chapter_best>0) and (best->>((chapter-1)::text))::integer<>goal-5 then raise exception 'LEVEL_LOCKED'; end if;
    best := best || jsonb_build_object(chapter::text,chapter_best);
  end loop;
  if not (rounds ? (selected_level::text)) then raise exception 'MISSING_CURRENT_ROUND'; end if;
  if selected_level>1 and (best->>((selected_level-1)::text))::integer<>5*selected_level then raise exception 'LEVEL_LOCKED'; end if;
  return jsonb_build_object('version',2,'level',selected_level,'best',best,'proofs',proofs,'rounds',rounds);
end;
$$;
revoke all on function quest_private.validate_progress(jsonb,jsonb) from public, anon, authenticated;


commit;
