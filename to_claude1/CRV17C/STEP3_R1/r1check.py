"""Step 3 (refill 16): F2 and F4 measured on the REAL R1 v2 routes instead of straight cover_plan spokes. Analysis only."""
import json, pickle, math, sys
import numpy as np
from scipy.spatial import cKDTree
R=json.load(open('/mnt/project-files/CRV17C/R1/routes.json'))['routes']
def samp(poly, step=2.0):
    P=np.array([(p[0],p[1]) for p in poly],float); seg=np.diff(P,axis=0); L=np.hypot(*seg.T); cum=np.r_[0,np.cumsum(L)]
    t=np.arange(0,cum[-1],step); x=np.interp(t,cum,P[:,0]); z=np.interp(t,cum,P[:,1]); return t,np.c_[x,z]
def variant(name, pkl, add=None):
    d=pickle.load(open(pkl,'rb')); cov=[(x,z,h) for x,z,h in d['coverobj']]; rocks=[(p['x'],p['z'],max(p['dim'][0],p['dim'][2])/2) for p in d['rocks']]
    if add:
        for p in add: cov.append((p['x'],p['z'],p['dim'][1])); rocks.append((p['x'],p['z'],max(p['dim'][0],p['dim'][2])/2))
    C=cKDTree(np.array([(a,b) for a,b,_ in cov])); RK=np.array(rocks); RT=cKDTree(RK[:,:2])
    gaps=[]; per={}; lane_hits=0; lane_hit_routes={}; foot_hits=0
    for r in R:
        t,pts=samp(r['polyline_xzy'])
        if r['mode']=='foot':
            has=np.array([len(i)>0 for i in C.query_ball_point(pts,20.0)])
            e=np.unique(np.r_[0,t[has],t[-1]]); g=np.diff(e); g=g[g>2.01]; gaps+=list(g)
            per[r['id']]=round(float(g.max()) if len(g) else 0,0)
            # rock body touching the 6 m foot strip
            idx=set(sum(RT.query_ball_point(pts,3.0+8.0),[]))
            foot_hits+=sum(1 for i in idx if np.min(np.hypot(*(pts-RK[i,:2]).T))<3.0+RK[i,2])
        else:
            idx=set(sum(RT.query_ball_point(pts,14.0+15.0),[]))
            n=sum(1 for i in idx if np.min(np.hypot(*(pts-RK[i,:2]).T))<14.0+RK[i,2]); lane_hits+=n
            if n: lane_hit_routes[r['id']]=n
    g=np.array(gaps)
    return {'variant':name,'foot_hops_n':len(g),'share_over_54m':round(float((g>54).mean()),3),'p90_m':round(float(np.percentile(g,90)),1),'max_m':round(float(g.max()),1),
            'worst_foot_routes':sorted(per.items(),key=lambda kv:-kv[1])[:5],
            'rocks_in_28m_vehicle_corridors':lane_hits,'by_route':lane_hit_routes,'rocks_on_6m_foot_strips':foot_hits}
f4=json.load(open('f4_props_add.json'))['props']
out=[variant('today','/tmp/t1/today/ring.pkl'),variant('F2 v2 (delivered)','/tmp/t1/fin/ring.pkl'),
     variant('F4 v1 on today','/tmp/t1/today/ring.pkl',f4),variant('F2 v2 + F4 v1','/tmp/t1/fin/ring.pkl',f4)]
json.dump(out,open('r1check.json','w'),indent=1)
for o in out: print(json.dumps(o))
