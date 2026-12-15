<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Stall speed and gravity: every craft (v2, folded)</title>
<style>
:root{--ink:#1b1f1b;--mut:#5d655d;--line:#d4d9d4;--unsc:#3b7a3b;--bg:#f6f8f6;--ok:#2e7d32;--no:#b3261e;--bad:#b3261e}
*{box-sizing:border-box}body{margin:0;font:15px/1.45 -apple-system,Segoe UI,Roboto,sans-serif;color:var(--ink);background:#fff}
main{max-width:1180px;margin:0 auto;padding:14px}
h1{font-size:21px;margin:4px 0 6px}h2{font-size:17px;border-bottom:2px solid var(--unsc);padding-bottom:3px;margin:26px 0 10px}
.mut{color:var(--mut);font-size:13px}.bad{color:var(--bad)}
.box{background:var(--bg);border:1px solid var(--line);border-radius:8px;padding:10px 12px;margin:10px 0}
.legend span{display:inline-block;margin-right:12px}
.tag{display:inline-block;font-size:11px;padding:1px 6px;border-radius:9px;border:1px solid var(--line);background:#fff;margin-right:4px}
.tag.read{border-color:#3b7a3b;color:#3b7a3b}.tag.model{border-color:#8a6d00;color:#8a6d00}.tag.game{border-color:#1f5fa8;color:#1f5fa8}
table{border-collapse:collapse;width:100%;font-size:13px}th,td{border:1px solid var(--line);padding:6px 7px;vertical-align:top;text-align:left}
th{background:#eef5ee;position:sticky;top:0;z-index:1}
td.name b{font-size:14px}.chg{background:#fff8e1}
.ctl{min-width:170px}.ctl button{font:inherit;font-size:14px;padding:7px 10px;border-radius:7px;border:1px solid var(--line);background:#fff;margin:0 4px 6px 0;cursor:pointer}
.ctl button.on.ap{background:var(--ok);border-color:var(--ok);color:#fff}.ctl button.on.dn{background:var(--no);border-color:var(--no);color:#fff}
.ctl textarea{width:100%;min-height:44px;font:inherit;font-size:13px;border:1px solid var(--line);border-radius:6px;padding:5px}
.star{color:#b8860b;font-weight:700}
.bar{position:sticky;bottom:0;background:#fff;border-top:1px solid var(--line);padding:10px 14px;display:flex;gap:8px;flex-wrap:wrap;align-items:center;justify-content:center}
.bar button{font:inherit;padding:9px 14px;border-radius:8px;border:1px solid var(--unsc);background:var(--unsc);color:#fff;cursor:pointer}
.bar button.sec{background:#fff;color:var(--unsc)}
#out{width:100%;min-height:160px;font:12px/1.4 ui-monospace,Consolas,monospace;display:none;margin-top:8px}
.flag{border:1px solid var(--line);border-radius:8px;padding:10px 12px;margin:10px 0}
.flag h3{margin:0 0 6px;font-size:15px}.flag .two{display:grid;grid-template-columns:1fr 1fr;gap:10px}
@media (max-width:820px){
 table,thead,tbody,tr,td{display:block;width:100%}thead{display:none}
 tr{border:1px solid var(--line);border-radius:8px;margin:12px 0;padding:6px;background:#fff}
 td{border:none;border-bottom:1px dashed var(--line);padding:5px 4px}td:last-child{border-bottom:none}
 td::before{content:attr(data-h);display:block;font-size:11px;color:var(--mut);text-transform:uppercase;letter-spacing:.03em}
 .flag .two{grid-template-columns:1fr}
}
</style></head><body><main>
<h1>Stall speed and gravity: every craft (v2: your verdicts folded)</h1>
<p class="mut">Fiction: a video game. Job: COSTA_CALLS_1215, part 2 ("All models review needed"). Code read: PC HEAD 11273cdc + REVIEW_STACK v6. 15 Dec 2026. Version 2: your 01:52Z verdicts are folded (stallreview_v70, ON in v7).</p>

<div class="box"><b>Version 2 (15 Dec, after your answers at 01:52Z).</b> Your speeds, F1, F2 and F3 are folded into one switch, <code>stallreview_v70</code>, ON for v7 (PLAY_SAFE: <code>REACH_STALLREVIEW_V70=off</code> brings every old number back). The climb, level and dive columns are re-run at your numbers. You can still tap Approve or Deny with a note on any row if a number should move again; Export as before.</div>
<div class="box"><b>Stall choice (your call, easy to flip):</b> the Bombard, Dragonfly and Hawkmoth had no own stall, so their stall is 28 % of the new top: <b>62.2 / 73.5 / 62.2 m/s</b> (was 84.9). I picked this because:
<ul style="margin:6px 0 0;padding-left:20px">
<li>Keeping 84.9 at a 220 top leaves the Bombard only 2.6 x stall at top speed. With its own wing (not in F1) it also couldn't hold level under 92 m/s (modelled).</li>
<li>Re-derived, every fighter sits at about 3.5 x stall, like the Lance (260 / 75).</li>
<li>To keep 84.9 for one craft, add <code>"stall_mps": 84.9</code> to its row in data/v70/stallreview.json.</li>
</ul></div>
<div class="box"><b>Shift:</b> your Shift numbers are absolute: Shift top = your number, so boost_x = Shift / top. The Dragonfly and Hawkmoth now have a Shift bar. The Trebuchet keeps its thrust-only HEAVY PUSH.</div>
<div class="box" style="border-color:#b3261e"><b>Mismatch found (not changed, waiting on you):</b> the Lance's rolling takeoff (rolltakeoff_v69, fps/v69/rolltakeoff/rolltakeoff.gd:272-283) works out its own stall as 28 % of the table top. It ignores the Lance's own 75 m/s and its own wing (it uses the wreck wing, 3.2, where the Lance flies on 1.2).
<ul style="margin:6px 0 0;padding-left:20px">
<li>Before your verdicts it used 92 m/s (325 top), so the runway asked for more speed than the air does.</li>
<li>At your 260 top it works out 73.5 m/s, close to 75 by chance. The wing difference is still there.</li>
<li>The Bombard (the other wheeled craft) has no own stall, so its runway and air numbers agree (62.2).</li>
<li>The fix would be one line: rolltakeoff reads the same stall and wing stall flight uses. Approve or Deny on the "Runway stall" row below.</li>
</ul></div>
<div class="box legend"><b>Where each number comes from:</b><br>
<span><span class="tag read">read</span> read from the data/code on 11273cdc + v6</span>
<span><span class="tag model">modelled</span> a port of the game's own flight step (stallflight.gd + freefall.gd), not a game run</span>
<span><span class="tag game">measured</span> measured in a game run</span>
<p class="mut" style="margin:6px 0 0"><b>Modelled</b> means: the step equations were copied 1:1 into a script and flown in 2D at 60 Hz, starting at 300 m and full throttle.
 <ul class="mut" style="margin:4px 0 0;padding-left:18px">
 <li><b>Check of the port:</b> with the Drawbridge's old numbers (push 0.6, wreck wing 3.2) it gives "can't hold level under 114 m/s", the same as the 114 m/s figure in the earlier stall-flight notes.</li>
 <li><b>"75° climb":</b> the craft starts at its top speed already climbing at 75°, and the pilot holds the nose there. The time runs until the wing stalls.</li>
 <li><b>"30° dive":</b> full throttle for 30 s at 30° nose down, starting from top speed.</li>
 <li><b>Not in the model:</b> wind, the turn rates, and the ground.</li>
 </ul></p>
<p class="mut" style="margin:6px 0 0"><b>Weight:</b> the flight step works in g, so a craft's mass in kg doesn't change how it flies. Weight only shows through the push (thrust at a standstill, in g), the wing and the Shift kick.
 <ul class="mut" style="margin:4px 0 0;padding-left:18px">
 <li>The only craft with a mass in the data is the Drawbridge (flightdmg).</li>
 <li>The size class (small, medium, large) is the crash table's.</li>
 <li>Heavy craft push less: the Lich gets 0.6 g, the VTOLs and dropships 0.8 g, the fighters 1.6 g.</li>
 </ul></p>
</div>

<h2>Every craft</h2>
<table id="t"><thead><tr>
<th>Craft</th><th>Size / mass <span class="tag read">read</span></th><th>Top speed m/s<br>before → now <span class="tag read">read</span></th><th>Stall m/s<br>before → now <span class="tag read">read</span></th>
<th>Push at standstill (g) <span class="tag read">read</span></th><th>75° climb from top speed (now) <span class="tag model">modelled</span></th><th>Full throttle holds level (now) <span class="tag model">modelled</span></th>
<th>Gravity trade (dive) <span class="tag model">modelled</span></th><th>Flags / why</th><th>Your answer</th></tr></thead><tbody></tbody></table>

<h2>Physics fixes (approved, folded)</h2>
<div id="flags"></div>

<h2>What still needs the PC</h2><ul><li>One flight-feel row per changed craft, flown by a person: the Lance, Bombard, Moth, Dragonfly, Hawkmoth, Drawbridge, Trebuchet, Crossbow and Ballista.</li><li>The Moth's HOVER to FLIGHT entry (F2).</li><li>Frame time is unchanged: data only, no new per-frame work.</li></ul><p class="mut">Plus data/v70/stallreview.json (this fold). Files read:
 <ul class="mut">
 <li>Speeds and stalls: data/v66/bfflight.json (air rows, jetstall stall rows), data/v69/stallflight.json, data/v68/freefall.json, data/v70/stallpair.json, data/v70/dbstall50.json, data/v70/g19fix.json.</li>
 <li>Size and mass: data/v66/crash.json, data/v67/flightdmg.json.</li>
 <li>Code: fps/v69/stallflight/stallflight.gd, fps/v68/freefall/freefall.gd.</li>
 </ul></p>
<div style="height:70px"></div>
</main>
<div class="bar"><span class="mut" id="cnt"></span><button id="ex">Export answers</button><button class="sec" id="dl">Download .json</button><button class="sec" id="clr">Clear</button></div>
<main style="padding-top:0"><textarea id="out" readonly></textarea></main>
<script>
const D=/*DATA*/;
const KEY='stalltable_1215_v2';
let A={};try{A=JSON.parse(localStorage.getItem(KEY)||'{}')}catch(e){A={}}
function save(){try{localStorage.setItem(KEY,JSON.stringify(A))}catch(e){}count()}
function esc(s){return String(s)}
function ctl(id,star){const a=A[id]||{};return `<div class="ctl" data-id="${id}">${star?'<div class="star">★ Approve</div>':''}<button class="ap ${a.v==='approve'?'on':''}" data-v="approve">Approve</button><button class="dn ${a.v==='deny'?'on':''}" data-v="deny">Deny</button><textarea placeholder="note (optional)">${a.note?a.note.replace(/</g,'&lt;'):''}</textarea></div>`}
const H=['Craft','Size / mass','Top speed before → now','Stall before → now','Push at standstill (g)','75° climb now / proposed','Holds level now / proposed','Gravity trade','Flags / why','Your answer'];
const tb=document.querySelector('#t tbody');
D.rows.forEach(r=>{const tr=document.createElement('tr');const ch=/<b>/.test(r.top_new);
 const c=[`<b>${r.name}</b><br><span class="mut">${r.actor} · ${r.group}</span>`,`${r.cls}<br><span class="mut">${r.mass}</span>`,`${r.top_now} → ${r.top_new}`,`${r.st_now} → ${r.st_new}`,r.stg,
 `${r.climb_now}${r.climb_new?'<br>'+r.climb_new:''}`,`${r.lvl_now}`,r.dive,`<span class="mut">${r.flags}</span><br>${r.why}`,ctl(r.id,r.star)];
 tr.innerHTML=c.map((x,i)=>`<td data-h="${H[i]}"${i===0?' class="name"':''}${(i===2&&ch)?' class="chg"':''}>${x}</td>`).join('');tb.appendChild(tr)});
const fl=document.getElementById('flags');
D.flags.forEach(f=>{const d=document.createElement('div');d.className='flag';
 d.innerHTML=`<h3>${f.id}. ${f.title}</h3><p>${f.what}</p>${ctl(f.id,f.star)}`;fl.appendChild(d)});
document.addEventListener('click',e=>{const b=e.target.closest('.ctl button');if(!b)return;const w=b.closest('.ctl');const id=w.dataset.id;A[id]=A[id]||{};
 A[id].v=(A[id].v===b.dataset.v)?'':b.dataset.v;A[id].t=new Date().toISOString();w.querySelectorAll('button').forEach(x=>x.classList.toggle('on',x.dataset.v===A[id].v));save()});
document.addEventListener('input',e=>{const t=e.target;if(t.tagName!=='TEXTAREA'||!t.closest('.ctl'))return;const id=t.closest('.ctl').dataset.id;A[id]=A[id]||{};A[id].note=t.value;A[id].t=new Date().toISOString();save()});
const all=()=>[...D.rows.map(r=>({id:r.id,label:r.name,top:r.top_new,stall:r.st_new,fold:r.fold})),...D.flags.map(f=>({id:f.id,label:f.title,fold:f.fold}))];
function count(){const n=all().length,k=all().filter(x=>A[x.id]&&A[x.id].v).length;document.getElementById('cnt').textContent=`${k} of ${n} answered`}
function payload(){return {job:'COSTA_CALLS_1215 part 2 STALLTABLE',base:'11273cdc+v6',exported:new Date().toISOString(),answers:all().map(x=>({id:x.id,label:x.label,answer:(A[x.id]||{}).v||'none',note:(A[x.id]||{}).note||'',fold_if_approved:x.fold}))}}
function text(){const p=payload();return 'STALLTABLE answers ('+p.exported+')\n'+p.answers.map(a=>`${a.id} ${a.label}: ${a.answer.toUpperCase()}${a.note?' | note: '+a.note:''}`).join('\n')+'\n\nJSON:\n'+JSON.stringify(p)}
document.getElementById('ex').onclick=()=>{const o=document.getElementById('out');o.style.display='block';o.value=text();o.focus();o.select();
 if(navigator.clipboard)navigator.clipboard.writeText(o.value).then(()=>{document.getElementById('cnt').textContent='Copied to clipboard'}).catch(()=>{})};
document.getElementById('dl').onclick=()=>{const b=new Blob([JSON.stringify(payload(),null,1)],{type:'application/json'});const a=document.createElement('a');a.href=URL.createObjectURL(b);a.download='stalltable_answers.json';a.click()};
document.getElementById('clr').onclick=()=>{A={};save();document.querySelectorAll('.ctl button').forEach(x=>x.classList.remove('on'));document.querySelectorAll('.ctl textarea').forEach(x=>x.value='')};
count();
</script></body></html>
