import numpy as np, sys, itertools; sys.path.insert(0,'/home/user/w/shell/pods')
from corner import *
d=np.load('/home/user/w/shell/drawn_rampopen.npz'); T=d['tris']
REF=np.array([3.6,4.0,8.3])
def faces_cut(sx, ids, off, y0, y1, z0, z1):
    hs=[]
    for i in ids:
        tr=T[i].copy(); 
        if sx<0: tr[:,0]*=-1
        n=np.cross(tr[1]-tr[0],tr[2]-tr[0]); n/=np.linalg.norm(n); dd=n@tr[0]
        r=REF*np.array([sx,1,1])
        if n@r>dd: n=-n; dd=-dd
        hs.append((tuple(n),dd-off))
    hs+= [((0,-1,0),-y0),((0,1,0),y1),((0,0,-1),-z0),((0,0,1),z1)]
    return hs
if __name__=='__main__':
    for sx,part in ((1,22),(-1,23)):
        base=list(cuts(sx,3.53,0.28,3.7,4.5,7.3))
        res=[]
        for ids,off,y0,y1,z0,z1 in itertools.product(((6091,6092,6093),(6092,6093),(6091,6092,6093,6094)),(0.06,0.08),(3.2,3.5,3.7),(4.5,4.65),(6.9,7.3),(8.5,9.0)):
            c2=faces_cut(sx,ids,off,y0,y1,z0,z1)
            bad,vol=region_ok(part,c2)
            if bad: continue
            cur=apply(part,base+[c2]); h=[len(seg_hits(o,t,cur)) for o,t in LINES[part]]
            res.append((sum(h),len(cur),round(vol,3),ids,off,y0,y1,z0,z1))
        res.sort(key=lambda r:(r[0],r[1],-r[2])); print(part,len(res),res[:4])
