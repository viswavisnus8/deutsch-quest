(()=>{'use strict';
const $=id=>document.getElementById(id),key='deutsch-quest-guest-hearts-v1',DAY=86400000;
let remaining=5,resetAt=null,offset=0,practice=false,snapshot=null,busy=false,generation=0,request=0,ready=false;
const signed=()=>Boolean(window.questRewardsCloud?.state().signedIn);
function guest(){try{const h=JSON.parse(localStorage.getItem(key)||'null');return h&&Number.isInteger(h.remaining)&&h.remaining>=0&&h.remaining<=5?h:{remaining:5,reset_at:null};}catch(_){return {remaining:5,reset_at:null};}}
function paint(){
 const icons=$('heart-icons');if(!icons)return;
 icons.textContent='♥'.repeat(remaining)+'♡'.repeat(5-remaining);
 $('open-hearts').setAttribute('aria-label',remaining+' of 5 hearts. '+(practice?'Practice mode.':'Adventure mode.'));
 $('heart-total').textContent=remaining+'/5';
 $('hearts-heading').textContent=remaining?'Your adventure hearts':'Keep learning in practice';
 $('hearts-summary').textContent=remaining+' of 5 hearts remaining';
 const seconds=resetAt?Math.max(0,Math.ceil((Date.parse(resetAt)-(Date.now()+offset))/1000)):0;
 $('hearts-countdown').textContent=resetAt?'All 5 hearts return in '+Math.floor(seconds/3600).toString().padStart(2,'0')+'h '+Math.floor(seconds%3600/60).toString().padStart(2,'0')+'m '+(seconds%60).toString().padStart(2,'0')+'s.':'Your hearts are full.';
 $('hearts-account').textContent=signed()?'Synced to your account across devices.':'Saved on this browser. Sign in to sync hearts across devices.';
 $('hearts-mode').textContent=practice?'Practice · no coins or level unlocks':remaining?'Adventure · mistakes use one heart':'0 hearts · practice is available';
 $('hearts-practice').hidden=practice;
 $('hearts-return').hidden=!practice||!remaining||!ready;
 $('hearts-banner').hidden=remaining>0&&!practice;
 $('hearts-banner-text').textContent=practice?'Practice mode: learn freely. Coins and level unlocks are paused.':'Your hearts are empty. Keep practising while they refill.';
 $('hearts-banner-action').textContent=practice&&remaining?'Return to adventure':'Practise now';
 $('hearts-banner-action').hidden=practice&&!remaining;
}
function apply(h){const before=ready&&remaining>0;if(!h||!Number.isInteger(h.remaining)||h.remaining<0||h.remaining>5)return;remaining=h.remaining;resetAt=h.reset_at||null;if(h.server_now)offset=Date.parse(h.server_now)-Date.now();ready=true;paint();if(before!==(remaining>0))window.questGame?.refresh();}
async function refresh(){const token=generation,seq=++request;
 if(!signed()){let h=guest();if(h.reset_at&&Date.parse(h.reset_at)<=Date.now()){h={remaining:5,reset_at:null};try{localStorage.setItem(key,JSON.stringify(h));}catch(_){}}if(token===generation)apply(h);return;}
 try{const {data,error}=await window.questRewardsCloud.rpc('quest_hearts');if(token!==generation||seq!==request)return;if(error)throw error;apply(data);}catch(_){if(token===generation){ready=false;$('hearts-message').textContent='Heart sync is unavailable. Practice still works; reconnect to continue your adventure.';paint();}}
}
function startPractice(){if(practice)return;snapshot=window.questGame?.getProgress();practice=true;paint();window.questGame?.refresh();}
function returnAdventure(){if(!remaining||!ready)return;const old=snapshot;practice=false;snapshot=null;paint();if(old)window.questGame?.loadProgress(old);}
async function beforeAnswer(q,level,attempt,given){
 if(practice)return true;
 if(busy)return false;
 if(!navigator.onLine||!window.questRewardsCloud?.state().ready){startPractice();$('hearts-message').textContent='Practice mode while your account connects. Adventure progress is kept safe.';return true;}
 busy=true;$('hearts-message').textContent='';
 try{
  if(signed()){
   const token=generation;const {data,error}=await window.questRewardsCloud.rpc('quest_answer',{p_level:level,p_attempt:attempt,p_question:q.id,p_given:given});
   if(token!==generation)return false;if(error)throw error;apply(data);
   if(!data.allowed){startPractice();return true;}
  }else{
   await refresh();if(!remaining){startPractice();return true;}
   if(given!==q.answer){remaining--;resetAt ||= new Date(Date.now()+DAY).toISOString();try{localStorage.setItem(key,JSON.stringify({remaining,reset_at:resetAt}));}catch(_){}paint();}
  }
  return true;
 }catch(_){$('hearts-message').textContent='Heart check did not finish. Retry the same answer to avoid duplicate charges, or choose practice using the hearts button.';return false;}
 finally{busy=false;}
}
window.questHearts={beforeAnswer,isPractice:()=>practice,savedProgress:()=>snapshot,canProgress:()=>ready&&remaining>0&&!practice,refresh,apply,startPractice};
$('open-hearts').addEventListener('click',()=>{$('hearts-dialog').showModal();refresh();});
$('close-hearts').addEventListener('click',()=>$('hearts-dialog').close());
$('hearts-practice').addEventListener('click',()=>{startPractice();$('hearts-dialog').close();});
$('hearts-return').addEventListener('click',()=>{returnAdventure();$('hearts-dialog').close();});
$('hearts-banner-action').addEventListener('click',()=>practice&&remaining?returnAdventure():startPractice());
addEventListener('quest-identity',()=>{generation++;ready=false;practice=false;snapshot=null;remaining=5;resetAt=null;offset=0;paint();refresh();});
addEventListener('quest-hearts-ready',()=>refresh());addEventListener('quest-cloud-saved',()=>refresh());addEventListener('online',()=>refresh());
addEventListener('focus',()=>refresh());document.addEventListener('visibilitychange',()=>{if(!document.hidden)refresh();});
addEventListener('storage',event=>{if(event.key===key&&!signed())refresh();});
let resetCheck=0;setInterval(()=>{paint();if(resetAt&&Date.parse(resetAt)<=Date.now()+offset&&Date.now()-resetCheck>15000){resetCheck=Date.now();refresh();}},1000);
paint();refresh();
})();
