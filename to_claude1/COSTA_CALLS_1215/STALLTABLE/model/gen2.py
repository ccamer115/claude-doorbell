import json,sys
M=json.load(open('/tmp/model_v2.json')); OUT=sys.argv[1]
def clim(s): return f"{s['climb75_s']:.0f} s, +{s['climb75_dh']/1000:.1f} km, stalls at {s['climb75_v']:.0f} m/s"
def lvl(s,st): return "down to stall" if abs(s['level_min']-st)<0.5 else f"<b class=bad>only above {s['level_min']:.0f} m/s</b>"
def dive(s): return f"30° dive: {s['dive30_v']:.0f} m/s after 30 s"
rows=[]
def R(id,name,actor,group,cls,mass,top,st,stg,k,flags,why,measured=''):
    s=M[k] if k else None
    rows.append(dict(id=id,name=name,actor=actor,group=group,cls=cls,mass=mass,top_now=top[0],top_new=top[1],st_now=st[0],st_new=st[1],stg=stg,
      climb_now=clim(s) if s else 'n/a',climb_new=measured or '',lvl_now=lvl(s,s['stall']) if s else 'n/a',lvl_new='',dive=dive(s) if s else 'n/a',flags=flags,why=why,star=False,kind='craft',fold={}))
R('lance','Lance','sabre','Fighter','small','not in data',('325 (Shift 406)','<b>260</b> (Shift 300)'),('75 (own)','75'),'1.6 → 0.6 at 4 km (F3)','sabre','player','Your 260 / 300. F3 applied.')
R('bombard','Bombard','longsword','Fighter / bomber','medium','not in data',('300 (Shift 360)','<b>220</b> (Shift 250)'),('84.9 (28 %)','<b>62.2</b> (28 % of 220)'),'1.6 → 0.6 at 4 km','longsword','player; wheels','Your 220 / 250. Stall re-derived (see the stall choice box).')
R('moth','Moth','banshee','Fighter (light hover)','small','not in data',('365 (Shift 420)','<b>280</b> (Shift 320)'),('44 (own)','44'),'0.6','banshee','player; now on stall flight (F2)','Your 280 / 320. F2 applied: same physics as everyone else.')
R('dragonfly','Dragonfly','seraph','Fighter-bomber (Amalgam)','small','not in data',('300 (no Shift)','<b>260</b> (Shift 300, new)'),('84.9 (28 %)','<b>73.5</b> (28 % of 260)'),'0.6','seraph','AI wave bomber (scripted runs at 110 m/s: unaffected); player in fly-in starts','Your 260 / 300. F1 applied.')
R('hawkmoth','Hawkmoth','gigas','Fixed-wing','medium','not in data',('300 (no Shift)','<b>220</b> (Shift 250, new)'),('84.9 (28 %)','<b>62.2</b> (28 % of 220)'),'0.6','gigas','fly-in start craft','Your 220 / 250. F1 applied.')
R('drawbridge','Drawbridge','pelican','Dropship (hover)','medium','~29.8 t + engines',('203 flown (Shift 283)','<b>160</b> flown (Shift 200)'),('50 (own)','50'),'0.8','pelican','player; S air brake kept','Your 160 / 200, flown as is (the old x0.9 share no longer applies to it).',
  measured='<span class="tag game">measured</span> game controller (cloud, stand-in model): top 161 of 160 (was 202 of 225); 75° climb stalls after 34.6 s from 132 m/s; 30° dive 199 m/s')
R('lich','Lich','lich','Dropship (Amalgam, hover)','large','not in data',('122','122 (approved)'),('34.5','34.5'),'0.6','lich','player','Approved unchanged. F1 applied.')
R('cicada','Cicada + Amalgam dropship','phantom, spirit','Dropship (AI)','medium','not in data',('AI flight','no change (approved)'),('none','none'),'n/a',None,'AI only','Approved unchanged.')
R('trebuchet','Trebuchet','vulture','VTOL gunship (hover)','large','not in data',('150 (Shift push only)','<b>120</b> (Shift push only)'),('40 (own)','40'),'0.8','vulture','player','Your 120; Shift stays thrust only.')
R('crossbow','Crossbow','falcon','VTOL (hover)','small','not in data',('162 (Shift 212)','<b>120</b> (Shift 160)'),('40 (own)','40'),'0.8','falcon','player','Your 120 / 160.')
R('ballista','Ballista','hawk','VTOL (hover)','small','not in data',('180 (Shift 235)','<b>140</b> (Shift 180)'),('40 (own)','40'),'0.8','hawk','player','Your 140 / 180.')
R('spacemoth','Moth (space)','space_banshee','Fighter (space)','small','not in data',('365 (Shift 420)','<b>280</b> (Shift 320)'),('none in space','none'),'n/a',None,'space only','Follows the Moth.')
F=[]
for fid,t,w in [('F1','Healthy wing for Lich, Dragonfly, Hawkmoth','Approved. Folded: induced 0.8. Level flight now holds down to the stall speed (modelled).'),
 ('F2','The Moth on the same flight physics','Approved. Folded: skip 0 + induced 0.8, stall 44. The cloud tree has no Moth tuning row, so its HOVER to FLIGHT row is a PC row.'),
 ('F3','Lance high-altitude push 0.6 g','Approved. Folded: alt_static_g 0.6 (wins over lancerow_v70 0.9).')]:
    F.append(dict(id=fid,title=t,what=w,now='',new='',why='',star=False,fold={}))
F.append(dict(id='RW1',title='Runway stall matches the air stall (Lance)',what='Proposal, not folded: rolltakeoff_v69 uses the stall speed and wing that stall flight uses for each craft (Lance 75 m/s, wing 1.2), instead of its own 28 % of top with the wreck wing. Today at 260 top it works out 73.5 m/s.',now='',new='',why='',star=True,fold={}))
tpl=open('page2.tpl').read()
open(OUT,'w').write(tpl.replace('/*DATA*/',json.dumps(dict(rows=rows,flags=F))))
print('ok')
