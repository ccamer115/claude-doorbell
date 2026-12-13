import json, math, pickle
import numpy as np
from scipy import ndimage as ndi
import os
OUTD=os.environ.get('RING_OUT','/tmp/p2').rstrip('/')
TREE=os.environ.get('RING_TREE','/root/m7/t7').rstrip('/')
d=pickle.load(open(OUTD+'/ring.pkl','rb'))
H2,top2,occ2,slope2=d['H2'],d['top2'],d['occ2'],d['slope2']
B=2600.0; R=2000.0; PAD=300.0; n2=H2.shape[0]
dm=json.load(open(TREE+'/data/v68/ridgefix/desert_map.json')); cp=json.load(open(TREE+'/data/v68/ridgefix/cover_plan.json'))
out={}
# ---- terrain barriers on arcs: passable runs for wraith (slope<22) and foot (<38), terrain only and with rocks
def rc(x,z): return int(round((z+B)/2)), int(round((x+B)/2))
arcs={}
for r in (600,1000,1400,1800):
    n=int(2*math.pi*r/2)
    res={}
    for name,lim,userocks in (('wraith_terrain',22,False),('wraith_with_props',22,True),('foot_terrain',38,False)):
        ok=[]
        for k in range(n):
            a=2*math.pi*k/n; x,z=r*math.cos(a),r*math.sin(a); i,j=rc(x,z)
            o=slope2[i,j]<lim
            if userocks: o=o and not occ2[i,j]
            ok.append(o)
        ok=np.array(ok)
        # runs (circular)
        if ok.all(): runs=[n*2.0]; blocks=[]
        else:
            s=np.argmin(ok); okr=np.roll(ok,-s); edges=np.flatnonzero(np.diff(np.r_[0,okr.astype(int),0]))
            runs=list((edges[1::2]-edges[::2])*2.0)
            nb=np.r_[1,(~okr).astype(int),1]; e2=np.flatnonzero(np.diff(np.r_[0,(~okr).astype(int),0])); blocks=list((e2[1::2]-e2[::2])*2.0)
        runs=np.array(runs); blocks=np.array(blocks) if len(blocks) else np.array([0.0])
        big=runs[runs>=28]
        res[name]={'passable_share':float(ok.mean()),'gaps_ge28m':int(len(big)),'gap_median_m':float(np.median(big)) if len(big) else 0,'blocked_runs_ge50m':int((blocks>=50).sum()),'longest_block_m':float(blocks.max())}
    arcs[r]=res
out['arcs']=arcs
# ---- sightlines: eye 1.7 -> target 1.7, terrain + prop tops, 24 dirs, cap 2500 m, from 400 seeded spots on foot-open ground in the ring
rng=np.random.default_rng(1313)
E=1.7; G=H2+top2
spots=[]
while len(spots)<400:
    x,z=rng.uniform(-R,R,2)
    if not(PAD<math.hypot(x,z)<=R): continue
    i,j=rc(x,z)
    if occ2[i,j] or slope2[i,j]>=38: continue
    spots.append((x,z))
L=[]; 
step=2.0; maxd=2500
dirs=[(math.cos(a),math.sin(a)) for a in np.linspace(0,2*math.pi,24,endpoint=False)]
ds=np.arange(step,maxd,step)
for (x,z) in spots:
    i0,j0=rc(x,z); h0=H2[i0,j0]+E
    for dx,dz in dirs:
        xx=x+dx*ds; zz=z+dz*ds
        inb=(np.abs(xx)<B-2)&(np.abs(zz)<B-2)
        dd=ds[inb]; ii=((zz[inb]+B)/2).round().astype(int); jj=((xx[inb]+B)/2).round().astype(int)
        g=G[ii,jj]; gt=H2[ii,jj]+E
        ang_block=np.maximum.accumulate((g-h0)/dd)
        ang_t=(gt-h0)/dd
        prev=np.r_[-1e9,ang_block[:-1]]
        vis=ang_t>=prev
        lv=dd[vis].max() if vis.any() else 0
        # sightline = first distance where the target becomes hidden and stays hidden for >=20 m? use first hidden point
        first_hidden=dd[~vis][0] if (~vis).any() else dd[-1]
        L.append((first_hidden,lv))
L=np.array(L)
fh=L[:,0]; lv=L[:,1]
out['sightlines']={'spots':len(spots),'rays':len(L),'eye_m':E,'clear_to_first_hidden':{'median':float(np.median(fh)),'p75':float(np.percentile(fh,75)),'p90':float(np.percentile(fh,90)),'share_over_400':float((fh>400).mean()),'share_at_cap_or_edge':float((fh>=2490).mean())},
   'farthest_visible_point':{'median':float(np.median(lv)),'p90':float(np.percentile(lv,90))}}
# ---- landmarks: terrain prominences (>=25 m above the 400 m-window floor, merged 250 m) + objects
H8=H2[::4,::4]  # 8 m
mx=ndi.maximum_filter(H8,size=51); mn=ndi.minimum_filter(H8,size=51)
pk=np.argwhere((H8==mx)&(H8-mn>=25))
keep=[]
for p in pk:
    if all(np.hypot(*(p-q))*8>250 for q in keep): keep.append(p)
LM=[]
for p in keep:
    x=-B+p[1]*8; z=-B+p[0]*8; LM.append({'kind':'terrain_high','x':x,'z':z,'top':float(H8[tuple(p)]),'prom':float(H8[tuple(p)]-mn[tuple(p)])})
rim=dm['features']['rim']
for s in rim['spires']: LM.append({'kind':'neck_spire','x':s['x'],'z':s['z'],'top':s['spire_top_y']})
for o in rim['outliers']: LM.append({'kind':'outlier_'+o['kind'],'x':o['x'],'z':o['z'],'top':None})
for h in cp['layers']['hulk']: LM.append({'kind':'hulk:'+h['name'],'x':h['x'],'z':h['z'],'top':h['y']+h['h'],'h':h['h']})
for g_ in cp['layers']['glass_city']: LM.append({'kind':'glass_city:'+g_['name'],'x':g_['x'],'z':g_['z'],'top':None})
for o in cp['layers']['oasis']: LM.append({'kind':'oasis','x':o['x'],'z':o['z'],'top':o['y']+10})
LM.append({'kind':'fortress Anvil','x':0,'z':0,'top':45.3+15})
# T1 F5 (ringtor_v70): tors from a tors.json (RING_TORS) count as landmarks, top = ground + stack height (they are props, so the gauge must be told)
if os.environ.get('RING_TORS',''):
    for t_ in json.load(open(os.environ['RING_TORS']))['tors']: LM.append({'kind':'tor:'+t_['id'],'x':t_['x'],'z':t_['z'],'top':t_['top']})
for nme,pp in dm['pois'].items():
    if nme in('firebase_anvil',): continue
    LM.append({'kind':'poi:'+nme+'('+pp['kind']+')','x':pp['x'],'z':pp['z'],'top':None})
# visibility of objects with a top height: from the 400 spots, terrain only LOS to the top (top None: use ground+8 m)
def ground(x,z):
    if abs(x)<B-2 and abs(z)<B-2: i,j=rc(x,z); return float(H2[i,j])
    return None
for l in LM:
    gg=ground(l['x'],l['z'])
    if l['top'] is None and gg is not None: l['top']=gg+8.0
    l['r_from_anvil']=math.hypot(l['x'],l['z'])
near=[l for l in LM if l['r_from_anvil']<=2300 and l['top'] is not None and abs(l['x'])<B-2 and abs(l['z'])<B-2]
def los(x,z,l):
    i0,j0=rc(x,z); h0=H2[i0,j0]+E
    D=math.hypot(l['x']-x,l['z']-z)
    if D<4: return True
    n=int(D/2); t=np.linspace(0,1,n)[1:-1]
    xx=x+(l['x']-x)*t; zz=z+(l['z']-z)*t
    ii=((zz+B)/2).round().astype(int); jj=((xx+B)/2).round().astype(int)
    line=h0+(l['top']-h0)*t
    # ignore the landmark's own footprint (last 40 m)
    m=(D*(1-t))>40
    return bool(np.all(H2[ii,jj][m]<=line[m]))
vis=[]
for (x,z) in spots[:200]:
    vis.append(sum(los(x,z,l) and math.hypot(l['x']-x,l['z']-z)<=1500 for l in near))
seen_share={}
for l in near:
    seen_share[l['kind']+f"@({l['x']:.0f},{l['z']:.0f})"]=float(np.mean([los(x,z,l) for (x,z) in spots[:200]]))
from scipy.spatial import cKDTree
inring=[l for l in near if l['r_from_anvil']<=2000]
P=np.array([(l['x'],l['z']) for l in inring]); dnn,_=cKDTree(P).query(P,k=2)
out['landmarks']={'listed_within_2300m':len(near),'within_ring':len(inring),'nn_spacing_median_m':float(np.median(dnn[:,1])),'nn_spacing_p90_m':float(np.percentile(dnn[:,1],90)),
  'visible_within_1500m_from_spot':{'median':float(np.median(vis)),'p10':float(np.percentile(vis,10)),'min':int(min(vis)),'max':int(max(vis))},
  'seen_share_top':sorted(seen_share.items(),key=lambda kv:-kv[1])[:12],
  'list':[{k:(round(v,1) if isinstance(v,float) else v) for k,v in l.items()} for l in sorted(near,key=lambda l:l['r_from_anvil'])]}
# far giants: neck spires (top 301/323) and plateaus visible?
far=[]
for s in rim['spires']+[{'id':p['id'],'x':p['x'],'z':p['z'],'spire_top_y':p['top']} for p in rim['plateaus']]:
    l={'x':s['x'],'z':s['z'],'top':s['spire_top_y']}
    if abs(l['x'])<B-2 and abs(l['z'])<B-2:
        far.append((s['id'],float(np.mean([los(x,z,l) for (x,z) in spots[:200]]))))
out['giants_seen_share']=far
# ---- sector identity: rock mesh mix per 45 deg sector
rocks=d['rocks']; sec={}
from collections import Counter
for p in rocks:
    a=(math.degrees(math.atan2(p['z'],p['x']))+360)%360; k=int(a//45)
    sec.setdefault(k,Counter())[p['mesh'].replace('dfb_rock_','').replace('_R1','')]+=1
out['sector_rock_mix']={str(k*45):{m:round(c/sum(v.values()),2) for m,c in v.most_common(3)} for k,v in sorted(sec.items())}
# ---- foot routes: distance from a line point to the nearest cover (cover_plan's own measure) and hop gaps at 20 m corridor
cov=np.array([(x,z) for x,z,h in d['coverobj']]); t=cKDTree(cov)
fr=[]; alld=[]; allg=[]
for b,ux,uz,ts in d['froutes']:
    pts=np.c_[ts*ux,ts*uz]; dist,_=t.query(pts); alld+=list(dist)
    idx=t.query_ball_point(pts,20.0); has=np.array([len(i)>0 for i in idx])
    edges=np.unique(np.r_[PAD,ts[has],ts[-1]]); g=np.diff(edges); g=g[g>2.01]; allg+=list(g)
    fr.append({'to':b,'nearest_cover_median_m':float(np.median(dist)),'nearest_cover_max_m':float(dist.max()),'gap20_max_m':float(g.max()) if len(g) else 0})
alld=np.array(alld); allg=np.array(allg)
out['foot_routes_v2']={'per_route':fr,'nearest_cover':{'median_m':float(np.median(alld)),'p90_m':float(np.percentile(alld,90)),'max_m':float(alld.max())},
  'hop_gaps_20m_corridor':{'n':int(len(allg)),'median_m':float(np.median(allg)),'p90_m':float(np.percentile(allg,90)),'max_m':float(allg.max()),'share_over_54m':float((allg>54).mean())}}
json.dump(out,open(OUTD+'/ring_part2.json','w'),indent=1,default=float)
o2={k:v for k,v in out.items() if k!='landmarks'}; print(json.dumps(o2,indent=None,default=float)[:6000]); print({k:v for k,v in out['landmarks'].items() if k!='list'})
