window.ticketView=async lang=>{
 const L=(a,b)=>lang==='tr'?a:b, box=document.getElementById('tk');
 const esc=s=>String(s).replace(/[&<>"]/g,c=>`&#${c.charCodeAt(0)};`);
 const token=location.hash.slice(1);
 clearInterval(window.tkTimer);document.onvisibilitychange=null;
 const head=`<h1>${L('Lisans talebi','License request')}</h1>`;
 if(!API_URL){box.innerHTML=head+`<p>${L('Talep sistemi henüz açık değil. Discord üzerinden ulaşın.','Requests are not open yet. Please contact us on Discord.')} <a href="${DISCORD_URL}">Discord</a></p>`;return}
 const api=async(path,method='GET',data)=>{const r=await fetch(API_URL+path,{method,headers:{Authorization:'Bearer '+token,'Content-Type':'application/json'},body:data&&JSON.stringify(data)});if(!r.ok)throw r.status;return r.json()};
 const fail=e=>{const p=box.querySelector('.err')||box.appendChild(Object.assign(document.createElement('p'),{className:'err note'}));p.textContent=e===429?L('Sınıra ulaşıldı. Daha sonra deneyin.','Limit reached. Try again later.'):e===404?L('Talep bulunamadı.','Request not found.'):L('İşlem yapılamadı. Tekrar deneyin.','Something went wrong. Try again.')};
 const info=`<div class="note"><p><strong>${L('Geri dönüş uzun sürebilir ve siteden her zaman key verilemeyebilir.','A reply may take a long time, and a key cannot always be issued through the website.')}</strong><br>${L('Daha kaliteli iletişim için Discord sunucumuzu öneririz.','For better communication, we recommend our Discord server.')} <a href="${DISCORD_URL}" target="_blank" rel="noopener">${L('Discord’a katıl','Join Discord')}</a></p><p><strong>${L('Talep bağlantınızı kaydedin ve kaybetmeyin.','Save your request link and do not lose it.')}</strong> ${L('Hesap sistemi olmadığı için kaybolan bağlantı geri getirilemez.','There are no accounts, so a lost link cannot be recovered.')}</p></div>`;
 const area=`<label>${L('Mesajınız','Your message')}<textarea name="message" rows="4" maxlength="2000" required></textarea></label>`;
 const send=fn=>{box.querySelector('form').onsubmit=async e=>{e.preventDefault();const b=e.target.querySelector('.btn');b.disabled=true;try{await fn(Object.fromEntries(new FormData(e.target)))}catch(x){fail(x);b.disabled=false}}};
 if(!token){
  box.innerHTML=head+info+`<form class="card"><label>${L('Cihaz kodu (uygulamada görünür)','Device code (shown in the app)')}<input name="device" maxlength="200" required></label>${area}<p class="note">${L('Cihaz kodunuz ve mesajlarınız lisans işlemi için saklanır. Şifre veya ödeme bilgisi yazmayın.','Your device code and messages are stored to handle your license. Do not enter passwords or payment details.')}</p><button class="btn">${L('Talep aç','Open request')}</button></form>`;
  send(async d=>{const r=await api('/new','POST',d);location.hash=r.token;ticketView(lang)});return;
 }
 try{
  let t=await api('/ticket');
  if(!box.isConnected)return;
  box.innerHTML=head+info+`<p>${L('Cevabı yalnızca bu sayfanın bağlantısıyla görebilirsiniz; bağlantıyı kimseyle paylaşmayın.','This page’s link is the only way to see the reply; do not share it.')}</p><p><span id="st"></span></p><button class="btn" id="copy">${L('Bağlantıyı kopyala','Copy link')}</button><div id="key"></div><div id="msgs" aria-live="polite"></div><p><small>${L('Yeni mesajlar kendiliğinden görünür.','New messages appear automatically.')}</small></p><form class="card">${area}<button class="btn">${L('Gönder','Send')}</button></form><p><button class="plain" id="del">${L('Talebi sil','Delete request')}</button></p>`;
  const $=s=>box.querySelector(s), title=document.title; let last='';
  const paint=()=>{const now=JSON.stringify(t);if(now===last)return;last=now;
   $('#st').className='badge '+(t.license||t.status!=='open'?'ok':'');
   $('#st').textContent=t.license?L('Key hazır','Key ready'):t.status==='open'?L('Cevap bekleniyor','Waiting for reply'):L('Cevaplandı','Answered');
   $('#key').innerHTML=t.license?`<div class="card"><h2>${L('Lisans anahtarınız','Your license key')}</h2><pre>${esc(t.license)}</pre></div>`:'';
   $('#msgs').innerHTML=t.messages.map(m=>`<p class="msg ${m.admin?'':'me'}"><small>${m.admin===2?'Owner':m.admin?'Admin':L('Siz','You')} · ${new Date(m.created).toLocaleString(lang)}</small>${esc(m.body)}</p>`).join('')};
  paint();
  const refresh=async()=>{if(!box.isConnected)return clearInterval(window.tkTimer);if(document.hidden&&Date.now()%4)return;
   try{const n=await api('/ticket');if(document.hidden&&n.messages.length>t.messages.length)document.title='● '+L('Yeni cevap','New reply');t=n;paint()}catch(e){if(e===404){clearInterval(window.tkTimer);fail(e)}}};
  window.tkTimer=setInterval(refresh,10000);
  document.onvisibilitychange=()=>{if(!document.hidden){document.title=title;refresh()}};
  $('#copy').onclick=e=>navigator.clipboard.writeText(location.href).then(()=>e.target.textContent=L('Kopyalandı','Copied'));
  $('#del').onclick=async e=>{const b=e.target;if(!b.dataset.sure){b.dataset.sure=1;b.textContent=L('Lisans anahtarı dahil silinecek. Onaylamak için tekrar tıklayın.','This also deletes the license key shown here. Click again to confirm.');return}clearInterval(window.tkTimer);await api('/ticket','DELETE').catch(fail);location.hash='';ticketView(lang)};
  send(async d=>{await api('/ticket','POST',d);const form=$('form');form.reset();form.querySelector('.btn').disabled=false;await refresh()});
 }catch(x){box.innerHTML=head+`<p><a href="ticket.html" target="_blank">${L('Yeni talep aç','Open a new request')}</a></p>`;fail(x)}
};
