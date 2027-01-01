(()=>{
const {page,base}=document.body.dataset;
const store={get(){try{return localStorage.getItem('lang')}catch{return null}},set(v){try{localStorage.setItem('lang',v)}catch{}}};
let l=store.get()||((navigator.language||'').startsWith('tr')?'tr':'en');
if(l!=='en')l='tr';
const t=v=>Array.isArray(v)?v[l==='tr'?0:1]:v;
const home=base+'index.html';
const ids=['home','features','screenshots','license','faq','support'];
const live=/^https:\/\//.test(DISCORD_URL);
const discord=(label,cls='btn')=>live?`<a class="${cls}" href="${DISCORD_URL}" target="_blank" rel="noopener">${t(label)}</a>`:`<button class="${cls}" data-nolink>${t(label)}</button>`;
const download=()=>DOWNLOAD_URL?`<a class="btn" href="${/^https:/.test(DOWNLOAD_URL)?'':base}${DOWNLOAD_URL}" download>${t(T.download)}</a>`:`<button class="btn" data-soon>${t(T.download)}</button>`;
const list=a=>`<ul>${a.map(x=>`<li>${t(x)}</li>`).join('')}</ul>`;
const shot=(k,name)=>`<button class="shot" data-full="${base}assets/images/${IMG[k]}.webp"><img src="${base}assets/images/${IMG[k]}.webp" width="1106" height="718" loading="lazy" alt="Aim Plus ${name}"></button>`;
const sec=(id,h,body,cls='')=>`<section id="${id}" class="${cls}"><div class="wrap"><h2>${t(h)}</h2>${body}</div></section>`;
function main(){
 if(page==='ticket')return '<div class="wrap doc" id="tk"></div>';
 if(page!=='home')return `<div class="wrap doc"><h1>${t(page==='privacy'?T.privacyH:T[page])}</h1>${T[page+'Doc'].map(([h,p])=>`<h2>${t(h)}</h2><p>${t(p)}</p>`).join('')}</div>`;
 const F=T.features;
 return `<div id="home" class="hero"><div class="wrap"><div><h1>${t(T.hero)}</h1><p>${t(T.lead)}</p><a class="btn" href="${base}pages/ticket.html">${t(T.open)}</a> ${download()} <a class="btn alt" href="#about">${t(T.discover)}</a> <a class="btn alt" href="#features">${t(T.see)}</a></div></div></div>
 <div id="about" class="wrap intro"><p>${t(T.about)}</p></div>
 ${sec('features',T.nav[1],F.map(([k,n,d,items,note])=>`<article class="${k?'two':''}"><div><h3>${t(n)}</h3><p>${t(d)}</p>${list(items)}${note?`<p class="note">${t(note)}</p>`:''}</div>${k?shot(k,t(n)):''}</article>`).join(''))}
 ${sec('updates',T.updates,`<div id="upd"><p>${t(T.noUpdates)}</p></div>`)}
 ${sec('screenshots',T.gallery,`<p>${t(T.zoom)}</p><div class="grid">${F.filter(f=>f[0]).map(f=>`<figure>${shot(f[0],t(f[1]))}<figcaption>${t(f[1])}</figcaption></figure>`).join('')}</div>`,'gray')}
 ${sec('themes',T.custom,`<p>${t(T.customText)}</p>`)}
 ${sec('privacy',T.privTitle,`<p>${t(T.priv)}</p>${list(T.privList)}<p><a href="${base}pages/privacy.html">${t(T.privacy)}</a></p>`,'dark')}
 ${sec('license',T.licTitle,`<p>${t(T.lic)}</p>${list(T.licList)}${download()} ${discord(T.getLic)} <a class="btn" href="${base}pages/ticket.html">${t(T.request)}</a>`,'gray')}
 ${sec('legal',T.legalTitle,list(T.legal))}
 ${sec('faq',T.faqTitle,T.faq.map(([q,a])=>`<details><summary>${t(q)}</summary><p>${t(a)}</p></details>`).join(''),'gray')}
 ${sec('support',T.support,`<p>${t(T.supportText)}</p>${discord(T.join)}`)}`;
}
let news;
async function showUpdates(){
 if(!API_URL)return;
 try{news??=await(await fetch(API_URL+'/updates')).json()}catch{return}
 const box=document.getElementById('upd');if(!box||!Array.isArray(news)||!news.length)return;
 const esc=s=>String(s).replace(/[&<>"]/g,c=>`&#${c.charCodeAt(0)};`);
 box.innerHTML=news.map(u=>`<div class="card"><h3>${esc(l==='en'&&u.title_en||u.title)}</h3><small>${new Date(u.created).toLocaleDateString(l)}</small><p class="pre">${esc(l==='en'&&u.body_en||u.body)}</p></div>`).join('');
}
function render(){
 document.documentElement.lang=l;
 document.title=page==='home'?t(T.titles.home):t(page==='ticket'?T.request:T[page])+' | Aim Plus';
 const brand=`<a class="brand" href="${home}"><img src="${base}assets/icons/logo.png" width="36" height="36" alt="">Aim Plus</a>`;
 const link=i=>`<a href="${home}#${ids[i]}">${t(T.nav[i])}</a>`;
 document.querySelectorAll('.app').forEach(e=>e.remove());
 document.body.insertAdjacentHTML('afterbegin',`<div class="app">
 <header><div class="wrap bar">${brand}<nav id="nav">${ids.map((_,i)=>link(i)).join('')}<a href="${home}#updates">${t(T.updates)}</a><a class="cta" href="${base}pages/ticket.html">${t(T.open)}</a></nav>
 <div class="lang">${['tr','en'].map(x=>`<button data-lang="${x}" aria-pressed="${x===l}">${x.toUpperCase()}</button>`).join('|')}</div>
 <button class="burger" aria-controls="nav" aria-expanded="false" aria-label="${t(T.menu)}">☰</button></div></header>
 <main>${main()}</main>
 <footer><div class="wrap cols"><div>${brand}<p>${t(T.footer)}</p></div><div class="links">${link(0)}${link(1)}${link(3)}<a href="${base}pages/privacy.html">${t(T.privacy)}</a><a href="${base}pages/terms.html">${t(T.terms)}</a><a href="${base}pages/ticket.html">${t(T.request)}</a>${discord(T.join,'plain')}</div><div><strong>${t(T.founder)}</strong><p>${FOUNDER}</p></div></div><p class="wrap">Copyright © 2027 Aim Plus. ${t(T.rights)}</p></footer>
 <p class="toast" role="status"></p><dialog><button data-close>${t(T.close)}</button><img alt="Aim Plus"></dialog></div>`);
 if(page==='ticket')ticketView(l);
 if(page==='home')showUpdates();
}
document.addEventListener('click',e=>{
 const q=s=>e.target.closest(s), $=s=>document.querySelector(s);
 let b;
 if(b=q('[data-lang]')){l=b.dataset.lang;store.set(l);const y=scrollY;render();scrollTo({top:y,behavior:'instant'})}
 else if(b=q('.burger'))b.setAttribute('aria-expanded',$('#nav').classList.toggle('open'));
 else if(b=q('.shot')){$('dialog img').src=b.dataset.full;$('dialog').showModal()}
 else if(q('[data-close]')||e.target.tagName==='DIALOG')$('dialog').close();
 else if(b=q('[data-nolink],[data-soon]')){const m=$('.toast');m.textContent=t('soon' in b.dataset?T.soon:T.noLink);m.classList.add('show');setTimeout(()=>m.classList.remove('show'),3000)}
 else if(q('#nav a')){$('#nav').classList.remove('open');$('.burger').setAttribute('aria-expanded',false)}
});
render();
if(location.hash)document.getElementById(location.hash.slice(1))?.scrollIntoView();
})();
