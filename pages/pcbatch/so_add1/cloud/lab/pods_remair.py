import sys, json, numpy as np; sys.path.insert(0,'/home/user/w/shell/pods')
from final_cuts import *
from scipy import ndimage
def inside_pieces(g, pieces):
    m=np.zeros(len(g),bool)
    for q in pieces:
        eq=ConvexHull(q).equations; m|=((g@eq[:,:3].T+eq[:,3])<=1e-9).all(1)
    return m
def grow(allowed, seed):
    C=np.pad(np.cumsum(np.cumsum(np.cumsum(allowed.astype(np.int32),0),1),2),((1,0),(1,0),(1,0)))
    def full(b):
        (x0,y0,z0),(x1,y1,z1)=b
        if min(x0,y0,z0)<0 or x1>allowed.shape[0] or y1>allowed.shape[1] or z1>allowed.shape[2]: return False
        c=C[x1,y1,z1]-C[x0,y1,z1]-C[x1,y0,z1]-C[x1,y1,z0]+C[x0,y0,z1]+C[x0,y1,z0]+C[x1,y0,z0]-C[x0,y0,z0]
        return c==(x1-x0)*(y1-y0)*(z1-z0)
    b=[list(seed),list(np.array(seed)+1)]; grown=True
    while grown:
        grown=False
        for ax in range(3):
            for side in (0,1):
                nb=[b[0][:],b[1][:]]
                if side==0: nb[0][ax]-=1
                else: nb[1][ax]+=1
                if full(nb): b=nb; grown=True
    return b
if __name__=='__main__':
    sx,part=(1,22) if sys.argv[1]=='22' else (-1,23)
    N=named(sx); cur=apply(part,[N[k] for k in ('innerB','innerA','slab','face')])
    a=np.load('air%d.npz'%part); air=a['air']; inh=a['inh']; lo=a['lo']; V=float(a['V'])
    g=np.stack(np.meshgrid(*[lo[i]+V*(np.arange(air.shape[i])+0.5) for i in range(3)],indexing='ij'),-1).reshape(-1,3)
    ins=inside_pieces(g,cur).reshape(air.shape)
    rem=ins&air
    print('remaining pieces',len(cur),'remaining air in pieces %.2f m3 (part air %.2f)'%(rem.sum()*V**3, air.sum()*V**3))
    lab,n=ndimage.label(rem); sz=ndimage.sum(rem,lab,range(1,n+1))
    for k in np.argsort(-sz)[:6]:
        idx=np.argwhere(lab==k+1); w0=lo+V*idx.min(0); w1=lo+V*(idx.max(0)+1)
        print(' comp %.2f m3 bbox %s..%s'%(sz[k]*V**3,w0.round(2),w1.round(2)))
    allowed=air|~ins
    boxes=[]
    for it in range(8):
        dt=ndimage.distance_transform_edt(rem)
        s=np.unravel_index(dt.argmax(),dt.shape)
        if dt[s]<3: break
        b=grow(allowed,s); w0=lo+V*np.array(b[0]); w1=lo+V*np.array(b[1])
        got=rem[b[0][0]:b[1][0],b[0][1]:b[1][1],b[0][2]:b[1][2]].sum()*V**3
        print(' box %s..%s removes air %.2f m3'%(w0.round(2),w1.round(2),got)); boxes.append([w0.round(3).tolist(),w1.round(3).tolist(),round(got,2)])
        rem[b[0][0]:b[1][0],b[0][1]:b[1][1],b[0][2]:b[1][2]]=False
    json.dump(boxes,open('rembox%d.json'%part,'w'))
