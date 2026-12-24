// Orgpedia's header: the notice; the language list; the facts card's toggle; analytics when their ids are set (one file for every page)
(()=>{const CF_TOKEN='1d82a08b444d4e0d9a538a2c22ed6d2d',CLARITY_ID='zwhmv2051j',DOC_JS=''; // empty: off. DOC_JS, once it is live: https://mahsearch.orgpedia.in/js/doc.js
// visits are counted on the live pages only, and not for a reader whose browser asks not to be tracked (Global Privacy Control)
const count=location.hostname.endsWith('.orgpedia.in')&&!navigator.globalPrivacyControl;
const b=document.body,o=document.getElementById('o');
if(o){const n=document.createElement('span');n.className='n notranslate';n.translate=false;
n.innerHTML='<i>मूळ दस्तऐवज नाही</i><a href="https://www.orgpedia.in/">Orgpedia</a>';o.appendChild(n);
// the title, cut in the bar, whole in the facts card
const h=o.querySelector('h1'),dl=document.querySelector('#f dl');h.title=h.textContent;
if(dl){const a=document.createElement('dt'),d=document.createElement('dd');a.textContent='विषय';d.textContent=h.textContent;dl.prepend(a,d)}}
// the page in Hindi or English by Google Translate, only when asked: by ?lang=en or hi in the address, or in the list, which
// puts it in the address. The links to other GRs carry it on; a page opened without it is in Marathi, with nothing loaded from
// Google and no bar of its on top. Google's own cookie (googtrans) is only how its script is told, so it is set again on each page
if(o){const cookie=(v,x)=>{const h=location.hostname.split('.');for(const dm of['',...h.map((_,i)=>';domain='+h.slice(i).join('.'))])
if(!v||!dm)document.cookie='googtrans='+v+';path=/'+dm+x};
const ask=(u,v)=>{const x=new URL(u);if(v==='mr')x.searchParams.delete('lang');else x.searchParams.set('lang',v);return x.href};
const keep=v=>{cookie('',';max-age=0');if(v!=='mr')cookie('/mr/'+v,'')};
const pick=v=>{history.replaceState(null,'',ask(location.href,v));keep(v)};
const was=(/^(?:hi|en)$/.exec((new URLSearchParams(location.search).get('lang')||'').toLowerCase())||['mr'])[0];keep(was);
const links=v=>{for(const a of document.querySelectorAll('main a[href]'))
if((a.hostname===location.hostname||a.hostname.endsWith('.orgpedia.in'))&&/^\/[^/]+\.html$/.test(a.pathname))a.href=ask(a.href,v);
// the search site has an English side of its own
for(const a of document.querySelectorAll('a[href^="https://mahsearch.orgpedia.in/"]'))a.href=a.href.replace(/\/(?:mr|en)\//,v==='en'?'/en/':'/mr/');
const home=document.querySelector('#bc a');if(home)home.textContent=v==='en'?'mahsearch':'महाशोध'};
const sel=document.createElement('select');sel.id='tr';sel.className='notranslate';sel.translate=false;
sel.title='Google Translate';sel.setAttribute('aria-label','भाषा · Language (Google Translate)');
for(const[v,t]of[['mr','मराठी'],['hi','हिंदी'],['en','English']])sel.add(new Option(t,v,v==='mr',v===was));
const own={mr:'मूळ दस्तऐवज नाही',hi:'मूल दस्तावेज़ नहीं',en:'Not the original document'};
const note=()=>{links(sel.value);o.querySelector('.n i').textContent=own[sel.value];let n=document.getElementById('tn');if(sel.value==='mr'){n?.remove();return}if(n)return;n=document.createElement('p');n.id='tn';n.className='notranslate';n.translate=false;
n.textContent='Google Translate: machine translation, may be wrong · मशीनी अनुवाद, गलत हो सकता है';o.after(n)};
const load=()=>{note();if(window.grT)return;window.grT=()=>new google.translate.TranslateElement({pageLanguage:'mr',includedLanguages:'hi,en',autoDisplay:false},'gt');
const d=document.createElement('div');d.id='gt';d.hidden=true;b.appendChild(d);
const s=document.createElement('script');s.src='https://translate.google.com/translate_a/element.js?cb=grT';
s.onerror=()=>{const n=document.getElementById('tn');n.textContent='Google Translate could not be loaded'};document.head.appendChild(s)};
sel.onchange=()=>{const v=sel.value;pick(v);
const c=document.querySelector('.goog-te-combo');if(v==='mr'||window.grT&&!c)location.reload();else if(c){note();c.value=v;c.dispatchEvent(new Event('change'))}else load()};
o.insertBefore(sel,document.getElementById('fb'));
if(was!=='mr')load();
// Google's own bar can put the page back in Marathi: the list follows it
let on=false,t;new MutationObserver(()=>{clearTimeout(t);t=setTimeout(()=>{const now=/translated-/.test(document.documentElement.className);
if(on&&!now){sel.value='mr';pick('mr');note()}on=now},1500)}).observe(document.documentElement,{attributeFilter:['class']});}
// the facts card: hidden until the माहिती button; Escape, a click outside or a link inside closes it
const fb=document.getElementById('fb'),f=document.getElementById('f');
if(fb&&f){const set=v=>{if(v)f.style.top=o.getBoundingClientRect().bottom+'px';f.hidden=!v;fb.setAttribute('aria-expanded',v)};
fb.onclick=e=>{e.stopPropagation();set(f.hidden)};
document.addEventListener('click',e=>{if(!f.hidden&&(!f.contains(e.target)||e.target.closest('a')))set(false)});
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&!f.hidden){set(false);fb.focus()}});}
if(CF_TOKEN&&count){const s=document.createElement('script');s.defer=1;s.src='https://static.cloudflareinsights.com/beacon.min.js';s.dataset.cfBeacon=JSON.stringify({token:CF_TOKEN});document.head.appendChild(s)}
if(CLARITY_ID&&count){(function(c,l,a,r,i,t,y){c[a]=c[a]||function(){(c[a].q=c[a].q||[]).push(arguments)};t=l.createElement(r);t.async=1;t.src="https://www.clarity.ms/tag/"+i;y=l.getElementsByTagName(r)[0];y.parentNode.insertBefore(t,y)})(window,document,"clarity","script",CLARITY_ID)}
// the search site's script: Save, and its own count of visits (it looks at Global Privacy Control itself)
if(DOC_JS&&location.hostname.endsWith('.orgpedia.in')){const s=document.createElement('script');s.defer=1;s.src=DOC_JS;document.head.appendChild(s)}
})();
