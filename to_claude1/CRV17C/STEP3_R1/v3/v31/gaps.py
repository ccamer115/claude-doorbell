import json,sys,math,numpy as np
from scipy.spatial import cKDTree
R=json.load(open('routes_r1v31.json')); F=json.load(open(sys.argv[1]))
props=json.load(open('/root/a3/k2/data/v68/ridgefix/props.json'))['props']
mv={m['i']:m for m in json.load(open(sys.argv[2]))['moves']}
ex=[]
for i,p in enumerate(props):
    if p.get('nav') and p['dim'][1]>=1.0:
        q=mv.get(i,p); ex.append((q['x'],q['z']))
ex+= [(q['x'],q['z']) for q in F['props']]
CT=cKDTree(np.array(ex))
veh=np.vstack([np.array([(p[0],p[1]) for p in r['polyline_xzy']]) for r in R['routes'] if r['mode']!='foot']); VT=cKDTree(veh)
def samp(poly,step=2.0):
    P=np.array([(p[0],p[1]) for p in poly]);L=np.hypot(*np.diff(P,axis=0).T);cum=np.r_[0,np.cumsum(L)];t=np.arange(0,cum[-1]+1e-6,step)
    return t,np.c_[np.interp(t,cum,P[:,0]),np.interp(t,cum,P[:,1])]
B=[(math.sin(math.radians(22.5*k)),-math.cos(math.radians(22.5*k))) for k in range(16)]
def bd(x,z): return min(math.hypot(x-max(160,min(475,x*u+z*w))*u,z-max(160,min(475,x*u+z*w))*w) for u,w in B)
for r in R['routes']:
    if r['mode']!='foot': continue
    t,pts=samp(r['polyline_xzy']); has=np.array([len(i)>0 for i in CT.query_ball_point(pts,20.0)])
    idx=np.nonzero(has)[0]; e=np.r_[0,t[has],t[-1]]
    for a,b in zip(e,e[1:]):
        if b-a>54:
            k=int(np.searchsorted(t,(a+b)/2)); x,z=pts[k]
            print(r['id'],round(b-a),'mid',round(x),round(z),'r',round(math.hypot(x,z)),'lane_d',round(VT.query((x,z))[0]),'beetle_d',round(bd(x,z)))
