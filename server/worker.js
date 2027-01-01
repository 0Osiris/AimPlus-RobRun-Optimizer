const DAY=864e5;
const hex=b=>[...new Uint8Array(b)].map(x=>x.toString(16).padStart(2,'0')).join('');
const sha=async s=>hex(await crypto.subtle.digest('SHA-256',new TextEncoder().encode(s)));
const clean=(v,n)=>String(v||'').trim().slice(0,n);
export default{async fetch(req,env){
 const head={'Access-Control-Allow-Origin':env.ALLOWED_ORIGIN,'Access-Control-Allow-Headers':'Authorization,Content-Type','Access-Control-Allow-Methods':'GET,POST,DELETE','Cache-Control':'no-store'};
 const out=(d,s=200)=>Response.json(d,{status:s,headers:head});
 if(req.method==='OPTIONS')return new Response(null,{headers:head});
 const db=env.DB,path=new URL(req.url).pathname,m=req.method,now=Date.now();
 const q=(s,...a)=>db.prepare(s).bind(...a);
 const key=(req.headers.get('Authorization')||'').replace('Bearer ','');
 const body=m==='POST'?await req.json().catch(()=>({})):{};
 const add=(id,admin,text)=>q('INSERT INTO messages(ticket,admin,body,created) VALUES(?,?,?,?)',id,admin,text,now).run();
 const full=async t=>out({id:t.id,device:t.device,status:t.status,license:t.license,messages:(await q('SELECT admin,body,created FROM messages WHERE ticket=? ORDER BY id',t.id).all()).results});
 const remove=async id=>{await q('DELETE FROM messages WHERE ticket=?',id).run();await q('DELETE FROM tickets WHERE id=?',id).run();return out({ok:1})};

 if(path==='/updates'&&m==='GET')return out((await q('SELECT * FROM updates ORDER BY id DESC LIMIT 10').all()).results);
 if(path==='/new'&&m==='POST'){
  const device=clean(body.device,200),message=clean(body.message,2000);
  if(!device||!message)return out({error:'empty'},400);
  await q('DELETE FROM messages WHERE ticket IN (SELECT id FROM tickets WHERE updated<?)',now-180*DAY).run();
  await q('DELETE FROM tickets WHERE updated<?',now-180*DAY).run();
  await q('UPDATE tickets SET ip=NULL WHERE created<?',now-DAY).run();
  const ip=await sha(env.ADMIN_PASSWORD+req.headers.get('CF-Connecting-IP'));
  const c=await q('SELECT COUNT(*) AS allc, SUM(ip=?) AS mine FROM tickets WHERE created>?',ip,now-DAY).first();
  if(c.mine>=3||c.allc>=200)return out({error:'limit'},429);
  const token=hex(crypto.getRandomValues(new Uint8Array(32)));
  const r=await q('INSERT INTO tickets(token,device,ip,created,updated) VALUES(?,?,?,?,?)',await sha(token),device,ip,now,now).run();
  await add(r.meta.last_row_id,0,message);
  return out({token});
 }
 if(path==='/ticket'){
  const t=await q('SELECT * FROM tickets WHERE token=?',await sha(key)).first();
  if(!t)return out({error:'notfound'},404);
  if(m==='DELETE')return remove(t.id);
  if(m==='POST'){
   const message=clean(body.message,2000);
   const c=await q('SELECT COUNT(*) AS n FROM messages WHERE ticket=?',t.id).first();
   if(!message||c.n>=50)return out({error:'limit'},429);
   await add(t.id,0,message);await q("UPDATE tickets SET status='open',updated=? WHERE id=?",now,t.id).run();
   return out({ok:1});
  }
  return full(t);
 }
 if(path.startsWith('/admin')){
  const is=async p=>!!p&&await sha(key)===await sha(p);
  const role=await is(env.OWNER_PASSWORD)?'owner':await is(env.ADMIN_PASSWORD)?'admin':null;
  if(!role)return out({error:'auth'},401);
  if(path==='/admin/me')return out({role});
  if(path.startsWith('/admin/updates')){
   if(role!=='owner')return out({error:'forbidden'},403);
   const uid=Number(path.split('/')[3]);
   if(m==='DELETE'&&uid){await q('DELETE FROM updates WHERE id=?',uid).run();return out({ok:1})}
   const title=clean(body.title,120),text=clean(body.body,2000);
   if(m!=='POST'||!title||!text)return out({error:'empty'},400);
   await q('INSERT INTO updates(title,body,title_en,body_en,created) VALUES(?,?,?,?,?)',title,text,clean(body.title_en,120),clean(body.body_en,2000),now).run();
   return out({ok:1});
  }
  const id=Number(path.split('/')[2]);
  if(!id)return out((await q('SELECT id,device,status,updated FROM tickets ORDER BY status DESC,updated DESC LIMIT 100').all()).results);
  if(m==='DELETE')return remove(id);
  if(m==='POST'){
   const message=clean(body.message,2000),license=clean(body.license,500);
   if(message)await add(id,role==='owner'?2:1,message);
   await q("UPDATE tickets SET status='answered',license=COALESCE(NULLIF(?,''),license),updated=? WHERE id=?",license,now,id).run();
   return out({ok:1});
  }
  const t=await q('SELECT * FROM tickets WHERE id=?',id).first();
  return t?full(t):out({error:'notfound'},404);
 }
 return out({error:'notfound'},404);
}};
