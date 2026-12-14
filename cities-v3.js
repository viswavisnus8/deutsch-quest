(()=>{
  const chapters=window.QUEST_CHAPTERS,cities=window.QUEST_CITIES;
  document.querySelector('.world-caption').insertAdjacentHTML('beforebegin',window.QUEST_CITY_ART);
  const route=document.querySelector('.chapter-route'),wrap=document.createElement('label');wrap.className='journey-picker';wrap.textContent='Your journey ';
  const journey=document.createElement('select');journey.id='journey-select';journey.setAttribute('aria-label','Choose your unlocked lesson');
  for(const [label,levels]of [['First adventures',[1,2,3,4]],...Object.values(cities).map(c=>[c.name,[...c.levels,c.final]])]){const group=document.createElement('optgroup');group.label=label;for(const level of levels){const option=document.createElement('option');option.value=String(level);option.textContent=level+' · '+chapters[level].title;group.append(option);}journey.append(group);}wrap.append(journey);route.append(wrap);
  const mapButton=document.createElement('button');mapButton.type='button';mapButton.className='quiet berlin-map-button';mapButton.hidden=true;document.querySelector('.world-top').append(mapButton);
  const footerMap=document.createElement('button');footerMap.type='button';footerMap.className='quiet';footerMap.textContent='City maps';document.querySelector('footer').insertBefore(footerMap,document.getElementById('restart'));
  const dialog=document.createElement('dialog');dialog.id='berlin-map-dialog';dialog.innerHTML='<span class="eyebrow">YOUR GERMAN / YOUR CITIES</span><h2 id="city-map-heading"></h2><label class="city-map-picker">Explore <select aria-label="Choose a city map"><option value="berlin">Berlin</option><option value="frankfurt">Frankfurt</option><option value="munich">Munich</option><option value="hamburg">Hamburg</option><option value="everyday">Everyday German</option></select></label><div class="berlin-map-art"></div><p id="berlin-map-status"></p><ul class="berlin-map-legend"></ul><p class="dialog-note">Illustrated learning map — positions are schematic.</p><button type="button" class="primary">Back to my lesson →</button>';document.body.append(dialog);
  dialog.querySelector('button').onclick=()=>dialog.close();
  let progress=null,viewCity='berlin',lastLevel=0;
  const activeCity=()=>Object.entries(cities).find(([k,c])=>c.levels.includes(progress?.level)||c.final===progress?.level)?.[0]||'berlin';
  function renderDialog(){if(!progress)return;const city=cities[viewCity],complete=progress.best[city.final]===chapters[city.final].goal,lit=city.levels.filter(l=>progress.best[l]===chapters[l].goal).length;
    dialog.querySelector('#city-map-heading').textContent=city.name+' comes to life.';dialog.querySelector('select').value=viewCity;
    const source=document.getElementById(city.scene);
    let art=source.outerHTML.replace(/ hidden(?:="")?/g,'').replace(/id="([^"]+)"/g,'id="$1-expanded"').replace(/url\(#([^)]+)\)/g,'url(#$1-expanded)').replace(/aria-labelledby="[^"]+"/,'aria-label="'+city.name+' landmark map"').replace('id="'+city.scene+'-expanded"','id="city-map-expanded"');
    dialog.querySelector('.berlin-map-art').innerHTML=art;
    dialog.querySelector('#berlin-map-status').textContent=complete?city.name+' complete! All five stops are lit. '+city.next:lit+' of 5 stops unlocked. Complete each lesson with 15/15.'+(progress.best[city.levels[0]-1]!==15?' Finish Level '+(city.levels[0]-1)+' to begin '+city.name+'.':'');
    dialog.querySelector('.berlin-map-legend').innerHTML=city.levels.map(l=>'<li>'+(progress.best[l]===15?'✓ ':'○ ')+chapters[l].title+'</li>').join('');
  }
  function paint(next,n){progress=next;if(progress.level!==lastLevel){viewCity=activeCity();lastLevel=progress.level;}
    for(const option of journey.options){const level=Number(option.value);option.disabled=level>1&&progress.best[level-1]!==chapters[level-1].goal;}journey.value=String(progress.level);
    for(const [key,city]of Object.entries(cities)){const scene=document.getElementById(city.scene);const sites=key==='berlin'?[...scene.querySelectorAll('[data-berlin-site]')]:[...scene.querySelectorAll('[data-city-level]')];let count=0;
      sites.forEach((el,i)=>{const level=key==='berlin'?5+Number(el.dataset.berlinSite):Number(el.dataset.cityLevel),done=progress.best[level]===15;count+=done?1:0;el.classList.toggle('is-lit',done);el.classList.toggle('is-current',level===progress.level&&!done);});
      const full=progress.best[city.final]===15;scene.querySelector('#'+city.prefix+'-city-sparks').style.opacity=full?'1':'0';scene.querySelector('#'+city.prefix+'-lit-route').style.strokeDasharray=(count*20)+' 100';
      if(progress.level>=5&&activeCity()===key)document.getElementById('world-status').textContent=full?city.name+' complete':count+'/5 landmarks unlocked · '+n+'/15 this lesson';
    }
    mapButton.hidden=progress.level<5;mapButton.textContent='View '+cities[activeCity()].name+' map ↗';renderDialog();
  }
  function open(){viewCity=activeCity();renderDialog();if(!dialog.open)dialog.showModal();}
  mapButton.onclick=footerMap.onclick=open;dialog.querySelector('select').onchange=event=>{viewCity=event.target.value;renderDialog();};
  window.questCities={render:paint,celebrate:open};
})();

