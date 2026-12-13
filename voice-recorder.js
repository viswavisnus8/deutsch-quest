(()=>{
'use strict';
const $=id=>document.getElementById(id),dialog=$('speaking-lab');if(!dialog||!$('vocab-record'))return;
const record=$('vocab-record'),stop=$('vocab-record-stop'),audio=$('vocab-recording'),message=$('vocab-record-status');
let epoch=0,stream=null,recorder=null,timer=null,clip=null;
const supported=Boolean(navigator.mediaDevices?.getUserMedia&&window.MediaRecorder);
function say(text){message.textContent=text;}
function tracks(s){s?.getTracks().forEach(t=>t.stop());}
function revoke(){audio.pause();audio.removeAttribute('src');audio.hidden=true;if(clip){URL.revokeObjectURL(clip);clip=null;}}
function controls(){record.disabled=!supported;record.textContent='Record my voice';stop.hidden=true;}
function cancel(discard=true){epoch++;clearTimeout(timer);timer=null;const r=recorder;recorder=null;tracks(stream);stream=null;if(r&&r.state!=='inactive'){try{r.stop();}catch(_){}}controls();if(discard)revoke();else audio.pause();}
function finish(){if(!recorder){cancel(false);say('Recording cancelled. Tap Record my voice when ready.');return;}clearTimeout(timer);timer=null;stop.hidden=true;try{recorder.stop();}catch(_){cancel(false);say('Recording stopped. Please try again.');}}
async function start(){if(!supported){say('Local recording is unavailable in this browser. Listen and repeat aloud.');return;}cancel();const token=++epoch;document.dispatchEvent(new Event('quest-stop-speech'));record.disabled=true;stop.hidden=false;say('Allow microphone access to record locally. Nothing is uploaded.');
let acquired;try{acquired=await navigator.mediaDevices.getUserMedia({audio:true});}catch(error){if(token!==epoch)return;controls();say(error.name==='NotAllowedError'?'Microphone permission was not granted. Allow access in your browser or listen and repeat aloud.':error.name==='NotFoundError'?'No microphone was found. Connect one or use your phone.':'Your microphone could not start. Close other recording apps and try again.');return;}
if(token!==epoch||!dialog.open||document.hidden){tracks(acquired);return;}stream=acquired;const chunks=[];let r;try{r=new MediaRecorder(stream);}catch(_){tracks(stream);stream=null;controls();say('This browser cannot record microphone audio. Listen and repeat aloud.');return;}recorder=r;
r.ondataavailable=e=>{if(token===epoch&&e.data?.size)chunks.push(e.data);};
r.onerror=()=>{if(token!==epoch)return;cancel();say('Recording failed. Please try again.');};
r.onstop=()=>{tracks(acquired);if(token!==epoch)return;clearTimeout(timer);recorder=null;stream=null;controls();const blob=new Blob(chunks,{type:r.mimeType||chunks[0]?.type||'audio/webm'});if(!blob.size){say('No audio was captured. Please record again.');return;}clip=URL.createObjectURL(blob);audio.src=clip;audio.hidden=false;say('Recording ready. Press play, then compare it with the German example. This is self-review, not an automatic score.');};
try{r.start();say('Recording… Say “die Brille” or “Ich trage eine Brille.” Stops after 8 seconds.');timer=setTimeout(()=>{if(token===epoch)finish();},8000);}catch(_){cancel();say('Recording could not start. Please try again.');}}
record.addEventListener('click',start);stop.addEventListener('click',()=>{if(recorder)finish();else{cancel(false);say('Recording cancelled.');}});
dialog.addEventListener('close',()=>{cancel();say('');});dialog.addEventListener('cancel',()=>cancel());$('vocab-repeat').addEventListener('click',()=>{cancel();say('');});
document.addEventListener('quest-stop-recording',()=>cancel(false));document.addEventListener('quest-clear-recording',()=>{cancel();say('');});document.addEventListener('visibilitychange',()=>{if(document.hidden){cancel();say('Recording cleared when you left the page.');}});window.addEventListener('pagehide',()=>cancel());
record.disabled=!supported;if(!supported)say('Local recording is unavailable in this browser. You can still listen and repeat aloud.');
})();

