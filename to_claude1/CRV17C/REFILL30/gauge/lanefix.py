# drop texture/fin pieces whose footprint comes within KEEP m of any R1 vehicle lane centre line (lanes3 rule: 2 x nearest >= 28 m)
import json,math,sys,numpy as np
from scipy.spatial import cKDTree
R1=json.load(open(sys.argv[1])); D=json.load(open(sys.argv[2])); KEEP=float(sys.argv[4]) if len(sys.argv)>4 else 20.0
dl=[]
for r in R1['routes']:
    if r['mode']!='vehicle': continue
    pl=[(p[0],p[1]) for p in r['polyline_xzy']]
    for a,b in zip(pl[:-1],pl[1:]):
        for t in np.linspace(0,1,5): dl.append((a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,r['id']))
T=cKDTree([d[:2] for d in dl])
def corners(p):
    dx,dy,dz=p['dim']; c,s=math.cos(p['yaw']),math.sin(p['yaw'])
    for kx in np.linspace(-dx/2,dx/2,5):
        for kz in (-dz/2,dz/2): yield (p['x']+kx*c+kz*s,p['z']-kx*s+kz*c)
out=[];dropped=[]
for p in D['pieces']:
    d,i=T.query(list(corners(p))); m=float(np.min(d))
    if m<KEEP and p['role'] in ('texture','fin'): dropped.append((p['role'],p['x'],p['z'],round(m,1),dl[i[int(np.argmin(d))]][2])); continue
    if m<14: print('  NOTE non-texture piece within 14 m:',p['role'],p['x'],p['z'],round(m,1))
    out.append(p)
for i,q in enumerate(out): q['id']='RS%04d'%i
D['pieces']=out
with open(sys.argv[3],'w') as f:
    f.write('{"_comment": %s,\n "pieces": [\n'%json.dumps(D['_comment'])); f.write(',\n'.join('  '+json.dumps(p,separators=(',',':')) for p in out)); f.write('\n ]\n}\n')
print('LANEFIX dropped %d texture/fin pieces within %.0f m of a vehicle lane:'%(len(dropped),KEEP)); [print('  ',d) for d in dropped]
