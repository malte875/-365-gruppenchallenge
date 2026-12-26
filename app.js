(()=>{
const $=id=>document.getElementById(id), tierNames=['Easy','Mittel','Hart','Extrem'], tierColors=['#42d6ad','#f4ce63','#f59b65','#f07892'];
const config=window.CHALLENGE_CONFIG||{}, TASKS=window.CHALLENGE_TASKS||[];
let sb=null,session=null,profile=null,profiles=[],entries=[],tickets=[],tasks=[],settings={start_date:'2027-01-01'},mode='demo',demo={},activeTicket=null,spinBusy=false,calendarMonth=0;
const KEY='challenge365-demo-v2';
const todayISO=()=>{const d=new Date();return `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')}`};
const escapeHTML=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const startDate=()=>new Date((settings.start_date||'2027-01-01')+'T00:00:00');
const currentDay=()=>Math.floor((new Date(new Date().toDateString())-startDate())/86400000)+1;
const activeDay=()=>Math.max(1,Math.min(365,currentDay())
const tierName=t=>tierNames[Math.max(0,Math.min(3,Number(t)||0))];
const entryFor=(uid,day)=>entries.find(e=>e.user_id===uid&&Number(e.day_num)===Number(day));
const tasksById=id=>tasks.find(t=>Number(t.id)===Number(id));
const myTickets=()=>tickets.filter(t=>t.user_id===profile?.id).sort((a,b)=>a.day_num-b.day_num);
const openTickets=()=>myTickets().filter(t=>t.status==='open');
const modeLabel=()=>mode==='online'?'ONLINE · SYNCHRONISIERT':'LOKALER DEMO-MODUS';
function setMessage(el,msg,isError=false){el.textContent=msg||'';el.classList.toggle('error',!!isError)}
function saveDemo(){localStorage.setItem(KEY,JSON.stringify(demo))}
function demoLoad(){try{demo=JSON.parse(localStorage.getItem(KEY)||'{}')}catch{demo={}}; if(!demo.users){demo={start_date:'2027-01-01',users:[{id:'demo-admin',nickname:'Admin (Demo)',role:'admin',difficulty:0}],entries:[],tickets:[],tasks:TASKS.map(x=>({...x,claimed_by_ticket:null,claimed_at:null}))};saveDemo()} settings={start_date:demo.start_date||'2027-01-01'};profiles=demo.users;entries=demo.entries;tickets=demo.tickets;tasks=demo.tasks;profile=profiles[0];mode='demo'}
function useDemo(){demoLoad();profile=profiles[0];finalizeDemo();showApp()}

function startLocal(){
 const name=$('authName').value.trim();
 if(!name){setMessage($('authMessage'),'Bitte gib einen Anzeigenamen ein.',true);return}
 demoLoad();
 profile=profiles[0];
 profile.nickname=name;
 profile.role='participant';
 demo.users=profiles; saveDemo();
 mode='demo'; finalizeDemo(); showApp();
}

function showAuth(msg=''){ $('authScreen').hidden=false;$('app').hidden=true;if(msg)setMessage($('authMessage'),msg,true)}
function showApp(){ $('authScreen').hidden=true;$('app').hidden=false;$('connectionBadge').textContent=modeLabel();$('connectionBadge').classList.toggle('online',mode==='online');$('userLabel').textContent=profile?.nickname||'';$('demoNotice').hidden=mode==='online';document.querySelectorAll('.admin-only').forEach(x=>x.hidden=profile?.role!=='admin');document.querySelectorAll('[data-tab="admin"]').forEach(x=>x.hidden=profile?.role!=='admin');renderAll();}
async function connect(){
  if(!config.SUPABASE_URL||!config.SUPABASE_ANON_KEY||!window.supabase)return;
  sb=window.supabase.createClient(config.SUPABASE_URL,config.SUPABASE_ANON_KEY);
  // Gespeicherte Session prüfen
  try{
    const saved=JSON.parse(localStorage.getItem('challenge365-session')||'null');
    if(saved?.id){
      session={user:{id:saved.id}};
      profile={id:saved.id,nickname:saved.nickname,role:'member',difficulty:0};
      await loadOnline();
    }
  }catch(e){}
}
async function loadOnline(){
  const [p,e,t,k,s]=await Promise.all([
    sb.from('profiles').select('*').order('created_at'),
    sb.from('daily_entries').select('*'),
    sb.from('penalty_tickets').select('*'),
    sb.from('penalty_tasks').select('*'),
    sb.from('app_settings').select('*').eq('id',1).single()
  ]);
  for(const x of [p,e,t,k,s]) if(x.error) throw x.error;
  profiles=p.data||[];
  entries=e.data||[];
  tickets=t.data||[];
  tasks=k.data||[];
  settings=s.data||{start_date:'2027-01-01'};
  profile=profiles.find(x=>x.id===session.user.id)||profile;
  if(!profile) throw new Error('Profil wurde nicht gefunden. Bitte neu registrieren.');
  try{ await sb.rpc('finalize_missed_days'); }catch(e){}
  const [e2,t2]=await Promise.all([
    sb.from('daily_entries').select('*'),
    sb.from('penalty_tickets').select('*')
  ]);
  if(!e2.error) entries=e2.data;
  if(!t2.error) tickets=t2.data;
  mode='online';
  subscribeRealtime();
  showApp();
}
function subscribeRealtime(){try{sb.channel('challenge-live').on('postgres_changes',{event:'*',schema:'public'},()=>refreshOnline()).subscribe()}catch{}}
let refreshing=false;async function refreshOnline(){if(refreshing)return;refreshing=true;try{const [p,e,t,k,s]=await Promise.all([sb.from('profiles').select('*').order('created_at'),sb.from('daily_entries').select('*'),sb.from('penalty_tickets').select('*'),sb.from('penalty_tasks').select('*'),sb.from('app_settings').select('*').eq('id',1).single()]);if(!p.error&&!e.error&&!t.error&&!k.error&&!s.error){profiles=p.data;entries=e.data;tickets=t.data;tasks=k.data;settings=s.data;profile=profiles.find(x=>x.id===session.user.id)||profile;renderAll()}}finally{refreshing=false}}
async function auth(action){
  const name=$('authName').value.trim();
  const password=$('authPassword').value;
  if(!sb){setMessage($('authMessage'),'Keine Online-Verbindung. Bitte später erneut versuchen.',true);return}
  if(!name||password.length<6){setMessage($('authMessage'),'Bitte Namen und ein Passwort mit mindestens 6 Zeichen eingeben.',true);return}
  setMessage($('authMessage'),'Bitte warten …');
  try{
    const fn=action==='signup'?'register_account':'login_account';
    const {data,error}=await sb.rpc(fn,{p_nickname:name,p_password:password});
    if(error)throw error;
    if(data?.error){setMessage($('authMessage'),data.error,true);return}
    session={user:{id:data.id}};
    profile={id:data.id,nickname:data.nickname,role:'member',difficulty:0};
    localStorage.setItem('challenge365-session',JSON.stringify({id:data.id,nickname:data.nickname}));
    mode='online';
    await loadOnline();
  }catch(e){
    setMessage($('authMessage'),e.message||'Anmeldung fehlgeschlagen',true);
  }
}
async function logout(){
  localStorage.removeItem('challenge365-session');
  profile=null;
  session=null;
  mode='demo';
  showAuth();
}
function makeDemoTicket(uid,day){if(tickets.some(t=>t.user_id===uid&&Number(t.day_num)===Number(day)))return;const user=profiles.find(p=>p.id===uid);tickets.push({id:'ticket-'+uid+'-'+day,user_id:uid,day_num:day,original_tier:Number(user?.difficulty)||0,task_id:null,assigned_tier:null,status:'open',created_at:new Date().toISOString()})}
function finalizeDemo(){const n=currentDay();if(n<=1)return;for(const p of profiles){for(let d=1;d<=Math.min(365,n-1);d++){if(!entryFor(p.id,d)){entries.push({user_id:p.id,day_num:d,status:'missed',reps:0});makeDemoTicket(p.id,d)}}}demo.entries=entries;demo.tickets=tickets;saveDemo()}
function streak(uid){let s=0;for(let d=activeDay();d>=1;d--){const e=entryFor(uid,d);if(e?.status==='done')s++;else if(e?.status==='rest')continue;else break}return s}
function totalDone(uid){return entries.filter(e=>e.user_id===uid&&e.status==='done').length}
function renderAll(){renderToday();renderGroup();renderTickets();renderWheel();renderHistory();renderCalendar();renderAdmin()}
function renderToday(){const d=activeDay(),e=entryFor(profile.id,d),done=totalDone(profile.id);$('dateLabel').textContent=new Date().toLocaleDateString('de-DE',{weekday:'long',day:'numeric',month:'long',year:'numeric'});$('dayLabel').textContent=`TAG ${d} / 365`;$('targetNumber').textContent=d;$('doneStat').textContent=done;$('streakStat').textContent=streak(profile.id);$('progressStat').textContent=Math.round(done/365*100)+'%';$('progressBar').style.width=Math.min(100,done/365*100)+'%';const map={done:['Geschafft','done'],rest:['Pause','rest'],missed:['Verpasst','missed']};const [txt,cls]=map[e?.status]||['Noch offen','neutral'];$('statusPill').textContent=txt;$('statusPill').className='status-pill '+cls;const notStarted=currentDay()<1||currentDay()>365;$('doneBtn').disabled=!!e||notStarted;$('restBtn').disabled=!!e||notStarted;$('missBtn').disabled=!!e||notStarted;setMessage($('todayMessage'),currentDay()<1?`Die Challenge startet am ${startDate().toLocaleDateString('de-DE')}. Einträge sind vorher noch gesperrt.`:currentDay()>365?'Die Challenge ist abgeschlossen.':e?`Für heute ist „${txt}“ eingetragen.`:'Trage deinen Tagesstatus ein. Eine Pause erzeugt kein Straf-Ticket.');
 const mini=$('myMiniCalendar');mini.innerHTML='';for(let i=1;i<=70;i++){const en=entryFor(profile.id,i),el=document.createElement('span');el.className='mini-day '+(en?.status||'');el.title=`Tag ${i}: ${en?.status||'noch offen'}`;mini.append(el)}
 const sum=$('openTicketsSummary'),open=openTickets();sum.innerHTML=open.length?open.slice(0,4).map(t=>`<div class="ticket-row"><div><strong>Tag ${t.day_num}</strong><small>${tierName(t.original_tier)} · Dreh noch offen</small></div><button class="btn secondary small" data-wheel-ticket="${t.id}">Zum Rad</button></div>`).join(''):'<div class="empty-state">Keine offenen Straf-Tickets. Dein nächster Eintrag wartet hier.</div>';
}
function renderGroup(){const sorted=[...profiles].sort((a,b)=>totalDone(b.id)-totalDone(a.id));$('memberCount').textContent=`${profiles.length} PERSONEN`;$('membersList').innerHTML=sorted.map((p,i)=>{const done=totalDone(p.id),pct=Math.round(done/365*100);return `<div class="member-row"><div class="avatar">${escapeHTML((p.nickname||'?').slice(0,1).toUpperCase())}</div><div class="member-meta"><strong>${escapeHTML(p.nickname)}</strong><small>${done} Tage geschafft · Serie ${streak(p.id)} Tage</small><div class="progress"><i style="width:${pct}%"></i></div></div><div class="member-end"><span class="rank">#${i+1}</span><span class="tier-tag tier-${p.difficulty}">${tierName(p.difficulty)}</span></div></div>`}).join('')||'<div class="empty-state">Noch keine Mitglieder.</div>'}
function taskTitle(ticket){if(!ticket.task_id)return '';return tasksById(ticket.task_id)?.title||''}
function renderTickets(){const mine=myTickets(),open=mine.filter(t=>t.status==='open');$('ticketCount').textContent=`${open.length} OFFEN`;$('ticketList').innerHTML=open.length?open.map(t=>`<div class="ticket-row"><div><strong>Tag ${t.day_num}</strong><small>Ausgangsstufe: ${tierName(t.original_tier)}</small></div><button class="btn primary small" data-select-ticket="${t.id}">Drehen</button></div>`).join(''):'<div class="empty-state">Aktuell kein offenes Ticket. Das Rad wird erst nach einem verpassten Tag freigeschaltet.</div>';
 const counts=[0,1,2,3].map(t=>({tier:t,total:tasks.filter(x=>x.tier===t).length,used:tasks.filter(x=>x.tier===t&&x.claimed_by_ticket).length}));$('poolOverview').innerHTML=counts.map(x=>`<div class="pool-line"><span>${tierNames[x.tier]}</span><div class="pool-bar"><i style="width:${x.total?((x.total-x.used)/x.total*100):0}%"></i></div><b>${x.total-x.used}</b></div>`).join('')+`<p class="tiny">${tasks.filter(x=>!x.claimed_by_ticket).length} von 365 Aufgaben verfügbar</p>`;
}
function renderWheel(){const open=openTickets();if(!activeTicket||!tickets.some(t=>t.id===activeTicket))activeTicket=open[0]?.id||null;const t=tickets.find(x=>x.id===activeTicket);$('wheelPrompt').textContent=t?(t.status==='open'?`Straf-Ticket für Tag ${t.day_num} · ${tierName(t.original_tier)}`:`Tag ${t.day_num}: Dreh bereits erfolgt`):'Kein offenes Ticket ausgewählt.';$('spinBtn').disabled=!t||t.status!=='open'||spinBusy;drawWheel();}
function drawWheel(){const c=$('wheelCanvas'),ctx=c.getContext('2d'),r=c.width/2;ctx.clearRect(0,0,c.width,c.height);const ticket=tickets.find(x=>x.id===activeTicket);let pool=tasks.filter(x=>!x.claimed_by_ticket);if(ticket){const eligible=pool.filter(x=>x.tier<=ticket.original_tier),top=eligible.reduce((m,x)=>Math.max(m,x.tier),-1);pool=eligible.filter(x=>x.tier===top)}if(!pool.length)pool=tasks;let start=-Math.PI/2;pool.forEach((item,i)=>{const a=Math.PI*2/pool.length;ctx.beginPath();ctx.moveTo(r,r);ctx.arc(r,r,start,start+a);ctx.closePath();const base=tierColors[item.tier];ctx.fillStyle=base;ctx.globalAlpha=.78+(i%4)*.06;ctx.fill();ctx.globalAlpha=1;ctx.strokeStyle='#101d31';ctx.lineWidth=pool.length>180?1:2;ctx.stroke();start+=a});ctx.beginPath();ctx.arc(r,r,62,0,Math.PI*2);ctx.fillStyle='#0c192c';ctx.fill();ctx.strokeStyle='#f6cb52';ctx.lineWidth=8;ctx.stroke();ctx.fillStyle='#f6cb52';ctx.font='bold 26px Space Grotesk';ctx.textAlign='center';ctx.textBaseline='middle';ctx.fillText(String(pool.length),r,r)}
async function spin(ticketId){if(spinBusy)return;const t=tickets.find(x=>x.id===ticketId);if(!t||t.status!=='open')return;spinBusy=true;activeTicket=ticketId;$('spinBtn').disabled=true;$('spinResult').innerHTML='';$('wheelPrompt').textContent='Das Rad dreht …';$('wheelCanvas').classList.remove('spinning');void $('wheelCanvas').offsetWidth;$('wheelCanvas').classList.add('spinning');await new Promise(r=>setTimeout(r,2200));try{let result;if(mode==='online'){const {data,error}=await sb.rpc('spin_ticket',{ticket_uuid:ticketId});if(error)throw error;result=data;await refreshOnline()}else{const avail=tasks.filter(x=>!x.claimed_by_ticket&&x.tier<=t.original_tier);const maxTier=avail.reduce((m,x)=>Math.max(m,x.tier),-1);if(maxTier<0)throw new Error('Keine Aufgaben mehr verfügbar.');const pool=avail.filter(x=>x.tier===maxTier),chosen=pool[Math.floor(Math.random()*pool.length)];chosen.claimed_by_ticket=t.id;chosen.claimed_at=new Date().toISOString();t.task_id=chosen.id;t.assigned_tier=chosen.tier;t.status='assigned';result={ticket_id:t.id,task_id:chosen.id,tier:chosen.tier,title:chosen.title};demo.tasks=tasks;demo.tickets=tickets;saveDemo();renderAll()}
 $('wheelCanvas').classList.remove('spinning');$('wheelPrompt').textContent=`Gezogen für Tag ${t.day_num}`;$('spinResult').innerHTML=`<div class="result-card"><strong>GEZOGENE AUFGABE · ${tierName(result.tier).toUpperCase()}</strong><p>${escapeHTML(result.title)}</p><span class="tiny">Aufgabe Nr. ${result.task_id} ist jetzt für alle anderen gesperrt.</span></div>`;
 }catch(err){$('wheelCanvas').classList.remove('spinning');$('wheelPrompt').textContent='Dreh nicht möglich';$('spinResult').innerHTML=`<div class="empty-state">${escapeHTML(err.message||'Fehler beim Drehen')}</div>`}finally{spinBusy=false;renderTickets();renderHistory();renderGroup();renderWheel()}}
function renderHistory(){const mine=myTickets();$('historyCount').textContent=`${mine.length} EINTRÄGE`;$('myTicketHistory').innerHTML=mine.length?mine.map(t=>{const title=taskTitle(t);return `<div class="history-row"><div class="history-main"><strong>Tag ${t.day_num}</strong><small>Ausgangsstufe ${tierName(t.original_tier)} · ${t.status==='open'?'Dreh offen':t.status==='completed'?'Erledigt':'Aufgabe gezogen'}</small>${title?`<p>${escapeHTML(title)}</p><span class="tier-tag tier-${t.assigned_tier}">${tierName(t.assigned_tier)}</span>`:''}</div>${t.status==='assigned'?`<button class="btn secondary small" data-complete-ticket="${t.id}">Als erledigt markieren</button>`:t.status==='completed'?'<span class="tier-tag tier-0">Abgeschlossen</span>':''}</div>`}).join(''):'<div class="empty-state">Noch keine Straf-Tickets vorhanden.</div>';
 const used=tasks.filter(t=>t.claimed_by_ticket).sort((a,b)=>a.id-b.id);$('usedCount').textContent=`${used.length} / 365`;$('usedTasks').innerHTML=used.length?used.map(t=>`<div class="used-item"><b>#${t.id}</b> · ${tierNames[t.tier]}<br>${escapeHTML(t.title)}</div>`).join(''):'<div class="empty-state">Noch keine Aufgabe wurde gezogen.</div>'}
function renderCalendar(){const d=new Date(startDate());d.setMonth(d.getMonth()+calendarMonth);const y=d.getFullYear(),m=d.getMonth();$('monthTitle').textContent=d.toLocaleDateString('de-DE',{month:'long',year:'numeric'});const box=$('monthCalendar');box.innerHTML=['Mo','Di','Mi','Do','Fr','Sa','So'].map(x=>`<div class="cal-weekday">${x}</div>`).join('');const first=(new Date(y,m,1).getDay()+6)%7,days=new Date(y,m+1,0).getDate();for(let i=0;i<first;i++)box.insertAdjacentHTML('beforeend','<div></div>');for(let day=1;day<=days;day++){const date=new Date(y,m,day),num=Math.floor((date-startDate())/86400000)+1,ent=num>=1&&num<=365?entryFor(profile.id,num):null,cls=ent?.status||'',isFuture=date>new Date(new Date().toDateString());box.insertAdjacentHTML('beforeend',`<button class="cal-day ${cls} ${num===activeDay()?'today':''}" ${isFuture?'disabled':''} title="${num>0&&num<=365?'Tag '+num:'Außerhalb der Challenge'}">${day}</button>`)}}
function renderAdmin(){if(profile?.role!=='admin')return;$('adminStart').value=settings.start_date;$('adminMembers').innerHTML=profiles.map(p=>`<div class="member-row"><div><strong>${escapeHTML(p.nickname)}</strong><small>${p.role==='admin'?'Admin':'Teilnehmer'}</small></div><select class="admin-member-select" data-tier-user="${p.id}">${tierNames.map((x,i)=>`<option value="${i}" ${Number(p.difficulty)===i?'selected':''}>${x}</option>`).join('')}</select></div>`).join('')}
async function setEntry(status){const day=activeDay();if(entryFor(profile.id,day)){setMessage($('todayMessage'),'Für heute wurde bereits ein Status gespeichert.',true);return}const reps=status==='done'?day:0;try{if(mode==='online'){const {error}=await sb.from('daily_entries').upsert({user_id:profile.id,day_num:day,status,reps,updated_at:new Date().toISOString()},{onConflict:'user_id,day_num'});if(error)throw error;await sb.rpc('finalize_missed_days');await refreshOnline()}else{entries.push({user_id:profile.id,day_num:day,status,reps});if(status==='missed')makeDemoTicket(profile.id,day);demo.entries=entries;demo.tickets=tickets;saveDemo();finalizeDemo();renderAll()}setMessage($('todayMessage'),status==='rest'?'Pause eingetragen. Dafür wird kein Straf-Ticket erstellt.':status==='missed'?'Tag als verpasst markiert. Ein eigenes Straf-Ticket wurde erstellt.':'Als geschafft eingetragen. Gut dokumentiert!');renderAll()}catch(e){setMessage($('todayMessage'),e.message,true)}}
async function completeTicket(id){try{if(mode==='online'){const {error}=await sb.rpc('complete_ticket',{ticket_uuid:id});if(error)throw error;await refreshOnline()}else{const t=tickets.find(x=>x.id===id);if(t)t.status='completed';demo.tickets=tickets;saveDemo();renderAll()}}catch(e){alert(e.message)}}
async function setTier(uid,tier){try{if(mode==='online'){const {error}=await sb.rpc('admin_set_difficulty',{target_user:uid,new_tier:Number(tier)});if(error)throw error;await refreshOnline()}else{const p=profiles.find(x=>x.id===uid);if(p)p.difficulty=Number(tier);demo.users=profiles;saveDemo();renderAll()}}catch(e){alert(e.message)}}
async function setStart(date){if(!date)return;try{if(mode==='online'){const {error}=await sb.rpc('admin_set_start_date',{new_start:date});if(error)throw error;await refreshOnline()}else{settings.start_date=date;demo.start_date=date;saveDemo();renderAll()}setMessage($('adminMessage'),'Startdatum gespeichert.')}catch(e){setMessage($('adminMessage'),e.message,true)}}
function exportBackup(){const data={settings,profiles:profiles.map(p=>({id:p.id,nickname:p.nickname,role:p.role,difficulty:p.difficulty})),entries,tickets,tasks:tasks.map(t=>({id:t.id,tier:t.tier,title:t.title,claimed_by_ticket:t.claimed_by_ticket}))};const a=document.createElement('a'),url=URL.createObjectURL(new Blob([JSON.stringify(data,null,2)],{type:'application/json'}));a.href=url;a.download='365-gruppenchallenge-backup.json';a.click();URL.revokeObjectURL(url)}
function go(tab){document.querySelectorAll('.nav-btn').forEach(b=>b.classList.toggle('active',b.dataset.tab===tab));document.querySelectorAll('.tab-panel').forEach(x=>x.classList.toggle('active',x.id==='tab-'+tab));if(tab==='wheel')renderWheel()}
// UI events
document.querySelectorAll('.nav-btn').forEach(b=>b.onclick=()=>go(b.dataset.tab));document.querySelectorAll('[data-goto]').forEach(b=>b.onclick=()=>go(b.dataset.goto));
$('signupBtn').onclick=()=>auth('signup');
$('loginBtn').onclick=()=>auth('login');
$('logoutBtn').onclick=logout;$('doneBtn').onclick=()=>setEntry('done');$('restBtn').onclick=()=>setEntry('rest');$('missBtn').onclick=()=>setEntry('missed');$('spinBtn').onclick=()=>activeTicket&&spin(activeTicket);$('saveStart').onclick=()=>setStart($('adminStart').value);$('exportBtn').onclick=exportBackup;$('prevMonth').onclick=()=>{calendarMonth--;renderCalendar()};$('nextMonth').onclick=()=>{calendarMonth++;renderCalendar()};$('themeBtn').onclick=()=>document.body.classList.toggle('light-mode');
document.addEventListener('click',e=>{const st=e.target.closest('[data-select-ticket],[data-wheel-ticket]');if(st){activeTicket=st.dataset.selectTicket||st.dataset.wheelTicket;$('spinResult').innerHTML='';go('wheel');renderWheel();return}const complete=e.target.closest('[data-complete-ticket]');if(complete)completeTicket(complete.dataset.completeTicket)});
document.addEventListener('change',e=>{if(e.target.matches('[data-tier-user]'))setTier(e.target.dataset.tierUser,e.target.value)});
// startup
(async () => {
  try {
    await connect();
    if (mode === 'online') return;
  } catch (e) {
    console.warn('Online-Verbindung fehlgeschlagen:', e);
  }
  try {
    const saved = JSON.parse(localStorage.getItem(KEY) || '{}');
    if (saved.users?.length) {
      demoLoad();
      profile = profiles[0];
      showApp();
    } else {
      showAuth();
    }
  } catch (e) {
    showAuth();
  }
})();
})();
