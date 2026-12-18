(() => {
  'use strict';
  const $=id=>document.getElementById(id), key='deutsch-quest-progress-v2';
  const bank=window.DEUTSCH_QUEST_QUESTIONS,chapters=window.QUEST_CHAPTERS,levels=Object.keys(chapters).map(Number),lastLevel=Math.max(...levels);

  const byId=Object.fromEntries(bank.map(q=>[q.id,q]));
  const shuffle=items=>{const a=[...items];for(let i=a.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[a[i],a[j]]=[a[j],a[i]];}return a;};
  const total=level=>chapters[level].goal;
  function fresh(attempt=0,level=1){const items=bank.filter(q=>q.level===level&&!window.QUEST_RETIRED_IDS?.has(q.id)),start=(attempt*15)%items.length;const ids=Array.from({length:15},(_,i)=>items[(start+i)%items.length].id);return {attempt,index:0,ids:attempt?shuffle(ids):ids,answers:{},words:[]};}
  function empty(){return {version:3,level:1,best:Object.fromEntries(levels.map(n=>[n,0])),proofs:{},rounds:{1:fresh()}};}
  const passed=(p,l)=>Boolean(p.proofs?.[l]);
  window.questLessonPassed=passed;
  function normalise(saved){
    if(!saved||![2,3].includes(saved.version)||!levels.includes(saved.level))return empty();
    const p={version:3,level:saved.level,best:Object.fromEntries(levels.map(n=>[n,0])),proofs:{},rounds:{}};
    for(const level of levels){
      let r=saved.rounds?.[level];const n=total(level);if(saved.version===2&&r&&Array.isArray(r.ids)&&r.ids.length===5+5*level&&level<=4){const ids=r.ids.slice(0,15);for(const q of bank.filter(q=>q.level===level)){if(ids.length>=15)break;if(!ids.includes(q.id))ids.push(q.id);}r={...r,ids,index:Math.min(r.index,15),answers:Object.fromEntries(Object.entries(r.answers||{}).filter(([id])=>ids.includes(id))),words:r.index>=15?[]:r.words};}
      if(r&&Array.isArray(r.ids)&&r.ids.length===n&&new Set(r.ids).size===n&&r.ids.every(id=>byId[id]?.level===level)&&Number.isInteger(r.index)&&r.index>=0&&r.index<=n){
        const copy={attempt:Number.isInteger(r.attempt)&&r.attempt>=0?r.attempt:0,index:r.index,ids:r.ids,answers:{},words:Array.isArray(r.words)?r.words:[]};
        for(const id of r.ids){const a=r.answers?.[id];if(a&&typeof a.given==='string')copy.answers[id]={given:a.given,correct:a.given===byId[id].answer};}
        if(r.ids.slice(0,r.index).every(id=>copy.answers[id]))p.rounds[level]=copy;
      }
      const proof=saved.proofs?.[level];
      if(proof&&Array.isArray(proof.ids)&&(proof.ids.length===n||(level<=4&&proof.ids.length===5+5*level))&&new Set(proof.ids).size===proof.ids.length&&proof.ids.every(id=>byId[id]?.level===level&&typeof proof.answers?.[id]?.given==='string')&&(proof.passed_with_hearts===true||proof.ids.every(id=>proof.answers[id].given===byId[id].answer))){p.proofs[level]={...proof,answers:Object.fromEntries(proof.ids.map(id=>[id,{given:proof.answers[id].given,correct:proof.answers[id].given===byId[id].answer}]))};p.best[level]=proof.ids.length===n?proof.ids.filter(id=>proof.answers[id].given===byId[id].answer).length:n;}
      const score=p.rounds[level]?Object.values(p.rounds[level].answers).filter(a=>a.correct).length:0;
      p.best[level]=Math.max(p.best[level],score);
      if(level>1&&!passed(p,level-1)){delete p.rounds[level];delete p.proofs[level];p.best[level]=0;}
    }
    if(p.level>1&&!passed(p,p.level-1))p.level=1;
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
  function save(){if(window.questHearts?.isPractice())return;progress.rounds[progress.level]=state;try{localStorage.setItem(key,JSON.stringify(progress));}catch(_){storageAvailable=false;}if(!storageAvailable)document.querySelector('.demo-label span').textContent='Local sample · browser saving unavailable';dispatchEvent(new CustomEvent('quest-progress',{detail:structuredClone(progress)}));}
  const score=()=>Object.values(state.answers).filter(a=>a.correct).length;
  function updateWorld(){
    const n=score(),level=progress.level,goal=total(level);$('lights-count').textContent=n;
    document.body.dataset.chapter=String(level);
    const ch=chapters[level];
    $('chapter-title').textContent=ch.title+'.';
    $('chapter-label').textContent='CHAPTER '+String(level).padStart(2,'0')+' / '+ch.label;
    $('chapter-description').textContent=ch.description;$('world-name').textContent=ch.world;$('world-mission').textContent=ch.mission;$('lights-target').textContent='/ '+goal+' '+ch.target;
    for(const item of Object.values(chapters))$(item.scene).toggleAttribute('hidden',item.scene!==ch.scene);
    document.querySelectorAll('[data-bridge-light],[data-window],[data-chapter-light]').forEach((node)=>{const scene=node.closest('svg');const nodes=[...scene.querySelectorAll('[data-bridge-light],[data-window],[data-chapter-light]')];node.classList.toggle('lit',nodes.indexOf(node)<n);});
    $('world-status').textContent=n===goal?'Your chapter is full of light':n===1?'1 spark of German':n?`${n} sparks of German`:'Your next adventure is waiting';
    window.questCities?.render(progress,n);
    $('route').replaceChildren(...state.ids.map((id,i)=>{const span=document.createElement('span');const answer=state.answers[id];span.textContent=answer?(answer.correct?'✓':'·'):String(i+1);span.className=answer?(answer.correct?'correct':'incorrect'):(i===state.index?'current':'');span.setAttribute('aria-label',`Question ${i+1}: ${answer?(answer.correct?'correct':'review needed'):(i===state.index?'current':'not answered')}`);return span;}));
    for(const button of document.querySelectorAll('[data-quest-level]')){const value=Number(button.dataset.questLevel),unlocked=value===1||passed(progress,value-1),ch=chapters[value];button.disabled=!unlocked;button.classList.toggle('current',value===level);button.setAttribute('aria-label','Level '+value+': '+ch.title+(unlocked?'':' — locked until Level '+(value-1)+' is complete'));button.querySelector('small').textContent=unlocked?total(value)+' questions · finish with hearts left':'Pass Level '+(value-1)+' to unlock';button.querySelector('b').textContent=unlocked?(value===level?'NOW':'OPEN'):'LOCKED';}

  }
  function activity(kind){
    const level=progress.level,answered=Object.keys(state.answers).length,practice=Boolean(window.questHearts?.isPractice());
    dispatchEvent(new CustomEvent('quest-gameplay',{detail:{kind,level,answered,correct:score(),practice,
      roundKey:JSON.stringify([level,state.attempt,state.ids]),
      passed:!practice&&(passed(progress,level)||(window.questHearts?window.questHearts.canProgress():score()===total(level)))}}));
  }
  let answering=false;
  async function choose(given){const q=byId[state.ids[state.index]],level=progress.level,round=state;if(!q||state.answers[q.id]||answering)return;
    answering=true;document.querySelectorAll('#answer-area button,#check-sentence').forEach(b=>b.disabled=true);
    try{if(window.questHearts&&!await window.questHearts.beforeAnswer(q,level,state.attempt,given))return;
      if(round!==state||level!==progress.level)return;
      state.answers[q.id]={given,correct:given===q.answer};state.words=[];
      activity('answer');save();
    }finally{answering=false;render();}
  }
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
    if(answer){$('feedback').dataset.result=answer.correct?'correct':'incorrect';$('feedback-label').textContent=answer.correct?'Richtig! Another part of your world lights up.':'Not yet. Let’s learn this one.';$('feedback-explanation').textContent=q.explanation;$('feedback-answer').textContent=q.sentence||q.answer;}
    $('next').disabled=!answer;$('next').textContent=state.index===total(progress.level)-1?'See my result →':'Next question →';$('attempt-note').textContent=answer?(answer.correct?'One more phrase in your pocket.':'This one will be in your review.'):'No timer. Think it through.';
  }
  const celebratedCities=new Set();
  function renderResult(){
    const n=score(),goal=total(progress.level),pass=passed(progress,progress.level)||(window.questHearts?window.questHearts.canProgress():n===goal);
    if(window.questHearts?.isPractice()){
      updateWorld();$('result-heading').textContent='Practice complete. Keep growing.';$('result-mark').textContent='✓';$('result-score').textContent=n+' / '+goal;
      $('result-message').textContent='Practice keeps learning open. Coins and new level unlocks are paused. Return to your saved adventure when hearts are available.';$('preview-next').hidden=true;
      $('review-list').replaceChildren(...state.ids.filter(id=>!state.answers[id]?.correct).map(id=>{const q=byId[id],details=document.createElement('details'),summary=document.createElement('summary'),answer=document.createElement('p');summary.textContent=q.prompt;answer.textContent=(q.sentence||q.answer)+' — '+q.explanation;details.append(summary,answer);return details;}));return;
    }
    if(n>progress.best[progress.level])progress.best[progress.level]=n;if(pass&&!passed(progress,progress.level))progress.proofs[progress.level]={ids:state.ids,answers:state.answers,passed_with_hearts:true};save();updateWorld();if(pass&&Object.values(window.QUEST_CITIES).some(c=>c.final===progress.level)&&!celebratedCities.has(progress.level)){celebratedCities.add(progress.level);window.questCities?.celebrate();}
    $('result-heading').textContent=pass?(progress.level===1?'A city full of light.':chapters[progress.level].title+' complete.'):'Every attempt teaches you something.';$('result-mark').textContent=pass?'✦':'↻';$('result-score').textContent=n+' / '+total(progress.level);$('result-message').textContent=pass?(progress.level<lastLevel?'Lesson complete! Level '+(progress.level+1)+', '+chapters[progress.level+1].title+', is now unlocked.':'Your everyday world is full of light. More lessons to be added soon.'):'No hearts left: this lesson cannot unlock the next yet. Practise or wait for your five shared hearts to refill.';$('preview-next').hidden=!pass;$('preview-next').textContent=progress.level<lastLevel?'Play Level '+(progress.level+1):'More lessons soon';
    $('review-list').replaceChildren(...state.ids.filter(id=>!state.answers[id]?.correct).map(id=>{const q=byId[id],details=document.createElement('details'),summary=document.createElement('summary'),answer=document.createElement('p'),explanation=document.createElement('p');summary.textContent=q.prompt;answer.textContent=q.sentence||q.answer;explanation.textContent=q.explanation;details.append(summary,answer,explanation);return details;}));
  }
  $('check-sentence').addEventListener('click',()=>{const q=byId[state.ids[state.index]];if(q?.type==='build'&&state.words.length===q.options.length)choose(state.words.map(i=>q.options[i]).join(' '));});
  $('next').addEventListener('click',()=>{if(!state.answers[state.ids[state.index]])return;state.index++;state.words=[];if(state.index===total(progress.level))activity('finished');save();render();(state.index===total(progress.level)?$('result-heading'):$('question-heading')).focus({preventScroll:true});});
  function newRound(){if(answering)return;state=fresh(state.attempt+1,progress.level);save();render();$('question-heading').focus({preventScroll:true});}
  $('retry').addEventListener('click',newRound);
  $('restart').addEventListener('click',()=>{if(confirm('Restart this lesson? Your current round will start again. Unlocked lessons and earned coins are kept.'))newRound();});
  function switchLevel(level){if(answering||!chapters[level]||(level>1&&!passed(progress,level-1)))return;save();progress.level=level;state=progress.rounds[level]||fresh(0,level);save();render();}
  document.querySelectorAll('[data-quest-level]').forEach(button=>button.addEventListener('click',()=>switchLevel(Number(button.dataset.questLevel))));
  $('journey-select').addEventListener('change',event=>switchLevel(Number(event.target.value)));
  $('preview-next').addEventListener('click',()=>{if(!passed(progress,progress.level))return;if(progress.level<lastLevel)switchLevel(progress.level+1);else $('next-chapter').showModal();});
  window.questGame={refresh:()=>render(),getProgress:()=>structuredClone(window.questHearts?.savedProgress()||progress),loadProgress(next){progress=normalise(next);state=progress.rounds[progress.level];save();render();},startGuest(){progress=empty();state=progress.rounds[1];save();render();}};
  $('close-preview').addEventListener('click',()=>$('next-chapter').close());
  save();render();
})();


