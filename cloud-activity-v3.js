(() => {
  'use strict';
  const $=id=>document.getElementById(id), avatars={star:'✦',fox:'🦊',owl:'🦉',leaf:'🌿',rocket:'🚀',compass:'🧭'};
  const dialog=$('account-dialog'),config=window.QUEST_CONFIG||{};
  let heartsReady=false,shownIdentity;
  let client,user,profile,avatar='star',revision=0,busy=false,dirty=false,blocked=false,loading=false,timer,generation=0;
  const configured=/^https:\/\/[a-z0-9-]+\.supabase\.co\/?$/i.test(config.supabaseUrl||'')&&Boolean(config.supabasePublishableKey)&&/^https?:$/.test(location.protocol);
  function status(text,error=false){$('cloud-status').textContent=text;$('cloud-status').dataset.error=String(error);}
  function message(text,error=false){$('account-message').textContent=text;$('account-message').dataset.error=String(error);}
  function normalizeUsername(value){return String(value).trim().toLowerCase().replace(/ß/g,'ss').normalize('NFKD').replace(/[\u0300-\u036f]/g,'').replace(/[ .\-]+/g,'_');}
  function usernameHint(){
    const hint=$('username-hint');if(!hint)return;
    const raw=$('username').value, name=normalizeUsername(raw);
    hint.textContent=!raw.trim()?'Use 3–20 letters, numbers or underscores. Capitals and spaces are welcome.':
      /^[a-z0-9_]{3,20}$/.test(name)?'Your player name will be: '+name:
      'Use 3–20 letters, numbers or underscores. Spaces, dots and hyphens become underscores; do not enter an email.';
    $('username').setAttribute('aria-invalid',String(Boolean(raw.trim())&&!/^[a-z0-9_]{3,20}$/.test(name)));
  }
  function outboxKey(){return 'deutsch-quest-outbox-v1:'+user.id;}
  function readOutbox(){try{return JSON.parse(localStorage.getItem(outboxKey())||'null');}catch(_){return null;}}
  function writeOutbox(){if(!user)return;try{localStorage.setItem(outboxKey(),JSON.stringify({revision,data:window.questGame.getProgress()}));}catch(_){status('Cloud retry pending · browser storage unavailable',true);}}
  function clearOutbox(){try{localStorage.removeItem(outboxKey());}catch(_){/* Saving can still work without local storage. */}}
  function setAvatar(value){avatar=avatars[value]?value:'star';for(const button of document.querySelectorAll('[data-avatar]'))button.setAttribute('aria-pressed',String(button.dataset.avatar===avatar));}
  function showIdentity(){
    const identity=(user?.id||'guest')+':'+Boolean(profile);if(identity!==shownIdentity){shownIdentity=identity;dispatchEvent(new Event('quest-identity'));}
    $('signin-view').hidden=Boolean(user);$('profile-form').hidden=!user||Boolean(profile);$('signedin-view').hidden=!profile;
    $('player-avatar').textContent=profile?avatars[profile.avatar]:'✦';$('player-name').textContent=profile?profile.username:'Player account';
    $('account-profile-name').textContent=profile?avatars[profile.avatar]+' '+profile.username:'';
  }
  function loadGame(data){loading=true;try{window.questGame.loadProgress(data);}finally{loading=false;}}
  async function row(){const {data,error}=await client.from('quest_progress').select('data,revision').eq('user_id',user.id).maybeSingle();if(error)throw error;return data;}
  async function loadLatest(discardPending=false){
    if(!user||!profile)return;
    const token=generation,record=await row();if(token!==generation)return;
    const pending=readOutbox();revision=record?.revision||0;
    if(pending&&!discardPending){
      loadGame(pending.data);
      if(pending.revision!==revision){blocked=true;$('sync-conflict').hidden=false;status('Cloud save conflict · choose which journey to load',true);dialog.showModal();return;}
      dirty=true;status('Resuming unsynced local progress');await flush();return;
    }
    if(record)loadGame(record.data);
    else {loading=true;window.questGame.startGuest();loading=false;}
    if(discardPending)clearOutbox();blocked=false;dirty=false;$('sync-conflict').hidden=true;
    heartsReady=true;dispatchEvent(new Event('quest-hearts-ready'));
    status(record?'Cloud progress restored':'Account ready · cloud save will follow your next move');
  }
  async function flush(){
    if(!client||!user||!profile||busy||blocked||!dirty)return;
    busy=true;const token=generation;
    try{
      while(dirty&&token===generation&&!blocked){
        dirty=false;const data=window.questGame.getProgress();writeOutbox();status('Saving your journey…');
        const {data:result,error}=await client.rpc('save_quest_progress',{p_progress:data,p_expected_revision:revision});
        if(token!==generation)return;
        if(error){
          dirty=true;
          if(String(error.message||'').includes('PROGRESS_CONFLICT')){blocked=true;$('sync-conflict').hidden=false;status('A newer cloud save is available',true);dialog.showModal();}
          else if(String(error.message||'').includes('HEARTS_EMPTY')){blocked=true;window.questHearts?.startPractice();window.questHearts?.refresh();status('Hearts empty · practice available. Reload to restore saved adventure.',true);}
          else status('Saved on this device · cloud retry pending',true);
          return;
        }
        revision=result.revision;heartsReady=true;window.questHearts?.apply(result.hearts);dispatchEvent(new Event('quest-hearts-ready'));
        dispatchEvent(new Event('quest-cloud-saved'));
        if(dirty)writeOutbox();else clearOutbox();
        status(dirty?'Saving your latest move…':'Journey saved to your account');
      }
    }catch(_){if(token===generation){dirty=true;writeOutbox();status('Saved on this device · cloud retry pending',true);}}
    finally{busy=false;if(token===generation&&dirty&&!blocked&&navigator.onLine)status('Local progress retained · retry cloud save when connection returns',true);}
  }
  addEventListener('quest-progress',()=>{if(loading||!user||!profile)return;dirty=true;writeOutbox();if(!blocked)status('Saving your latest move…');clearTimeout(timer);timer=setTimeout(flush,450);});
  addEventListener('online',()=>{if(dirty)flush();});
  $('open-account').addEventListener('click',()=>{message('');showIdentity();dialog.showModal();});
  $('close-account').addEventListener('click',()=>dialog.close());
  for(const button of document.querySelectorAll('[data-avatar]'))button.addEventListener('click',()=>setAvatar(button.dataset.avatar));
  $('username').addEventListener('input',usernameHint);
  $('google-signin').addEventListener('click',async()=>{
    if(!client)return;$('google-signin').disabled=true;message('Opening Google sign-in…');
    try{const {error}=await client.auth.signInWithOAuth({provider:'google',options:{redirectTo:location.origin+location.pathname,scopes:'openid email profile'}});if(error)throw error;}
    catch(_){message('Google sign-in could not start. Please try again.',true);$('google-signin').disabled=false;}
  });
  $('profile-form').addEventListener('submit',async event=>{
    event.preventDefault();if(!user||!client)return;
    const username=normalizeUsername($('username').value);
    if(!/^[a-z0-9_]{3,20}$/.test(username)){usernameHint();message('Choose a player name with 3–20 letters, numbers or underscores. For example: Irfan Asif → irfan_asif.',true);$('username').focus();return;}
    $('username').value=username;usernameHint();
    const firstProfile=!profile;$('save-profile').disabled=true;message('Saving your player…');
    try{
      const {data,error}=await client.from('quest_profiles').upsert({user_id:user.id,username,avatar},{onConflict:'user_id'}).select('username,avatar').single();
      if(error){if(error.code==='23505')throw new Error('USERNAME_TAKEN');throw error;}
      profile=data;showIdentity();message('Your player is ready.');
      if(firstProfile){
        if(!$('import-guest').checked){loading=true;window.questGame.startGuest();loading=false;}
        dirty=true;await flush();
      }
    }catch(error){message(error.message==='USERNAME_TAKEN'?'That username is already taken. Try another.':'Could not save your player. Please try again.',true);}
    finally{$('save-profile').disabled=false;}
  });
  $('edit-profile').addEventListener('click',()=>{$('username').value=profile.username;usernameHint();setAvatar(profile.avatar);$('profile-form').hidden=false;$('signedin-view').hidden=true;document.querySelector('.import-choice').hidden=true;});
  $('signout').addEventListener('click',async()=>{
    if(dirty||busy){message('Your latest move is not confirmed in the cloud yet. Let it finish saving before signing out.',true);flush();return;}
    const {error}=await client.auth.signOut();if(error)message('Sign-out did not finish. Please try again.',true);
  });
  $('load-cloud').addEventListener('click',async()=>{try{await loadLatest(true);message('Latest cloud progress loaded.');}catch(_){message('Could not load the cloud save. Your local round is retained.',true);}});
  async function sessionChanged(session){
    const nextUser=session?.user;
    if(nextUser?.id===user?.id)return;
    heartsReady=false;generation++;clearTimeout(timer);dirty=false;blocked=false;profile=null;user=nextUser||null;revision=0;$('sync-conflict').hidden=true;
    if(!user){heartsReady=true;showIdentity();loading=true;window.questGame.startGuest();loading=false;status('Signed out · playing on this device');return;}
    const token=generation;status('Restoring your player…');
    try{
      const {data,error}=await client.from('quest_profiles').select('username,avatar').eq('user_id',user.id).maybeSingle();if(error)throw error;if(token!==generation)return;
      profile=data;showIdentity();
      if(!profile){$('import-guest').checked=true;$('username').value='';usernameHint();setAvatar('star');document.querySelector('.import-choice').hidden=false;status('Choose your player name to start cloud saving');if(!dialog.open)dialog.showModal();}
      else await loadLatest();
    }catch(_){if(token===generation){status('Cloud connection needs attention · local progress is safe',true);message('Could not restore your account. Check your connection and reload.',true);showIdentity();}}
  }
  let activityReady=false;
  window.questActivityCloud={state:()=>({ready:activityReady,userId:user?.id||null}),record:(events,expectedUser)=>{
    if(!activityReady||!client||!user||user.id!==expectedUser)return Promise.resolve({error:{message:'IDENTITY_CHANGED'}});
    return client.rpc('record_quest_activity_v3',{p_events:events});
  }};
  async function init(){
    showIdentity();
    if(!configured){activityReady=true;dispatchEvent(new Event('quest-activity-ready'));status('Saved on this device · cloud setup pending');return;}
    try{
      const {createClient}=await import('https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.117.3/+esm');
      client=createClient(config.supabaseUrl,config.supabasePublishableKey,{auth:{flowType:'pkce',detectSessionInUrl:true,persistSession:true,autoRefreshToken:true}});
      $('google-signin').disabled=false;$('cloud-setup-note').textContent='Sign in, choose a username and resume your journey on any device.';status('Playing locally · sign in to save across devices');
      client.auth.onAuthStateChange((_event,session)=>{setTimeout(()=>sessionChanged(session),0);});
      const {data,error}=await client.auth.getSession();if(error)throw error;if(data.session)await sessionChanged(data.session);else {heartsReady=true;dispatchEvent(new Event('quest-hearts-ready'));}
    }catch(_){$('google-signin').disabled=true;status('Cloud sign-in unavailable · local play still works',true);$('cloud-setup-note').textContent='Cloud sign-in could not load. Please check the connection and try again.';}
    finally{activityReady=true;dispatchEvent(new Event('quest-identity'));}
  }
  window.questRewardsCloud={state:()=>({signedIn:Boolean(user&&profile),ready:heartsReady}),rpc:(name,args)=>{if(!user||!profile||!['quest_rewards','set_quest_leaderboard','quest_hearts','quest_answer'].includes(name))return Promise.resolve({error:{message:'SIGN_IN_REQUIRED'}});return client.rpc(name,args);}};
  init();
})();
