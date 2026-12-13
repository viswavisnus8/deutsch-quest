(()=>{
'use strict';
const bank=window.QUEST_VOCABULARY||[],dialog=document.getElementById('speaking-lab'),list=document.getElementById('vocab-list');if(!dialog||!list||!bank.length)return;
const seen=new Set();let observedLevel=null,timer=null;const status=document.getElementById('cloud-status');
function level(){const selected=document.getElementById('journey-select');const value=Number(selected?.value||1);return Number.isInteger(value)&&value>=1&&value<=28?value:1;}
function wordsFor(n){const start=((n-1)*10)%bank.length;return Array.from({length:Math.min(10,bank.length)},(_,i)=>bank[(start+i)%bank.length]);}
function render(n){document.getElementById('vocab-lesson-label').textContent='BEFORE LEVEL '+n+' / OPTIONAL VOCABULARY';list.replaceChildren(...wordsFor(n).map((word,i)=>{const button=document.createElement('button');button.type='button';button.dataset.vocabId=word.id;button.setAttribute('aria-pressed','false');button.setAttribute('aria-label','Practise '+word.article+' '+word.word+' — '+word.english);const num=document.createElement('span');num.className='vocab-list-number';num.textContent=String(i+1).padStart(2,'0');const german=document.createElement('strong');german.lang='de';german.textContent=word.article+' '+word.word;const english=document.createElement('small');english.textContent=word.english;button.append(num,german,english);button.addEventListener('click',()=>{document.dispatchEvent(new CustomEvent('quest-select-vocabulary',{detail:{id:word.id}}));document.getElementById('vocab-practice-area').scrollIntoView({block:'start',behavior:'auto'});});return button;}));document.dispatchEvent(new CustomEvent('quest-select-vocabulary',{detail:{id:wordsFor(n)[0].id}}));}
function show(n){render(n);if(!dialog.open)dialog.showModal();dialog.scrollTop=0;}
function consider(){const n=level();if(/loading|restoring|connecting/i.test(status?.textContent||''))return;if(document.querySelector('dialog[open]:not(#speaking-lab)'))return;if(observedLevel===n)return;observedLevel=n;if(seen.has(n))return;seen.add(n);show(n);}
function queue(){clearTimeout(timer);timer=setTimeout(consider,450);}
document.getElementById('vocab-skip').addEventListener('click',()=>dialog.close());document.getElementById('vocab-start-lesson').addEventListener('click',()=>dialog.close());
document.getElementById('open-speaking').addEventListener('click',()=>{render(level());dialog.scrollTop=0;});document.getElementById('account-dialog')?.addEventListener('close',queue);
const observer=new MutationObserver(queue);for(const id of ['chapter-title','chapter-label','cloud-status','journey-select']){const node=document.getElementById(id);if(node)observer.observe(node,{childList:true,subtree:true,characterData:true,attributes:id==='journey-select'});}document.getElementById('journey-select')?.addEventListener('change',queue);queue();setTimeout(()=>{if(observedLevel===null){const n=level();observedLevel=n;seen.add(n);show(n);}},9000);
})();

