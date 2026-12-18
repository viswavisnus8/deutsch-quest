/* Keep the old question available for existing saved rounds, but not new rounds. */
window.QUEST_RETIRED_IDS=new Set(['berlin-5-08']);
window.DEUTSCH_QUEST_QUESTIONS.push({
  id:'berlin-5-meeting-point-v2',level:5,type:'choice',label:'BERLIN / FIND YOUR MEETING POINT',
  prompt:'At the Brandenburg Gate, your message says: „Treffpunkt: vor dem Haupteingang.“ Where should you wait?',
  help:'Use the meeting-point notice to choose the right place.',
  options:['Inside the café.','In front of the main entrance.','Behind the building.'],
  answer:'In front of the main entrance.',
  explanation:'Der Treffpunkt is the meeting point. Vor means in front of; der Haupteingang is the main entrance.'
});

