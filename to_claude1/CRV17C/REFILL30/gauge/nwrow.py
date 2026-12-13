# REFILL 30 row 2: NW mass row (-1500..-900, -1400..-850): connected rock groups (edge gap <= 10 m); longest straight run = group length along its
# main axis when the group is thin (width < 35% of length). PASS: >= 3 groups with pieces, no straight run > 80 m, the group centres not on one line (bend >= 20 m)
import json,math,sys,numpy as np
P=[p for p in json.load(open(sys.argv[1]))['pieces'] if -1500<p['x']<-900 and -1400<p['z']<-850 and p['role'] not in ('fin','texture')]
def corners(p):
    c,s=math.cos(p['yaw']),math.sin(p['yaw']); hx,hz=p['dim'][0]/2,p['dim'][2]/2
    return [(p['x']+u*c+v*s,p['z']-u*s+v*c) for u in (-hx,hx) for v in (-hz,hz)]
n=len(P); par=list(range(n))
def f(i):
    while par[i]!=i: par[i]=par[par[i]]; i=par[i]
    return i
for i in range(n):
    for j in range(i+1,n):
        if math.hypot(P[i]['x']-P[j]['x'],P[i]['z']-P[j]['z'])-0.5*math.hypot(P[i]['dim'][0],P[i]['dim'][2])-0.5*math.hypot(P[j]['dim'][0],P[j]['dim'][2])<=10: par[f(i)]=f(j)
G={}
for i in range(n): G.setdefault(f(i),[]).append(i)
worst=0; cents=[]
for g in G.values():
    pts=np.array([c for i in g for c in corners(P[i])]); m=pts.mean(0); u,s_,vt=np.linalg.svd(pts-m,full_matrices=False)
    pr=(pts-m)@vt.T; L=np.ptp(pr[:,0]); W=np.ptp(pr[:,1]); straight=L if W<0.35*L else 0
    worst=max(worst,straight); cents.append(m)
    print('  group %2d pieces  centre (%6.0f,%6.0f)  length %5.1f m  width %5.1f m  straight run %5.1f m'%(len(g),m[0],m[1],L,W,straight))
C=np.array(cents); bend=0
if len(C)>=3:
    a,b=C[np.argmin(C[:,0])],C[np.argmax(C[:,0])]; d=b-a; d/=np.linalg.norm(d); bend=max(abs((c-a)[0]*d[1]-(c-a)[1]*d[0]) for c in C)
ok=len(G)>=3 and worst<=80 and bend>=20
print('NWROW %s groups %d  longest straight run %.1f m (<= 80)  bend %.1f m off the end-to-end line (>= 20)'%('PASS' if ok else 'FAIL',len(G),worst,bend))
