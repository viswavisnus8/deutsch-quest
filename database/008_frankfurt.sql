-- Frankfurt addition. All player records and existing answers are preserved.
begin;
create table if not exists quest_private.questions_v4(id text primary key,level integer not null check(level between 1 and 16),answer text not null);
alter table quest_private.questions_v4 enable row level security;
revoke all on quest_private.questions_v4 from public,anon,authenticated;
insert into quest_private.questions_v4(id,level,answer) values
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
('clock-finale',4,'Wenn ich Zeit habe, komme ich mit.'),
('berlin-5-01',5,'Ich heiße Alex.'),
('berlin-5-02',5,'Where are you from?'),
('berlin-5-03',5,'Ich komme aus Indien.'),
('berlin-5-04',5,'Ich wohne in Berlin.'),
('berlin-5-05',5,'Wie heißt du?'),
('berlin-5-06',5,'Guten Tag!'),
('berlin-5-07',5,'Nice to meet you!'),
('berlin-5-08',5,'Wir lernen Deutsch.'),
('berlin-5-09',5,'Sprechen Sie Englisch?'),
('berlin-5-10',5,'Ich spreche ein bisschen Deutsch.'),
('berlin-5-11',5,'Können Sie das bitte wiederholen?'),
('berlin-5-12',5,'Wo ist der Treffpunkt?'),
('berlin-5-13',5,'It is my first time here.'),
('berlin-5-14',5,'Das ist mein Freund.'),
('berlin-5-15',5,'Bis später!'),
('berlin-6-01',6,'15 euros'),
('berlin-6-02',6,'Zwölf Euro fünfzig.'),
('berlin-6-03',6,'At 14:00'),
('berlin-6-04',6,'Zwei Eintrittskarten, bitte.'),
('berlin-6-05',6,'Children younger than six'),
('berlin-6-06',6,'Halb zehn.'),
('berlin-6-07',6,'03:15'),
('berlin-6-08',6,'Arrive ten minutes earlier.'),
('berlin-6-09',6,'Wie lange dauert die Führung?'),
('berlin-6-10',6,'60 minutes'),
('berlin-6-11',6,'Kann ich mit Karte bezahlen?'),
('berlin-6-12',6,'Cash payment only'),
('berlin-6-13',6,'Vierundzwanzig Euro.'),
('berlin-6-14',6,'The lift leaves in five minutes.'),
('berlin-6-15',6,'morgen'),
('berlin-7-01',7,'Das Gebäude ist alt.'),
('berlin-7-02',7,'klein'),
('berlin-7-03',7,'Ich finde die Ausstellung interessant.'),
('berlin-7-04',7,'Next to the door'),
('berlin-7-05',7,'Das Museum ist größer als das Café.'),
('berlin-7-06',7,'Ich sehe mir lieber Gemälde an.'),
('berlin-7-07',7,'Touching the exhibits'),
('berlin-7-08',7,'Darf man hier fotografieren?'),
('berlin-7-09',7,'Admission is free today.'),
('berlin-7-10',7,'Ich möchte dieses Bild sehen.'),
('berlin-7-11',7,'Between two windows'),
('berlin-7-12',7,'Welcher Raum ist ruhiger?'),
('berlin-7-13',7,'Es gibt viele Besucher.'),
('berlin-7-14',7,'I like the exhibition.'),
('berlin-7-15',7,'Ich möchte eine kurze Pause machen.'),
('berlin-8-01',8,'Registration'),
('berlin-8-02',8,'Your identity document'),
('berlin-8-03',8,'At the west entrance'),
('berlin-8-04',8,'In front of the building'),
('berlin-8-05',8,'Wir müssen hier warten.'),
('berlin-8-06',8,'The appointment was rescheduled.'),
('berlin-8-07',8,'At reception'),
('berlin-8-08',8,'Wo kann ich meine Tasche abgeben?'),
('berlin-8-09',8,'The check'),
('berlin-8-10',8,'Ich warte, weil mein Freund spät kommt.'),
('berlin-8-11',8,'A confirmation'),
('berlin-8-12',8,'The tour will not take place.'),
('berlin-8-13',8,'Zuerst lesen wir, dann stellen wir Fragen.'),
('berlin-8-14',8,'Keep the path clear.'),
('berlin-8-15',8,'Könnten Sie mir helfen?'),
('berlin-9-01',9,'Diese Farben gefallen mir.'),
('berlin-9-02',9,'blau'),
('berlin-9-03',9,'Meiner Meinung nach ist das Bild hoffnungsvoll.'),
('berlin-9-04',9,'It reminds me of my home country.'),
('berlin-9-05',9,'Ich stimme dir zu.'),
('berlin-9-06',9,'Ich sehe das etwas anders.'),
('berlin-9-07',9,'Curious'),
('berlin-9-08',9,'Das rote Bild gefällt mir besser als das grüne.'),
('berlin-9-09',9,'Was bedeutet dieses Symbol?'),
('berlin-9-10',9,'Peace'),
('berlin-9-11',9,'Wir sollten andere Meinungen respektieren.'),
('berlin-9-12',9,'Stay outside despite the rain'),
('berlin-9-13',9,'Das Bild erzählt eine Geschichte.'),
('berlin-9-14',9,'Was hältst du davon?'),
('berlin-9-15',9,'Ich freue mich, dass wir zusammen hier sind.'),
('berlin-10-01',10,'Woher kommen Sie?'),
('berlin-10-02',10,'Viertel vor fünf am Nachmittag.'),
('berlin-10-03',10,'Fünfzehn Euro.'),
('berlin-10-04',10,'Ich möchte morgen das Museum besuchen.'),
('berlin-10-05',10,'Opposite the café'),
('berlin-10-06',10,'Dieses Gebäude ist älter als das andere.'),
('berlin-10-07',10,'Arrive ten minutes before the start.'),
('berlin-10-08',10,'Wir gehen zu Fuß, weil das Wetter schön ist.'),
('berlin-10-09',10,'I lost my ticket or card.'),
('berlin-10-10',10,'Könnten Sie bitte langsamer sprechen?'),
('berlin-10-11',10,'Das blaue Bild gefällt mir am besten.'),
('berlin-10-12',10,'Having enough time'),
('berlin-10-13',10,'Ich verstehe dich, aber ich sehe das anders.'),
('berlin-10-14',10,'Zuerst der Turm, dann das Museum.'),
('berlin-10-15',10,'Ich freue mich auf die nächste Stadt.'),
('frankfurt-11-01',11,'Wie komme ich zum Rathaus?'),
('frankfurt-11-02',11,'Right by the square'),
('frankfurt-11-03',11,'vor'),
('frankfurt-11-04',11,'Ich bin noch nie hier gewesen.'),
('frankfurt-11-05',11,'Stay together'),
('frankfurt-11-06',11,'The tour does not begin until eleven.'),
('frankfurt-11-07',11,'für'),
('frankfurt-11-08',11,'Könnten Sie mir den Treffpunkt auf der Karte zeigen?'),
('frankfurt-11-09',11,'Leaving bicycles here'),
('frankfurt-11-10',11,'The old town'),
('frankfurt-11-11',11,'Wir haben die Führung schon gebucht.'),
('frankfurt-11-12',11,'The new meeting location'),
('frankfurt-11-13',11,'sind'),
('frankfurt-11-14',11,'The side entrance'),
('frankfurt-11-15',11,'Lass uns gemeinsam die Altstadt erkunden.'),
('frankfurt-12-01',12,'Walk across the bridge'),
('frankfurt-12-02',12,'der'),
('frankfurt-12-03',12,'Der Fluss fließt durch die Stadt.'),
('frankfurt-12-04',12,'Right on the other side'),
('frankfurt-12-05',12,'bis'),
('frankfurt-12-06',12,'Gibt es einen anderen Weg über den Fluss?'),
('frankfurt-12-07',12,'Construction work'),
('frankfurt-12-08',12,'A diversion or alternative route'),
('frankfurt-12-09',12,'Wir sollten den anderen Weg nehmen.'),
('frankfurt-12-10',12,'About twelve minutes'),
('frankfurt-12-11',12,'wo'),
('frankfurt-12-12',12,'Ich gehe lieber zu Fuß, als mit dem Bus zu fahren.'),
('frankfurt-12-13',12,'The surface is slippery.'),
('frankfurt-12-14',12,'Wir sind gestern über die Brücke gegangen.'),
('frankfurt-12-15',12,'By the riverbank'),
('frankfurt-13-01',13,'Wie weit kann man von hier aus sehen?'),
('frankfurt-13-02',13,'kleiner'),
('frankfurt-13-03',13,'When the wind is strong'),
('frankfurt-13-04',13,'Ich habe Höhenangst.'),
('frankfurt-13-05',13,'The lift does not stop on every floor.'),
('frankfurt-13-06',13,'desto'),
('frankfurt-13-07',13,'Die Aussicht ist heute besonders klar.'),
('frankfurt-13-08',13,'Step back from the window'),
('frankfurt-13-09',13,'Wenn das Wetter besser wird, fahren wir nach oben.'),
('frankfurt-13-10',13,'Yes, Sunday is included.'),
('frankfurt-13-11',13,'wann'),
('frankfurt-13-12',13,'Das höhere Gebäude steht links.'),
('frankfurt-13-13',13,'Fog'),
('frankfurt-13-14',13,'Wir konnten den Fluss sehen.'),
('frankfurt-13-15',13,'Könnten Sie bitte ein Foto von uns machen?'),
('frankfurt-14-01',14,'From 19:00'),
('frankfurt-14-02',14,'das'),
('frankfurt-14-03',14,'Ich habe die Karten gestern online gebucht.'),
('frankfurt-14-04',14,'The performance was cancelled.'),
('frankfurt-14-05',14,'Sold out'),
('frankfurt-14-06',14,'ändern'),
('frankfurt-14-07',14,'Könnten wir nebeneinander sitzen?'),
('frankfurt-14-08',14,'Thirty minutes after the event ends'),
('frankfurt-14-09',14,'Leider kann ich doch nicht kommen.'),
('frankfurt-14-10',14,'Turn your phone off'),
('frankfurt-14-11',14,'ob dieser'),
('frankfurt-14-12',14,'Das Konzert war spannender als erwartet.'),
('frankfurt-14-13',14,'The performance continues.'),
('frankfurt-14-14',14,'Wir haben den Anfang verpasst, weil der Zug zu spät war.'),
('frankfurt-14-15',14,'Gilt die Karte auch für die Rückfahrt?'),
('frankfurt-15-01',15,'Stay on the paths'),
('frankfurt-15-02',15,'weniger'),
('frankfurt-15-03',15,'Watering the plants'),
('frankfurt-15-04',15,'Obwohl es draußen kalt ist, ist es hier warm.'),
('frankfurt-15-05',15,'The greenhouse'),
('frankfurt-15-06',15,'falls'),
('frankfurt-15-07',15,'Bitte lassen Sie keinen Müll zurück.'),
('frankfurt-15-08',15,'A route designed without access barriers'),
('frankfurt-15-09',15,'Die Blätter sind gelb geworden.'),
('frankfurt-15-10',15,'The tour is cancelled.'),
('frankfurt-15-11',15,'machen'),
('frankfurt-15-12',15,'Ich möchte wissen, woher diese Pflanze kommt.'),
('frankfurt-15-13',15,'Keep dogs on a lead'),
('frankfurt-15-14',15,'Je länger wir gehen, desto müder werde ich.'),
('frankfurt-15-15',15,'Es hat sich gelohnt, hierherzukommen.'),
('frankfurt-16-01',16,'Wie komme ich in die Altstadt?'),
('frankfurt-16-02',16,'To the riverbank'),
('frankfurt-16-03',16,'gegangen'),
('frankfurt-16-04',16,'At 19:00'),
('frankfurt-16-05',16,'Können wir unsere Reservierung ändern?'),
('frankfurt-16-06',16,'Because of strong wind'),
('frankfurt-16-07',16,'Ich wusste nicht, dass die Führung abgesagt wurde.'),
('frankfurt-16-08',16,'desto'),
('frankfurt-16-09',16,'Some routes may have access barriers.'),
('frankfurt-16-10',16,'Könnten Sie langsamer sprechen, damit ich Sie verstehen kann?'),
('frankfurt-16-11',16,'Friday'),
('frankfurt-16-12',16,'Wir sind zusammengeblieben, obwohl es voll war.'),
('frankfurt-16-13',16,'auf'),
('frankfurt-16-14',16,'Take your rubbish with you.'),
('frankfurt-16-15',16,'Ich kann meine Pläne jetzt klarer erklären.')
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
     or coalesce(payload->>'level','') not in ('1','2','3','4','5','6','7','8','9','10','11','12','13','14','15','16') then
    raise exception 'INVALID_PROGRESS';
  end if;
  selected_level := (payload->>'level')::integer;
  for chapter in 1..16 loop
    goal := case when chapter<=4 then 5+5*chapter else 15 end;
    old_best := least(goal,greatest(0,coalesce((previous->'best'->>chapter::text)::integer,0)));
    chapter_best := old_best;
    proof := payload->'proofs'->chapter::text;
    if proof is not null and proof <> 'null'::jsonb then
      if jsonb_typeof(proof->'ids') is distinct from 'array' or jsonb_typeof(proof->'answers') is distinct from 'object' then raise exception 'INVALID_PROOF'; end if;
      ids := proof->'ids'; answers := proof->'answers';
      if jsonb_array_length(ids)<>goal or (select count(distinct value) from jsonb_array_elements_text(ids))<>goal then raise exception 'INVALID_PROOF'; end if;
      select count(*) into valid_count from jsonb_array_elements_text(ids) i
      join quest_private.questions_v4 q on q.id=i.value and q.level=chapter
      where answers->i.value->>'given'=q.answer;
      if valid_count<>goal then raise exception 'INVALID_PROOF'; end if;
      checked_answers := '{}'::jsonb;
      for question_id in select value from jsonb_array_elements_text(ids) loop
        select q.answer into canonical from quest_private.questions_v4 q where q.id=question_id;
        checked_answers := checked_answers || jsonb_build_object(question_id,jsonb_build_object('given',canonical,'correct',true));
      end loop;
      proofs := proofs || jsonb_build_object(chapter::text,jsonb_build_object('ids',ids,'answers',checked_answers));
      chapter_best := goal;
    elsif previous->'proofs'->chapter::text is not null then
      proofs := proofs || jsonb_build_object(chapter::text,previous->'proofs'->chapter::text);
    end if;

    r := coalesce(nullif(payload->'rounds'->chapter::text,'null'::jsonb), previous->'rounds'->chapter::text);
    if r is not null and r <> 'null'::jsonb then
      if jsonb_typeof(r->'ids') is distinct from 'array' or jsonb_typeof(r->'answers') is distinct from 'object'
         or coalesce(r->>'index','') !~ '^(0|[1-9][0-9]*)$' or coalesce(r->>'attempt','') !~ '^(0|[1-9][0-9]*)$' then raise exception 'INVALID_ROUND'; end if;
      ids := r->'ids'; answers := r->'answers'; cursor_index := (r->>'index')::integer; attempt := (r->>'attempt')::integer;
      if jsonb_array_length(ids)<>goal or cursor_index>goal or attempt>100000
         or (select count(distinct value) from jsonb_array_elements_text(ids))<>goal then raise exception 'INVALID_ROUND'; end if;
      select count(*) into valid_count from jsonb_array_elements_text(ids) i join quest_private.questions_v4 q on q.id=i.value and q.level=chapter;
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
          select q.answer into canonical from quest_private.questions_v4 q where q.id=question_id;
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
    if chapter>1 and (rounds ? (chapter::text) or proofs ? (chapter::text) or chapter_best>0) and (best->>((chapter-1)::text))::integer<>(case when chapter<=5 then 5*chapter else 15 end) then raise exception 'LEVEL_LOCKED'; end if;
    best := best || jsonb_build_object(chapter::text,chapter_best);
  end loop;
  if not (rounds ? (selected_level::text)) then raise exception 'MISSING_CURRENT_ROUND'; end if;
  if selected_level>1 and (best->>((selected_level-1)::text))::integer<>(case when selected_level<=5 then 5*selected_level else 15 end) then raise exception 'LEVEL_LOCKED'; end if;
  return jsonb_build_object('version',2,'level',selected_level,'best',best,'proofs',proofs,'rounds',rounds);
end;
$$;
revoke all on function quest_private.validate_progress(jsonb,jsonb) from public, anon, authenticated;



commit;
