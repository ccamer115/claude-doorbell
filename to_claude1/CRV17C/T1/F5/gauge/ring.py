import json, math, sys, pickle
import numpy as np
from scipy import ndimage as ndi
from scipy.spatial import cKDTree
from skimage.graph import MCP_Geometric
from collections import Counter
import os
D=os.environ.get('RING_TREE','/root/m7/t7').rstrip('/')+'/data/'
OUTD=os.environ.get('RING_OUT','/tmp/p2').rstrip('/')
OUT1=OUTD+'/ring_part1.json'; PKL=OUTD+'/ring.pkl'
RF=D+'v68/ridgefix/'
R=2000.0; PAD=300.0; B=2600.0
# heights (Rim v4 57fd7601; ridgefix inside the ring: runway <=0.83 m, smoothing <=1.5 m)
raw=np.fromfile(os.environ.get('RING_HEIGHT','/tmp/p2/h/height_2m.r16'),dtype='<u2').reshape(6001,6001)
c0=int((-B+6000)/2); c1=int((B+6000)/2)+1
H2=(raw[c0:c1,c0:c1].astype(np.float32)*0.005-50.0)      # 2 m grid, row=z, col=x, origin -B
n2=H2.shape[0]; xs2=-B+2*np.arange(n2)
def h_at(x,z):
    c=np.clip(((np.asarray(x)+B)/2).round().astype(int),0,n2-1); r=np.clip(((np.asarray(z)+B)/2).round().astype(int),0,n2-1); return H2[r,c]
X2,Z2=np.meshgrid(xs2,xs2); RR2=np.hypot(X2,Z2)
ring2=(RR2<=R)&(RR2>PAD)
# slope (deg) at 2 m, steeper triangle approx via gradient
gz,gx=np.gradient(H2,2.0); slope2=np.degrees(np.arctan(np.hypot(gx,gz)))
props=json.load(open(os.environ.get('RING_PROPS',RF+'props.json')))['props']
cp=json.load(open(RF+'cover_plan.json'))
dm=json.load(open(RF+'desert_map.json'))
pois=dm['pois']
# obstacle raster at 2 m: top height above ground; footprints as rotated rects
top2=np.zeros_like(H2); occ2=np.zeros(H2.shape,bool)
def stamp(x,z,dx,dz,yaw,h,arr_top,arr_occ):
    rad=0.5*math.hypot(dx,dz)
    if abs(x)>B+rad or abs(z)>B+rad: return
    ca=int((x-rad+B)/2); cb=int((x+rad+B)/2)+1; ra=int((z-rad+B)/2); rb=int((z+rad+B)/2)+1
    ca,ra=max(ca,0),max(ra,0); cb,rb=min(cb,n2-1),min(rb,n2-1)
    if cb<ca or rb<ra: return
    cs=np.arange(ca,cb+1); rs=np.arange(ra,rb+1); XX,ZZ=np.meshgrid(-B+2*cs-x,-B+2*rs-z)
    c,s=math.cos(yaw),math.sin(yaw); u=XX*c-ZZ*s; v=XX*s+ZZ*c
    m=(np.abs(u)<=max(dx/2,1.0))&(np.abs(v)<=max(dz/2,1.0))
    sub=arr_top[ra:rb+1,ca:cb+1]; sub[m]=np.maximum(sub[m],h); arr_occ[ra:rb+1,ca:cb+1]|=m
rocks=[]
for p in props:
    if not p.get('nav'): continue
    dx,dy,dz=p['dim']; stamp(p['x'],p['z'],dx,dz,p['yaw'],dy,top2,occ2)
    if p['kind'] in ('cover_boulder','talus','rock','fallen_block') and math.hypot(p['x'],p['z'])<=B: rocks.append(p)
# fortress: walls/buildings as one pad obstacle is wrong for sightlines; leave inside PAD out of the ring stats
pick=lambda a: a[ring2]
out={}
out['inputs']={'height':'Rim v4 57fd7601 (live ridgefix 5e9edd82 differs inside the ring by <=1.5 m smoothing and the SW runway earthwork <=0.83 m; ridge roads are outside 2.8 km)',
  'props':'data/v68/ridgefix/props.json','cover_plan':'data/v68/ridgefix/cover_plan.json','ring':'300 m < r <= 2000 m around Anvil (inside 300 m = the fortress pad)'}
# ---- slope classes
s=pick(slope2)
out['slope_share']={k:float(((s>=a)&(s<b)).mean()) for k,(a,b) in {'flat<5':(0,5),'5-15':(5,15),'15-22':(15,22),'22-28 (light veh only)':(22,28),'28-38 (foot only)':(28,38),'>=38 (nobody)':(38,91)}.items()}
# ---- 4 m grids for lanes
H4=H2[::2,::2]; sl4=slope2[::2,::2]; occ4=ndi.maximum_filter(occ2,size=2)[::2,::2]; n4=H4.shape[0]
X4,Z4=np.meshgrid(-B+4*np.arange(n4),-B+4*np.arange(n4)); RR4=np.hypot(X4,Z4)
cls={'wraith':(22.0,4.5),'ghost':(28.0,2.2)}
lanes={}
for cname,(smax,rad) in cls.items():
    free=(sl4<smax)&~occ4
    edt=ndi.distance_transform_edt(free)*4.0
    ok=free&(edt>=rad)
    cost=np.where(ok,1.0+sl4/smax*2,np.inf)
    # sources: pad edge cells around Anvil (r 300-320); targets: ring edge every 22.5 deg
    starts=[tuple(p) for p in np.argwhere(ok&(RR4>300)&(RR4<320))]
    tg=[]
    for a in np.arange(0,360,22.5):
        x=1990*math.cos(math.radians(a)); z=1990*math.sin(math.radians(a))
        r=int((z+B)/4); c=int((x+B)/4)
        rr,cc=np.nonzero(ok[r-10:r+11,c-10:c+11])
        if len(rr): k=np.argmin((rr-10)**2+(cc-10)**2); tg.append((a,(r-10+rr[k],c-10+cc[k])))
    mcp=MCP_Geometric(cost); cum,_=mcp.find_costs(starts)
    paths=[]
    for a,t in tg:
        if not np.isfinite(cum[t]): continue
        pth=np.array(mcp.traceback(t)); paths.append((a,pth))
    # distinct corridors: merge paths that share > 50 % of cells beyond 600 m (dilate 30 m)
    corr=[]
    for a,pth in paths:
        rr=RR4[pth[:,0],pth[:,1]]; outer=pth[rr>600]
        m=np.zeros_like(ok); m[outer[:,0],outer[:,1]]=True; m=ndi.binary_dilation(m,iterations=8)
        merged=False
        for cc_ in corr:
            if (cc_['mask'][outer[:,0],outer[:,1]]).mean()>0.5: cc_['bearings'].append(a); merged=True; break
        if not merged: corr.append({'mask':m,'bearings':[a],'path':pth})
    res=[]
    for cc_ in corr:
        pth=cc_['path']; rr=RR4[pth[:,0],pth[:,1]]; inner=(rr>400)&(rr<1900)
        w=2*edt[pth[:,0],pth[:,1]]; wi=w[inner] if inner.any() else w
        L=float(np.sum(np.hypot(*np.diff(pth,axis=0).T))*4)
        hp=H4[pth[:,0],pth[:,1]]; dh=float(np.abs(np.diff(hp)).sum())
        res.append({'bearings_deg':cc_['bearings'],'len_m':L,'straight_m':1690.0,'width_median_m':float(np.median(wi)),'width_p10_m':float(np.percentile(wi,10)),'width_min_m':float(wi.min()),
                    'abs_dh_per_100m':dh/L*100,'path':pth})
    lanes[cname]={'open_share_of_ring':float(ok[(RR4>PAD)&(RR4<=R)].mean()),'targets':len(tg),'reached':len(paths),'corridors':res}
out['lanes']=lanes
# lane mask (wraith corridors) for rock affinity
lanemask4=np.zeros((n4,n4),bool)
for c in lanes['wraith']['corridors']:
    p=c['path']; lanemask4[p[:,0],p[:,1]]=True
dl4=ndi.distance_transform_edt(~lanemask4)*4
# ---- planned foot routes (cover_plan straight POI lines), clipped to the ring
def pois_xy(n):
    if n in pois: return pois[n]['x'],pois[n]['z']
froutes=[]
for a,b in cp['routes']:
    if a!='firebase_anvil': continue
    bx,bz=pois_xy(b); L=math.hypot(bx,bz); ux,uz=bx/L,bz/L
    ts=np.arange(PAD,min(R,L),2.0); froutes.append((b,ux,uz,ts))
coverobj=[(p['x'],p['z'],p['dim'][1]) for p in props if p.get('nav') and p['dim'][1]>=1.0 and math.hypot(p['x'],p['z'])<R+60]
CP=np.array([(x,z) for x,z,h in coverobj]); CH=np.array([h for x,z,h in coverobj]); ct=cKDTree(CP)
SPR,AI,RUN=9.0,7.0,4.5
fr=[]
allgaps=[]
for b,ux,uz,ts in froutes:
    # cover point = obstacle >=1.0 m within 8 m of the line; terrain cover = a 2-m-or-more crest within 8 m that hides a standing soldier? (objects only, marked)
    pts=np.c_[ts*ux,ts*uz]
    idx=ct.query_ball_point(pts,8.0)
    has=np.array([len(i)>0 for i in idx])
    # gaps: runs of no-cover along t
    t_cov=ts[has]
    edges=np.r_[PAD,t_cov,ts[-1]]
    gaps=np.diff(np.unique(edges)); gaps=gaps[gaps>2.01]
    # clear strip width: perpendicular distance to nearest obstacle footprint (2 m raster) each side, max 40
    wl=[]
    for t in ts[::10]:
        x,z=t*ux,t*uz; w=0
        for side in (1,-1):
            d=0
            while d<40:
                d+=2; xx,zz=x-side*uz*d,z+side*ux*d
                r=int(round((zz+B)/2)); c=int(round((xx+B)/2))
                if occ2[r,c] or slope2[r,c]>=38: break
            w+=d
        wl.append(w)
    hp=h_at(pts[:,0],pts[:,1]); dh=np.abs(np.diff(hp[::50])).sum()/(ts[-1]-ts[0])*100 if len(ts)>50 else None
    sl=slope2[((pts[:,1]+B)/2).round().astype(int),((pts[:,0]+B)/2).round().astype(int)]
    fr.append({'to':b,'len_in_ring_m':float(ts[-1]-PAD),'gap_median_m':float(np.median(gaps)) if len(gaps) else 0,'gap_p90_m':float(np.percentile(gaps,90)) if len(gaps) else 0,'gap_max_m':float(gaps.max()) if len(gaps) else 0,
       'max_exposed_s_sprint':float(gaps.max()/SPR) if len(gaps) else 0,'clear_strip_median_m':float(np.median(wl)),'clear_strip_p10_m':float(np.percentile(wl,10)),
       'abs_dh_per_100m':float(dh) if dh is not None else None,'slope_p90':float(np.percentile(sl,90)),'cover_share_of_line':float(has.mean())})
    allgaps+=list(gaps)
allgaps=np.array(allgaps)
out['foot_routes']=fr
out['foot_gaps_all']={'n':int(len(allgaps)),'median_m':float(np.median(allgaps)),'p90_m':float(np.percentile(allgaps,90)),'max_m':float(allgaps.max()),
   'share_over_54m(6 s sprint)':float((allgaps>54).mean()),'sprint_mps':SPR,'ai_mps':AI,'run_mps':RUN}
# ---- cover heights
rr=[p for p in rocks if PAD<math.hypot(p['x'],p['z'])<=R]
hh=np.array([p['dim'][1] for p in rr])
out['rocks']={'n_in_ring':len(rr),'per_km2':len(rr)/(math.pi*(R**2-PAD**2)/1e6),
  'height_classes':{k:int(((hh>=a)&(hh<b)).sum()) for k,(a,b) in {'<1.0 (no cover)':(0,1.0),'1.0-1.6 crouch':(1.0,1.6),'1.6-2.2 stand':(1.6,2.2),'2.2-4 boulder':(2.2,4.0),'>=4 big':(4,999)}.items()},
  'meshes':Counter(p['mesh'] for p in rr).most_common(),'yaw_unique':len(set(round(p['yaw'],3) for p in rr)),
  'dims_unique':len(set(tuple(p['dim']) for p in rr))}
P=np.array([(p['x'],p['z']) for p in rr]); t=cKDTree(P); dnn,_=t.query(P,k=2); dnn=dnn[:,1]
area=math.pi*(R**2-PAD**2); dens=len(P)/area; CE=dnn.mean()/(0.5/math.sqrt(dens))
par=list(range(len(P)))
def fd(a):
    while par[a]!=a: par[a]=par[par[a]]; a=par[a]
    return a
for a,b2 in t.query_pairs(12.0): par[fd(a)]=fd(b2)
cs=np.array(list(Counter(fd(i) for i in range(len(P))).values()))
out['rocks'].update({'nn_median_m':float(np.median(dnn)),'clark_evans_R':float(CE),'clumps_12m':{'count':int(len(cs)),'loner_share_of_groups':float((cs==1).mean()),'median_size':float(np.median(cs)),'p90':float(np.percentile(cs,90)),'max':int(cs.max())}})
# lane affinity vs wraith corridors (50 m band)
ci=((P[:,1]+B)/4).astype(int); cj=((P[:,0]+B)/4).astype(int)
ringcells=(RR4>PAD)&(RR4<=R)
for band in (25,50):
    sr=float((dl4[ci,cj]<band).mean()); sa=float((dl4[ringcells]<band).mean())
    out['rocks'][f'lane_affinity_{band}m']={'rocks_share':sr,'land_share':sa,'ratio':sr/sa if sa else None}
# foot-line affinity
fl=np.zeros((n4,n4),bool)
for b,ux,uz,ts in froutes:
    fl[((ts*uz+B)/4).astype(int),((ts*ux+B)/4).astype(int)]=True
dfl=ndi.distance_transform_edt(~fl)*4
for band in (10,30):
    sr=float((dfl[ci,cj]<band).mean()); sa=float((dfl[ringcells]<band).mean())
    out['rocks'][f'footline_affinity_{band}m']={'rocks_share':sr,'land_share':sa,'ratio':sr/sa if sa else None}
# ---- open vs cluttered: 64 m blocks with >=3 cover objects (>=1 m) = cluttered
bs=64; nb=int(2*R/bs)
g=np.zeros((nb,nb)); 
for x,z,h in coverobj:
    i,j=int((z+R)//bs),int((x+R)//bs)
    if 0<=i<nb and 0<=j<nb: g[i,j]+=1
bc=(np.arange(nb)+0.5)*bs-R; BX,BZ=np.meshgrid(bc,bc); br=np.hypot(BX,BZ); inr=(br>PAD)&(br<=R)
out['clutter']={'block_m':bs,'open_share(<3 cover objects)':float((g[inr]<3).mean()),'empty_share(0)':float((g[inr]==0).mean()),'dense_share(>=10)':float((g[inr]>=10).mean())}
d2obj=ndi.distance_transform_edt(~occ2)*2
out['clutter']['share_of_ground_>25m_from_any_obstacle']=float(pick(d2obj>25).mean())
# ---- relief per 100 m in the rough: |dh| over 100 m baselines
dh100=np.abs(H2[:,50:]-H2[:,:-50]); dz100=np.abs(H2[50:,:]-H2[:-50,:])
m=ring2[:,50:]; m2=ring2[50:,:]
allr=np.r_[dh100[m],dz100[m2]]
out['relief_per_100m_rough']={'median':float(np.median(allr)),'p75':float(np.percentile(allr,75)),'p90':float(np.percentile(allr,90))}
# local relief 200 m window (hills 5-12 m?)
mx=ndi.maximum_filter(H2,size=101); mn=ndi.minimum_filter(H2,size=101)
lr=pick(mx-mn); out['local_relief_200m']={'median':float(np.median(lr)),'p90':float(np.percentile(lr,90)),'share_ge_5m':float((lr>=5).mean()),'share_ge_12m':float((lr>=12).mean())}
# ---- layers (MAPSTUDY3 summary s.1/s.5): ground with a terrain second level within 30 m = >= 3 m relief and a >= 27 deg face within +-30 m
k30=31   # 31 cells x 2 m = +-30 m
mx30=ndi.maximum_filter(H2,size=k30); mn30=ndi.minimum_filter(H2,size=k30); st30=ndi.maximum_filter(slope2,size=k30)
lay_t=((mx30-mn30)>=3.0)&(st30>=27.0)
# standable prop masses (outcrops, cliff pieces, hulks, huts, wrecks): nav prop >= 4 m tall with both footprint sides >= 6 m
mass2=np.zeros_like(H2); mocc=np.zeros(H2.shape,bool)
for p in props:
    if p.get('nav') and p['dim'][1]>=4.0 and min(p['dim'][0],p['dim'][2])>=6.0: stamp(p['x'],p['z'],p['dim'][0],p['dim'][2],p['yaw'],p['dim'][1],mass2,mocc)
lay_p=ndi.maximum_filter(mocc.astype(np.uint8),size=k30)>0
lay=lay_t|lay_p
# prop masses that can be stood on count too: a nav prop footprint >= 3 m tall with any 1-1.6 m step within 30 m is out of scope here (terrain only)
out['layers']={'rule':'terrain (>=3 m relief and a >=27 deg face) OR a standable prop mass, within +-30 m; ring 300-2000 m','second_level_share':float(lay[ring2].mean()),'terrain_only':float(lay_t[ring2].mean()),'prop_mass_only':float(lay_p[ring2].mean()),'prop_mass_rule':'nav prop >= 4 m tall, both footprint sides >= 6 m, within +-30 m'}
# MAPSTUDY3 synthesis sectors by bearing (0 = east, 90 = south): A 225-315 vehicle, B 315-30, C 30-80, D 80-140, E 140-225
BRG=(np.degrees(np.arctan2(Z2,X2))+360)%360
SECT={'A_vehicle_N':(225,315),'B_neck_NE':(315,30),'C_canyon_SE':(30,80),'D_mass_S':(80,140),'E_wreck_W':(140,225)}
bs={}
for kname,(a0,a1) in SECT.items():
    m=((BRG>=a0)&(BRG<a1)) if a1>a0 else ((BRG>=a0)|(BRG<a1))
    m=m&ring2; bs[kname]=float(lay[m].mean())
out['layers']['by_sector']=bs
pickle.dump({'out':out,'H2':H2,'top2':top2,'occ2':occ2,'slope2':slope2,'lanes':lanes,'froutes':froutes,'rocks':rr,'coverobj':coverobj},open(PKL,'wb'))
def clean(o):
    if isinstance(o,dict): return {k:clean(v) for k,v in o.items() if k not in('path','mask')}
    if isinstance(o,list): return [clean(v) for v in o]
    if isinstance(o,(np.floating,)): return float(o)
    if isinstance(o,(np.integer,)): return int(o)
    return o
json.dump(clean(out),open(OUT1,'w'),indent=1)
print(json.dumps(clean(out),indent=1)[:9000])
