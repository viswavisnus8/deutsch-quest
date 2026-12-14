(()=>{'use strict';
const norm=s=>String(s||'').normalize('NFC').toLocaleLowerCase('de-DE').replace(/[.,!?;:]/g,'').replace(/\s+/g,' ').trim();
function choose(bank,seen){const known=new Set(seen),fresh=bank.filter(w=>!known.has(w.id)),review=bank.filter(w=>known.has(w.id));let selected=[];if(fresh.length&&review.length>=4){selected=[...fresh.slice(0,6),...review.slice(0,4)];}else selected=[...fresh.slice(0,10),...review.slice(0,10)];for(const w of bank)if(selected.length<10&&!selected.some(x=>x.id===w.id))selected.push(w);return selected.slice(0,10);}
function judge(word,transcripts){const match=transcripts.find(t=>word.accepted.map(norm).includes(norm(t)));return {correct:Boolean(match),transcript:match||transcripts[0]||'',articleIncluded:Boolean(match&&norm(match)===norm(word.article+' '+word.word))};}
window.QUEST_VOCAB_LOGIC={choose,judge,norm};
})();

