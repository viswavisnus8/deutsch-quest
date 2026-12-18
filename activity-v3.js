/* First-party learning statistics. Random guest ID; signed-in identity is
   verified by Supabase. No email, username, answer text or fingerprinting. */
(()=>{
 'use strict';
 if(!['viswavisnus.com','www.viswavisnus.com'].includes(location.hostname))return;
 if(navigator.globalPrivacyControl===true||navigator.doNotTrack==='1'||window.doNotTrack==='1')return;
 const c=window.QUEST_CONFIG||{},prefix='quest-activity-v3:',uuid=()=>crypto.randomUUID();
 if(!/^https:\/\/[a-z0-9-]+\.supabase\.co\/?$/i.test(c.supabaseUrl||'')||!c.supabasePublishableKey||!globalThis.crypto?.subtle)return;
 const read=(key,fallback)=>{try{return JSON.parse(localStorage.getItem(prefix+key))??fallback;}catch(_){return fallback;}};
 const write=(key,value)=>{try{localStorage.setItem(prefix+key,JSON.stringify(value));}catch(_){/* Remain usable with memory-only retries. */}};
 let browser=read('browser',null);if(!/^[a-f0-9-]{36}$/i.test(browser||'')){browser=uuid();write('browser',browser);}
 const session=uuid(),inflight=new Set(),memory=new Map();let busy=false,retry=0,chain=Promise.resolve();
 const identity=()=>window.questActivityCloud?.state?.()||{ready:false,userId:null};
 let lastUser=identity().userId||null;
 const bucket=scope=>scope?'account:'+scope:'guest';
 function pending(scope){
   const k=bucket(scope),disk=read('queue:'+k,[]),m=memory.get(k)||[];
   const rows=new Map([...disk,...m].filter(x=>x?.event_id&&Date.parse(x.occurred_at)>Date.now()-30*86400000).map(x=>[x.event_id,x]));
   return [...rows.values()];
 }
 function save(scope,rows){memory.set(bucket(scope),rows);write('queue:'+bucket(scope),rows);}
 async function send(rows,scope){
   if(scope){const a=identity();if(!a.ready||a.userId!==scope)throw Error('Identity changed');
     let timer;try{const r=await Promise.race([window.questActivityCloud.record(rows,scope),new Promise((_,reject)=>{timer=setTimeout(()=>reject(Error('Activity timeout')),10000);})]);if(r.error)throw r.error;return;}finally{clearTimeout(timer);}}
   const abort=new AbortController(),timer=setTimeout(()=>abort.abort(),10000);
   try{const r=await fetch(c.supabaseUrl.replace(/\/$/,'')+'/rest/v1/rpc/record_quest_activity_v3',{
     method:'POST',mode:'cors',credentials:'omit',referrerPolicy:'no-referrer',keepalive:true,
     headers:{apikey:c.supabasePublishableKey,'content-type':'application/json'},body:JSON.stringify({p_events:rows}),signal:abort.signal
   });if(!r.ok)throw Error('Activity retry pending');}finally{clearTimeout(timer);}
 }
 async function drain(){
   if(busy||navigator.onLine===false||!identity().ready)return;
   busy=true;let failed=false;
   try{
     // Guest backlog always uses the anonymous transport; account backlog only its own session.
     for(const scope of [null,...(identity().userId?[identity().userId]:[])]){
       const rows=pending(scope);if(!rows.length)continue;const batch=rows.slice(0,30);
       await send(batch,scope);const ids=new Set(batch.map(x=>x.event_id));save(scope,pending(scope).filter(x=>!ids.has(x.event_id)));
     }
     retry=0;
   }catch(_){failed=true;retry++;}
   finally{busy=false;const has=pending(null).length||(identity().userId&&pending(identity().userId).length);
     if(has)setTimeout(drain,failed?Math.min(60000,1500*2**Math.min(retry,5)):0);}
 }
 async function record(d,scope,device){
   if(!d||!['answer','finished'].includes(d.kind)||!Number.isInteger(d.level)||!window.QUEST_CHAPTERS?.[d.level]||
      !Number.isInteger(d.answered)||d.answered<1||d.answered>15||!Number.isInteger(d.correct)||d.correct<0||d.correct>d.answered||!d.roundKey)return;
   const mode=d.practice?'practice':'lesson';
   const bytes=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(d.roundKey));
   const attempt=[...new Uint8Array(bytes)].map(x=>x.toString(16).padStart(2,'0')).join('');
   const key=[scope||device,attempt,mode,d.answered,d.correct,d.passed===true].join(':');
   if(inflight.has(key))return;inflight.add(key);
   const row={event_id:uuid(),browser_id:device,session_id:session,attempt_key:attempt,level:d.level,mode,
     answered:d.answered,correct:d.correct,finished:d.answered===15,passed:!d.practice&&d.answered===15&&d.passed===true,occurred_at:new Date().toISOString()};
   save(scope,[...pending(scope),row]);drain();
 }
 addEventListener('quest-gameplay',event=>{
   const d=event.detail,scope=identity().userId||null,device=browser;
   // Serialize hashing to preserve accepted-answer order. No loaded-progress or click guesses.
   chain=chain.then(()=>record(d,scope,device)).catch(()=>{});
 });
 function resume(){retry=0;drain();}
 addEventListener('quest-identity',()=>{
   const next=identity().userId||null;
   if(lastUser&&lastUser!==next){browser=uuid();write('browser',browser);}
   lastUser=next;resume();
 });
 addEventListener('quest-activity-ready',resume);
 addEventListener('online',resume);addEventListener('pageshow',resume);addEventListener('pagehide',resume);
 document.addEventListener('visibilitychange',resume);
 setTimeout(resume,1500);
})();

