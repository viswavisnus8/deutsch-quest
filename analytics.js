/* Same public Cloudflare site token as viswavisnus.com. No secret keys. */
(()=>{
  'use strict';
  if(!['viswavisnus.com','www.viswavisnus.com'].includes(location.hostname))return;
  if(navigator.globalPrivacyControl===true||navigator.doNotTrack==='1'||window.doNotTrack==='1')return;
  if(document.querySelector('script[src*="static.cloudflareinsights.com/beacon.min.js"]'))return;
  const beacon=document.createElement('script');beacon.type='module';beacon.defer=true;
  beacon.src='https://static.cloudflareinsights.com/beacon.min.js';
  // Answering questions must not be counted as extra page visits.
  beacon.setAttribute('data-cf-beacon',JSON.stringify({token:'b2ba59df8b8d4a6cbede6706ae565ad1',spa:false}));
  document.head.append(beacon);
})();
