import sys, itertools, json; sys.path.insert(0,'/home/user/w/shell/pods')
from corner2 import *
def fc(sx, offs, y0,y1,z0,z1):
    hs=[]
    for i,off in offs: hs+= faces_cut(sx,(i,),off,y0,y1,z0,z1)[:1]
    return hs+[((0,-1,0),-y0),((0,1,0),y1),((0,0,-1),-z0),((0,0,1),z1)]
def named(sx):
    slab, A, B, slant = cuts(sx,3.53,0.28,3.7,4.5,7.3)
    face = fc(sx,((6091,0.06),(6092,0.06),(6093,0.08)),3.2,4.4,6.9,9.0)
    return {'slab':slab,'innerA':A,'innerB':B,'slant':slant,'face':face}
if __name__=='__main__':
    for sx,part in ((1,22),(-1,23)):
        N=named(sx); names=list(N)
        for r in range(1,len(names)+1):
            for sub in itertools.combinations(names,r):
                if 'slab' not in sub: continue
                cur=apply(part,[N[k] for k in sub]); h=sum(len(seg_hits(o,t,cur)) for o,t in LINES[part])
                if h==0:
                    v=sum(ConvexHull(q).volume for q in cur)
                    print(part, sub, 'pieces',len(cur),'volume %.2f'%v)
