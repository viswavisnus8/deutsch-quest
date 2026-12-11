(() => {
  'use strict';
  const $=id=>document.getElementById(id), key='deutsch-quest-progress-v2';
  const bank=window.DEUTSCH_QUEST_QUESTIONS;

  const byId=Object.fromEntries(bank.map(q=>[q.id,q]));
  const shuffle=items=>{const a=[...items];for(let i=a.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[a[i],a[j]]=[a[j],a[i]];}return a;};
  const total=level=>level===2?15:10;
  function fresh(attempt=0,level=1){const items=bank.filter(q=>q.level===level);const ids=level===1?items.slice(attempt%2?10:0,attempt%2?20:10).map(q=>q.id):items.map(q=>q.id);return {attempt,index:0,ids:attempt?shuffle(ids):ids,answers:{},words:[]};}
  function empty(){return {version:2,level:1,best:{1:0,2:0},proofs:{},rounds:{1:fresh()}};}
  function normalise(saved){
    if(!saved||saved.version!==2||![1,2].includes(saved.level))return empty();
    const p={version:2,level:saved.level,best:{1:0,2:0},proofs:{},rounds:{}};
    for(const level of [1,2]){
      const r=saved.rounds?.[level],n=total(level);
      if(r&&Array.isArray(r.ids)&&r.ids.length===n&&new Set(r.ids).size===n&&r.ids.every(id=>byId[id]?.level===level)&&Number.isInteger(r.index)&&r.index>=0&&r.index<=n){
        const copy={attempt:Number.isInteger(r.attempt)&&r.attempt>=0?r.attempt:0,index:r.index,ids:r.ids,answers:{},words:Array.isArray(r.words)?r.words:[]};
        for(const id of r.ids){const a=r.answers?.[id];if(a&&typeof a.given==='string')copy.answers[id]={given:a.given,correct:a.given===byId[id].answer};}
        if(r.ids.slice(0,r.index).every(id=>copy.answers[id]))p.rounds[level]=copy;
      }
      const proof=saved.proofs?.[level];
      if(proof&&Array.isArray(proof.ids)&&proof.ids.length===n&&new Set(proof.ids).size===n&&proof.ids.every(id=>byId[id]?.level===level&&proof.answers?.[id]?.given===byId[id].answer)){p.proofs[level]=proof;p.best[level]=n;}
      const score=p.rounds[level]?Object.values(p.rounds[level].answers).filter(a=>a.correct).length:0;
      p.best[level]=Math.max(p.best[level],score);
    }
    if(p.level===2&&p.best[1]!==10)p.level=1;
    p.rounds[p.level] ||= fresh(0,p.level);
    return p;
  }
  let progress=empty(),storageAvailable=true;
  try{
    const saved=JSON.parse(localStorage.getItem(key)||'null');
    if(saved)progress=normalise(saved);
    else {const old=JSON.parse(localStorage.getItem('deutsch-quest-local-demo-v1')||'null');if(old?.version===1){const migrated={version:2,level:1,rounds:{1:old},proofs:{}};if(old.index===10&&old.ids.every(id=>old.answers?.[id]?.given===byId[id]?.answer))migrated.proofs[1]={ids:old.ids,answers:old.answers};progress=normalise(migrated);}}
  }catch(_){storageAvailable=false;}
  let state=progress.rounds[progress.level];
  function save(){progress.rounds[progress.level]=state;try{localStorage.setItem(key,JSON.stringify(progress));}catch(_){storageAvailable=false;}if(!storageAvailable)document.querySelector('.demo-label span').textContent='Local sample · browser saving unavailable';dispatchEvent(new CustomEvent('quest-progress',{detail:structuredClone(progress)}));}
  const score=()=>Object.values(state.answers).filter(a=>a.correct).length;
  function updateWorld(){
    const n=score(),level=progress.level,goal=total(level);$('lights-count').textContent=n;
    document.body.dataset.chapter=String(level);
    $('chapter-title').textContent=level===1?'The Lantern Station.':'The Skybridge.';
    $('chapter-label').textContent=level===1?'CHAPTER 01 / YOUR FIRST SPARK':'CHAPTER 02 / A LITTLE FURTHER';
    $('chapter-description').textContent=level===1?'A quiet city. Ten dark windows. Your German brings the light.':'Fifteen lanterns over the valley. Build the words to cross.';
    $('world-name').textContent=level===1?'LICHTERBAHNHOF':'DIE HIMMELSBRÜCKE';
    $('world-mission').textContent=level===1?'Bring the station to life.':'Light your way across.';
    $('lights-target').textContent=level===1?'/ 10 windows lit':'/ 15 lanterns lit';
    $('station-scene').toggleAttribute('hidden',level!==1);$('bridge-scene').toggleAttribute('hidden',level!==2);
    $('level-one').classList.toggle('current',level===1);$('level-two').classList.toggle('current',level===2);$('level-one-badge').textContent=level===1?'NOW':'REVISIT';
    document.querySelectorAll('[data-bridge-light]').forEach((node,i)=>node.classList.toggle('lit',i<n));
    document.querySelectorAll('[data-window]').forEach((node,i)=>node.classList.toggle('lit',i<n));
    $('world-status').textContent=n===goal?(level===1?'The city is awake':'The bridge is glowing'):n?`${n} little sparks of German`:'The city is waiting';
    $('route').replaceChildren(...state.ids.map((id,i)=>{const span=document.createElement('span');const answer=state.answers[id];span.textContent=answer?(answer.correct?'✓':'·'):String(i+1);span.className=answer?(answer.correct?'correct':'incorrect'):(i===state.index?'current':'');span.setAttribute('aria-label',`Question ${i+1}: ${answer?(answer.correct?'correct':'review needed'):(i===state.index?'current':'not answered')}`);return span;}));
    const unlocked=progress.best[1]===10;
    $('level-two').disabled=!unlocked;$('level-two-status').textContent=unlocked?'Unlocked · 15 questions next':'Locked · pass Level 1 to unlock';$('level-two-badge').textContent=unlocked?(level===2?'NOW':'OPEN'):'LOCKED';
  }
  function choose(given){const q=byId[state.ids[state.index]];if(!q||state.answers[q.id])return;state.answers[q.id]={given,correct:given===q.answer};state.words=[];save();render();}
  function render(){
    updateWorld();
    const done=state.index===total(progress.level);
    $('question-screen').hidden=done;$('result-screen').hidden=!done;
    if(done){renderResult();return;}
    const q=byId[state.ids[state.index]],answer=state.answers[q.id];
    $('question-type').textContent=q.label;$('question-count').textContent=String(state.index+1).padStart(2,'0')+' / '+total(progress.level);$('attempt-progress').setAttribute('aria-valuemax',String(total(progress.level)));$('attempt-progress').setAttribute('aria-valuenow',String(state.index));$('attempt-bar').style.width=(state.index/total(progress.level)*100)+'%';
    $('question-heading').textContent=q.prompt;$('question-help').textContent=q.help;
    const area=$('answer-area');area.replaceChildren();
    $('check-sentence').hidden=q.type!=='build';
    if(q.type==='build'){
      state.words=state.words.filter((i,index,a)=>Number.isInteger(i)&&i>=0&&i<q.options.length&&a.indexOf(i)===index);
      const slots=document.createElement('div');slots.className='sentence-slots';slots.setAttribute('aria-label','Your sentence');
      const chosen=answer?q.answer.split(' ').map((_,i)=>i):state.words;
      if(answer){const text=document.createElement('span');text.textContent=answer.given;slots.append(text);}
      else for(const i of chosen){const chip=document.createElement('button');chip.type='button';chip.className='word-chip';chip.textContent=q.options[i];chip.setAttribute('aria-label','Remove '+q.options[i]);chip.addEventListener('click',()=>{state.words=state.words.filter(x=>x!==i);save();render();});slots.append(chip);}
      const words=document.createElement('div');words.className='word-bank';words.setAttribute('aria-label','Available words');
      q.options.forEach((word,i)=>{const chip=document.createElement('button');chip.type='button';chip.className='word-chip';chip.textContent=word;chip.disabled=Boolean(answer)||state.words.includes(i);chip.addEventListener('click',()=>{state.words.push(i);save();render();});words.append(chip);});
      area.append(slots,words);$('check-sentence').disabled=Boolean(answer)||state.words.length!==q.options.length;
    }else{
      const options=document.createElement('div');options.className='answer-options';
      q.options.forEach((text,i)=>{const button=document.createElement('button');button.className='answer-option';button.type='button';button.disabled=Boolean(answer);const letter=document.createElement('span');letter.textContent=String.fromCharCode(65+i);letter.setAttribute('aria-hidden','true');const label=document.createElement('span');label.textContent=text;button.append(letter,label);if(answer){if(text===q.answer){button.dataset.result='correct';letter.textContent='✓';}else if(text===answer.given){button.dataset.result='incorrect';letter.textContent='×';}}button.addEventListener('click',()=>choose(text));options.append(button);});area.append(options);
    }
    $('feedback').hidden=!answer;
    if(answer){$('feedback').dataset.result=answer.correct?'correct':'incorrect';$('feedback-label').textContent=answer.correct?(progress.level===1?'Richtig! A window comes to life.':'Richtig! Another lantern lights your way.'):'Not yet. Let’s learn this one.';$('feedback-explanation').textContent=q.explanation;$('feedback-answer').textContent=q.sentence||q.answer;}
    $('next').disabled=!answer;$('next').textContent=state.index===total(progress.level)-1?'See my result →':'Next question →';$('attempt-note').textContent=answer?(answer.correct?'One more phrase in your pocket.':'This one will be in your review.'):'No timer. Think it through.';
  }
  function renderResult(){
    const n=score(),goal=total(progress.level),pass=n===goal;
    if(n>progress.best[progress.level])progress.best[progress.level]=n;if(pass)progress.proofs[progress.level]={ids:state.ids,answers:state.answers};save();updateWorld();
    $('result-heading').textContent=pass?(progress.level===1?'A city full of light.':'You crossed the Skybridge.'):'Every attempt teaches you something.';$('result-mark').textContent=pass?'✦':'↻';$('result-score').textContent=n+' / '+total(progress.level);$('result-message').textContent=pass?(progress.level===1?'You lit every window. Level 2, The Skybridge, is now unlocked.':'Fifteen lanterns, fifteen correct answers. You are ready for the next chapter.'):'The next chapter unlocks at '+goal+'/'+goal+'. Review your phrases, then try again. There is no time limit.';$('preview-next').hidden=!pass;$('preview-next').textContent=progress.level===1?'Play Level 2 →':'Preview Level 3 →';
    $('review-list').replaceChildren(...state.ids.filter(id=>!state.answers[id]?.correct).map(id=>{const q=byId[id],details=document.createElement('details'),summary=document.createElement('summary'),answer=document.createElement('p'),explanation=document.createElement('p');summary.textContent=q.prompt;answer.textContent=q.sentence||q.answer;explanation.textContent=q.explanation;details.append(summary,answer,explanation);return details;}));
  }
  $('check-sentence').addEventListener('click',()=>{const q=byId[state.ids[state.index]];if(q?.type==='build'&&state.words.length===q.options.length)choose(state.words.map(i=>q.options[i]).join(' '));});
  $('next').addEventListener('click',()=>{if(!state.answers[state.ids[state.index]])return;state.index++;state.words=[];save();render();(state.index===total(progress.level)?$('result-heading'):$('question-heading')).focus({preventScroll:true});});
  function newRound(){state=fresh(state.attempt+1,progress.level);save();render();$('question-heading').focus({preventScroll:true});}
  $('retry').addEventListener('click',newRound);
  $('restart').addEventListener('click',()=>{if(confirm('Start a fresh sample round? Your current round will be replaced. Any unlocked chapter stays unlocked.'))newRound();});
  function switchLevel(level){if(level===2&&progress.best[1]!==10)return;save();progress.level=level;state=progress.rounds[level]||fresh(0,level);save();render();}
  $('level-one').addEventListener('click',()=>switchLevel(1));
  $('level-two').addEventListener('click',()=>switchLevel(2));
  $('preview-next').addEventListener('click',()=>{if(progress.level===1)switchLevel(2);else if(progress.best[2]===15)$('next-chapter').showModal();});
  window.questGame={getProgress:()=>structuredClone(progress),loadProgress(next){progress=normalise(next);state=progress.rounds[progress.level];save();render();},startGuest(){progress=empty();state=progress.rounds[1];save();render();}};
  $('close-preview').addEventListener('click',()=>$('next-chapter').close());
  save();render();
})();
