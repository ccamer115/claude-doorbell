import json,sys,html
M=json.load(open(sys.argv[1])); OUT=sys.argv[2]
def m(k,w='now'): return M[k][w]
def clim(s): return f"{s['climb75_s']:.0f} s, +{s['climb75_dh']/1000:.1f} km, stalls at {s['climb75_v']:.0f} m/s"
def lvl(s,st): 
    return "down to stall" if abs(s['level_min']-st)<0.5 else f"<b class=bad>only above {s['level_min']:.0f} m/s</b>"
rows=[]
def R(id,name,actor,group,cls,mass,top_now,top_new,st_now,st_new,stg,climb_now,climb_new,lvl_now,lvl_new,dive,flags,why,star=True,kind='craft',fold=None):
    rows.append(dict(id=id,name=name,actor=actor,group=group,cls=cls,mass=mass,top_now=top_now,top_new=top_new,st_now=st_now,st_new=st_new,stg=stg,
      climb_now=climb_now,climb_new=climb_new,lvl_now=lvl_now,lvl_new=lvl_new,dive=dive,flags=flags,why=why,star=star,kind=kind,fold=fold or {}))
S=lambda k,w='now':m(k,w)
# fighters
R('lance','Lance','sabre','Fighter','small','not in data','325 (Shift 406)','<b>300</b> (Shift 375)','75 (own row, lancerow_v70, Claude\'s number)','75 (keep)',
  '1.6, fading to 0.9 from 1 km to 4 km',clim(S('sabre')),clim(S('sabre','prop')),lvl(S('sabre'),75),lvl(S('sabre','prop'),75),
  f"30° dive: {S('sabre')['dive30_v']:.0f} → {S('sabre','prop')['dive30_v']:.0f} m/s after 30 s",'player; wheels (rolling takeoff)','Fighter rule: top 300. Today it is the only fighter over 300 except the Moth (Costa\'s 29 Nov +25 override). Stall stays at its own 75.',
  fold={'air.sabre.top':300})
R('bombard','Bombard','longsword','Fighter / bomber','medium','not in data','300 (Shift 360)','300 (keep)','84.9 (28 % of top)','84.9 (keep)',
  '1.6, fading to 0.6 from 1 km to 4 km',clim(S('longsword')),'same',lvl(S('longsword'),84.9),'same',f"30° dive: {S('longsword')['dive30_v']:.0f} m/s after 30 s",
  'player; wheels (rolling takeoff); Crash Lab feel signed off 6 Dec','Already on the rule. Nothing to change.')
R('moth','Moth','banshee','Fighter (light hover)','small','not in data','365 (Shift 420)','<b>300</b> (Shift 345)','44 (own, Costa 10 Dec)','44 (keep)',
  '0.6 (default)', 'old jet model (see F2)', clim(S('banshee','prop'))+' (only if F2)', 'old jet model', lvl(S('banshee','prop'),44)+' (only if F2)', 'old jet model: dive gains along the path (path_k 1)',
  'player; <b>flies the OLD jetstall model</b> (stallflight skip 1, 10 Dec); HOVER cap 55 m/s','Fighter rule: top 300. Stall 44 stays (Costa\'s own number).',
  fold={'air.banshee.top':300,'air.space_banshee.top':300})
R('dragonfly','Dragonfly','seraph','Fighter-bomber (Amalgam)','small','not in data','300 (no Shift)','300 (keep)','84.9 (28 %)','84.9 (keep)','0.6 (default)',
  clim(S('seraph')),clim(S('seraph','prop'))+' (with F1)',lvl(S('seraph'),84.9),lvl(S('seraph','prop'),84.9)+' (with F1)',f"30° dive: {S('seraph')['dive30_v']:.0f} m/s",
  'AI wave bomber; player only in fly-in starts (air_start list)','Speed and stall already on the rule. The slow-flight problem is F1.')
R('hawkmoth','Hawkmoth','gigas','Fixed-wing','medium','not in data','300 (no Shift)','300 (keep)','84.9 (28 %)','84.9 (keep)','0.6 (default)',
  clim(S('gigas')),clim(S('gigas','prop'))+' (with F1)',lvl(S('gigas'),84.9),lvl(S('gigas','prop'),84.9)+' (with F1)',f"30° dive: {S('gigas')['dive30_v']:.0f} m/s",
  'fly-in start craft; hawkfloat_v70 ground float','Speed and stall already on the rule. The slow-flight problem is F1.')
# dropships
R('drawbridge','Drawbridge','pelican','Dropship (hover)','medium','<b>~29.8 t</b> + engines (flightdmg data: hull 21 t, parts 8.8 t, 1.9 t per engine)','225 table × 0.9 = <b>203</b> flown (Shift 283)','203 (keep)','50 (own, Costa 13 Dec)','50 (keep)',
  '0.8 (healthy wing 0.8)',clim(S('pelican')),'same',lvl(S('pelican'),50),'same',f"30° dive: {S('pelican')['dive30_v']:.0f} m/s",'player; HOVER + FLIGHT; S air brake (airbrake_v70)',
  'Dropship rule says 225, but your G19 note "still a little too fast" made it fly at 0.9 × 225 = 203. I kept your later call. Deny + note "225" to fly the full 225.')
R('lich','Lich','lich','Dropship (Amalgam, hover)','large','not in data','122 (no Shift)','122 (keep)','34.5 (28 %)','34.5 (keep)','0.6 (default)',
  clim(S('lich')),clim(S('lich','prop'))+' (with F1)',lvl(S('lich'),34.5),lvl(S('lich','prop'),34.5)+' (with F1)',f"30° dive: {S('lich')['dive30_v']:.0f} m/s",'player; HOVER + FLIGHT',
  'Already 0.81 × its old 150 (29 Nov). Heaviest craft, so it keeps the weakest push (0.6). The slow-flight problem is F1.')
R('cicada','Cicada + Amalgam dropship','phantom, spirit','Dropship (AI)','medium','not in data','no flight-table row (AI flight)','no change','none: stall flight needs a pilot','none','n/a','n/a','n/a','n/a','n/a','n/a',
  'AI only; not in the desert pilot list','Stall flight only runs for a seated pilot, so these never stall. Nothing to change unless you want them pilotable.',star=True)
# VTOL others
R('trebuchet','Trebuchet','vulture','VTOL gunship (hover)','large','not in data','150 (Shift = push only)','150 (keep)','40 (own, Costa 14 Dec)','40 (keep)','0.8',
  clim(S('vulture')),'same',lvl(S('vulture'),40),'same',f"30° dive: {S('vulture')['dive30_v']:.0f} m/s",'player; stallpair_v70','Your 14 Dec numbers (150 / 40). Nothing to change.')
R('crossbow','Crossbow','falcon','VTOL (hover)','small','not in data','162 (Shift 212)','162 (keep)','40 (own, Costa 14 Dec)','40 (keep)','0.8',
  clim(S('falcon')),'same',lvl(S('falcon'),40),'same',f"30° dive: {S('falcon')['dive30_v']:.0f} m/s",'player','Your G19 numbers (162 / Shift 212 / 40). Nothing to change.')
R('ballista','Ballista','hawk','VTOL (hover)','small','not in data','180 (Shift 235)','180 (keep)','40 (own, Costa 14 Dec)','40 (keep)','0.8',
  clim(S('hawk')),'same',lvl(S('hawk'),40),'same',f"30° dive: {S('hawk')['dive30_v']:.0f} m/s",'player; stallpair_v70','Your 14 Dec numbers (180 / 40). Nothing to change.')
R('spacemoth','Moth (space)','space_banshee','Fighter (space)','small','not in data','365 (Shift 420)','<b>300</b> with the Moth','none in space (stall flight is desert only)','none','n/a','n/a','n/a','n/a','n/a','n/a',
  'space map only','Follows the Moth row (same top).')
# flag rows
F=[]
def FR(id,title,what,now,new,why,star,fold):
    F.append(dict(id=id,title=title,what=what,now=now,new=new,why=why,star=star,fold=fold))
FR('F1','Healthy wing for Lich, Dragonfly, Hawkmoth','Give them the same "healthy wing" (induced 0.8) the Drawbridge, Trebuchet, Crossbow and Ballista got on 13 Dec after your "no oomph" note.',
   f"On full throttle they can't hold level flight under {S('lich')['level_min']:.0f} m/s (Lich) and {S('seraph')['level_min']:.0f} m/s (Dragonfly, Hawkmoth), far above their stall ({34.5} / 84.9). They sink at speeds where the wing should still fly.",
   'Level flight holds right down to the stall speed. Top speed, stall speed and the steep-climb stall stay the same.','Same fix you already approved for the other four. One data line per craft.',True,
   {'stallflight.craft.lich.induced':0.8,'stallflight.craft.seraph.induced':0.8,'stallflight.craft.gigas.induced':0.8})
FR('F2','Put the Moth on the same flight physics as everyone else','Today the Moth skips stall flight (skip 1, set 10 Dec when it had no HOVER mode). It flies the older jet model: stall 44, the nose drops below it, and dives gain speed along the path. Proposal: skip 0 plus the healthy wing (0.8), stall stays 44.',
   'An older, simpler model: a different feel from every other craft.',f"Same gravity trade as every other craft: a 75° climb from top speed lasts about {S('banshee','prop')['climb75_s']:.0f} s (modelled). It needs a flight test row before it ships: HOVER to FLIGHT with W (hover cap 55 sits above stall 44, so it can fly out).",
   'Your rule says every craft has a stall speed in flight mode with the gravity trade. The Moth is the only one left on the old model.',True,
   {'stallflight.craft.banshee.skip':0,'stallflight.craft.banshee.induced':0.8})
FR('F3','Lance: high-altitude push back to the fighter rule','Your 10 Dec fighter rule: full push to 1 km, fading to 0.6 g at 4 km. The Lance\'s own row (lancerow_v70, 14 Dec, Claude\'s number) raised that floor to 0.9 g.',
   f"From top speed a 75° climb lasts about {S('sabre','prop')['climb75_s']:.0f} s and gains about {S('sabre','prop')['climb75_dh']/1000:.0f} km before it stalls (modelled, at 300 m/s). It nearly never runs out.",
   'About 53 s and +7.7 km, the same as the Bombard. Stall 75 and the low-speed fix from your "barely fighting stall" note stay.','The 0.9 floor was not part of your stall complaint. It lets the Lance out-climb the rule.',True,
   {'stallflight.craft.sabre.lancerow_v70.alt_static_g':0.6})
json.dump(dict(rows=rows,flags=F),open('/tmp/rows.json','w'),indent=1)
tpl=open('page.tpl').read()
open(OUT,'w').write(tpl.replace('/*DATA*/',json.dumps(dict(rows=rows,flags=F))))
print('ok',len(rows),len(F))
