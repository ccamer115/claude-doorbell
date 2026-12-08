## EDGECAPS_V68 gap check: for each cylinder cap, the side clearance before (to the nearest side box, caps absent) and after (to boxes AND other
## caps, minus both radii). Flag when before >= 0.70 (a body passes) and after < 0.70 (it no longer does). Dump with caps, world frame.
## Fiction (a video game). Usage: python3 -I capgap.py <dump.json (anvil_dump.gd, caps on)>. Box shapes only: the merged arm's kit chunks are concave meshes it does not read, so run it on the box arm (the caps are the same in both arms).
import json, sys, numpy as np
D=json.load(open(sys.argv[1]))['shapes']; BODY=0.70
def xf(a): return np.array(a[:9]).reshape(3,3).T, np.array(a[9:12])
boxes=[]; caps=[]
for s in D:
    Bb,ob=xf(s['body_xf']); Bs,os_=xf(s['shape_xf']); B=Bb@Bs; o=Bb@os_+ob
    if 'EdgeCapV68' in s['node']:
        if s['type']=='cylinder':
            ax=B@np.array([0,1,0]); hh=s['height']/2; caps.append((o-ax*hh,o+ax*hh,s['radius'],s['node']))
        continue
    if s['type']=='box' and 'Ground' not in s['node']: boxes.append((s['node'],B,o,np.array(s['half'])))
P=np.array([b[2] for b in boxes]); RR=np.array([np.linalg.norm(b[3]) for b in boxes])
CP=np.array([(c[0]+c[1])/2 for c in caps])
def pbox(p,b):
    _,B,o,h=b; loc=B.T@(p-o); q=np.clip(loc,-h,h); return np.linalg.norm(B@(loc-q))
def segseg(a0,a1,b0,b1):   # both upright: horizontal distance if heights overlap
    if min(a1[1],b1[1]) < max(a0[1],b0[1]): return 9
    return np.hypot(a0[0]-b0[0], a0[2]-b0[2])
flag=[]
for ci,(p0,p1,r,nm) in enumerate(caps):
    o=(p0+p1)/2; lo=min(p0[1],p1[1]); hi=max(p0[1],p1[1])
    before=9; host=[]
    for k in np.where(np.linalg.norm(P-o,axis=1)<RR+2.0)[0]:
        _,Bk,ok,hk=boxes[k]; ext=np.abs(Bk)@hk
        if ok[1]+ext[1]<=lo+0.05 or ok[1]-ext[1]>=hi-0.05: continue
        d=min(pbox(p0+(p1-p0)*t,boxes[k]) for t in np.linspace(0,1,7))
        if d<=r+0.002: host.append(k); continue
        before=min(before,d)
    after=before-r
    for cj in np.where(np.linalg.norm(CP-o,axis=1)<2.0)[0]:
        if cj==ci: continue
        q0,q1,r2,_=caps[cj]; d=segseg(p0,p1,q0,q1)
        if d<=r+r2+0.002: continue   # caps on the same host corner
        after=min(after,d-r-r2)
    if before>=BODY and after<BODY: flag.append((round(before,3),round(after,3),nm))
print("caps", len(caps), "| gaps that passed a 0.70 m body before and not after:", len(flag))
from collections import Counter
print(Counter(round(f[1],2) for f in flag).most_common(6))
for f in flag[:8]: print(f)
