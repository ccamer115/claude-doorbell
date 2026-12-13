"""Step 3 (refill 16): F2 and F4 measured on the REAL R1 v2 routes instead of straight cover_plan spokes. Analysis only."""
import json, pickle, math, sys
import numpy as np
from scipy.spatial import cKDTree
R=json.load(open('routes_r1v32.json'))['routes']
B=[(math.sin(math.radians(22.5*k)),-math.cos(math.radians(22.5*k))) for k in range(16)]
def bd(x,z): return min(math.hypot(x-max(160,min(475,x*u+z*w))*u,z-max(160,min(475,x*u+z*w))*w) for u,w in B)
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
    beetle_hits=sum(1 for x,z,rr in rocks if bd(x,z)<24.0+rr)
    return {'variant':name,'foot_hops_n':len(g),'share_over_54m':round(float((g>54).mean()),3),'p90_m':round(float(np.percentile(g,90)),1),'max_m':round(float(g.max()),1),
            'worst_foot_routes':sorted(per.items(),key=lambda kv:-kv[1])[:5],
            'rocks_in_28m_vehicle_corridors':lane_hits,'by_route':lane_hit_routes,'rocks_on_6m_foot_strips':foot_hits,'rocks_within_24m_of_beetle_lines':beetle_hits}
PCS=[{'x':q['x'],'z':q['z'],'dim':q['dim']} for q in json.load(open('../v31/pieces_d3.json'))['pieces']]
f4a=json.load(open('f4v2_on_moves_r1v32d3_nospokes.json'))['props']; f4b=json.load(open('f4v2_on_moves_r1v32d3_nospokes.json'))['props']
out=[variant('today','/tmp/t1/today/ring.pkl'),variant('today + ringshape d3','/tmp/t1/today/ring.pkl',PCS),
     variant('F2 v3 + d3','moves_r1v32d3_nospokes.pkl',PCS),variant('F2 v3 nospokes + d3','moves_r1v32d3_nospokes.pkl',PCS),
     variant('F2 v3 + d3 + F4 v2','moves_r1v32d3_nospokes.pkl',PCS+f4a),variant('F2 v3 nospokes + d3 + F4 v2','moves_r1v32d3_nospokes.pkl',PCS+f4b)]
json.dump(out,open('r1check_v32_d3.json','w'),indent=1)
for o in out: print(json.dumps(o))
