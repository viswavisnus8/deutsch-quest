/* Anonymous, best-effort play statistics. No cookies, persistent analytics IDs,
   emails, account IDs, answer text, or saved progress are transmitted. */
(()=>{
  'use strict';
  if(!['viswavisnus.com','www.viswavisnus.com'].includes(location.hostname))return;
  if(navigator.globalPrivacyControl===true||navigator.doNotTrack==='1'||window.doNotTrack==='1')return;
  const config=window.QUEST_CONFIG||{};
  if(!/^https:\/\/[a-z0-9-]+\.supabase\.co\/?$/i.test(config.supabaseUrl||'')||!config.supabasePublishableKey||!globalThis.crypto?.randomUUID)return;
  // One session per page load; deliberately not an identity across visits/devices.
  const sessionId=crypto.randomUUID(),seenLevels=new Set(),completed=new Set(),finished=new Set(),queue=[];
  let started=false,sending=false;
  function emit(type,level){queue.push({payload:{p_event_id:crypto.randomUUID(),p_session_id:sessionId,p_event_type:type,p_level:level},attempts:0});drain();}
  async function drain(){
    if(sending||!queue.length||navigator.onLine===false)return;sending=true;
    const item=queue[0],abort=new AbortController(),timeout=setTimeout(()=>abort.abort(),8000);
    try{
      const result=await fetch(config.supabaseUrl.replace(/\/$/,'')+'/rest/v1/rpc/record_quest_activity',{
        method:'POST',mode:'cors',credentials:'omit',referrerPolicy:'no-referrer',keepalive:true,
        headers:{apikey:config.supabasePublishableKey,'content-type':'application/json'},
        body:JSON.stringify(item.payload),signal:abort.signal
      });
      if(!result.ok){if(result.status>=400&&result.status<500&&![408,429].includes(result.status)){queue.shift();return;}throw Error('Statistics unavailable');}queue.shift();
    }catch(_){item.attempts++;}
    finally{clearTimeout(timeout);sending=false;if(queue.length&&item.attempts<3)setTimeout(drain,item.attempts?1500:0);}
  }
  function touch(level){
    if(!Number.isInteger(level)||!window.QUEST_CHAPTERS?.[level])return false;
    if(!started){started=true;emit('play_started',0);}
    if(!seenLevels.has(level)){seenLevels.add(level);emit('lesson_started',level);}
    return true;
  }
  function finish(level,perfect){
    if(!touch(level))return;
    if(!finished.has(level)){finished.add(level);emit('lesson_finished',level);}
    if(perfect&&!completed.has(level)){completed.add(level);emit('lesson_completed',level);}
  }
  // Explicit game signals include practice, even though practice does not save progress.
  addEventListener('quest-gameplay',event=>{
    const d=event.detail;if(!d||!['answer','finished'].includes(d.kind))return;
    if(d.kind==='finished')finish(d.level,d.perfect===true);else touch(d.level);
  });
  function resume(){for(const item of queue)item.attempts=0;drain();}
  addEventListener('online',resume);
  addEventListener('pageshow',resume);
  addEventListener('pagehide',resume);
  document.addEventListener('visibilitychange',()=>{if(document.visibilityState==='visible')resume();});
  document.addEventListener('click',event=>{
    if(!event.isTrusted)return;
    const button=event.target?.closest?.('button');
    if(!button||button.disabled||!(button.closest('#answer-area')||['next','check-sentence'].includes(button.id)))return;
    const level=Number(document.body.dataset.chapter);
    touch(level);
  },true);
  addEventListener('quest-progress',event=>{
    if(!started)return;
    const p=event.detail,level=p?.level,goal=window.QUEST_CHAPTERS?.[level]?.goal,r=p?.rounds?.[level];
    if(!seenLevels.has(level)||!goal||r?.index!==goal||r.ids?.length!==goal||!r.ids.every(id=>r.answers?.[id]))return;
    finish(level,r.ids.every(id=>r.answers[id].correct===true));
  });
})();


