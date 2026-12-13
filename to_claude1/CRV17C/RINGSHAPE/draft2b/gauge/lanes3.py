# every R1 vehicle lane keeps >= 28 m between ringshape pieces (footprints as turned rectangles), and the built pinch widths
import json, math, sys
import numpy as np
from scipy.spatial import cKDTree
R1=json.load(open(sys.argv[1])); pc=json.load(open(sys.argv[2]))['pieces']
def corners(p):
    dx,dy,dz=p['dim']; c,s=math.cos(p['yaw']),math.sin(p['yaw'])
    for kx in np.linspace(-dx/2,dx/2,5):
        for kz in (-dz/2,dz/2): yield (p['x']+kx*c+kz*s,p['z']-kx*s+kz*c)
pts=[q for p in pc if p['dy']==0 for q in corners(p)]; T=cKDTree(pts)
worst=1e9; bad=[]
for r in R1['routes']:
    if r['mode']!='vehicle': continue
    pl=[(p[0],p[1]) for p in r['polyline_xzy']]; dl=[]
    for a,b in zip(pl[:-1],pl[1:]):
        for t in np.linspace(0,1,5): dl.append((a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t))
    dd,_=T.query(dl); m=float(dd.min()); worst=min(worst,m)
    if 2*m<28: bad.append((r['id'],round(2*m,1)))
print('LANES vehicle routes %d: narrowest clear width from ringshape pieces (2 x nearest footprint) %.1f m; under 28 m: %s' % (sum(1 for r in R1['routes'] if r['mode']=='vehicle'),2*worst,bad or 'none'))
# path rules on the R1 routes (ruling 20:01Z): each vehicle route bends (>= 1.15 x straight) and the two lanes of a pair reach Anvil >= 300 m apart
byp={}
for r in R1['routes']:
    if r['mode']=='vehicle': byp.setdefault(r['id'].split('-')[0],[]).append(r)
bent=sum(1 for r in R1['routes'] if r['mode']=='vehicle' and r['ratio']>=1.15)
pairs=[]
for k,v in byp.items():
    if len(v)==2:
        a=min(v[0]['polyline_xzy'],key=lambda p:math.hypot(p[0],p[1])); b=min(v[1]['polyline_xzy'],key=lambda p:math.hypot(p[0],p[1])); pairs.append((k,round(math.hypot(a[0]-b[0],a[1]-b[1]))))
print('R1 PATHS vehicle routes bent (>= 1.15 x straight): %d of %d; pair Anvil arrivals apart: %s (want >= 300)' % (bent,sum(1 for r in R1['routes'] if r['mode']=='vehicle'),pairs))
