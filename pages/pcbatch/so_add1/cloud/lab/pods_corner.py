import sys, itertools, numpy as np; sys.path.insert(0,'/home/user/w/shell/pods')
from halfcut import *
LINES = {22: [((15, 5, 29.981), (0.0, 3.709, 1.5)), ((15, 5, 29.981), (1.0, 3.541, 3.0))],
         23: [((-15, 5, 29.981), (0.0, 3.709, 1.5)), ((-15, 5, 29.981), (-1.0, 3.541, 3.0))]}
def cuts(sx, x0, k, y0, y1, zmin):
    slab=[((-sx,0,0),-3.75),((0,-1,0),-5.75),((0,1,0),7.10),((0,0,-1),0.6),((0,0,1),9.9)]
    innerA=[((sx,0,0),3.55),((0,1,0),4.6),((0,0,-1),-7.6)]
    innerB=[((sx,0,0),3.75),((0,1,0),4.65),((0,0,-1),-8.3)]
    slant=[((sx,0,-k),x0-7.6*k),((0,-1,0),-y0),((0,1,0),y1),((0,0,-1),-zmin),((0,0,1),8.4)]
    return slab, innerA, innerB, slant
def apply(part, cl):
    cur=[np.array(col['parts'][part])]
    for c in cl:
        nxt=[]
        for q in cur:
            r=minus(q,c); nxt+= [q] if r is None else r
        cur=nxt
    return cur
if __name__=='__main__':
    for sx,part in ((1,22),(-1,23)):
        res=[]
        for x0,k,y0,y1,zmin in itertools.product((3.50,3.53,3.56),(0.25,0.28),(3.7,3.8,3.9),(4.3,4.5),(7.3,7.5)):
            cl=cuts(sx,x0,k,y0,y1,zmin); bad,vol=region_ok(part,cl[3])
            if bad: continue
            cur=apply(part,cl); h=[len(seg_hits(o,t,cur)) for o,t in LINES[part]]
            res.append((sum(h),round(vol,3),x0,k,y0,y1,zmin,len(cur)))
        res.sort(key=lambda r:(r[0],-r[1])); print(part, len(res), res[:4])
