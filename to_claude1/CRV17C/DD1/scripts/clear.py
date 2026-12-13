import json, numpy as np, sys
from scipy.spatial import ConvexHull, Delaunay
def load(f):
    d=json.load(open(f)); return [np.array(p) for p in d['parts']], d
def rot(roll_deg, pitch_deg=0):
    r=np.radians(roll_deg); p=np.radians(pitch_deg)
    Rz=np.array([[np.cos(r),-np.sin(r),0],[np.sin(r),np.cos(r),0],[0,0,1]])  # roll about Z (front axis)
    Rx=np.array([[1,0,0],[0,np.cos(p),-np.sin(p)],[0,np.sin(p),np.cos(p)]])
    return Rx@Rz
def underside(parts, R, cell=0.5):
    P=[p@R.T for p in parts]; allp=np.vstack(P); ymin=allp[:,1].min()
    P=[p-np.array([0,ymin,0]) for p in P]; allp=np.vstack(P)
    xs=np.arange(allp[:,0].min(),allp[:,0].max(),cell); zs=np.arange(allp[:,2].min(),allp[:,2].max(),cell)
    X,Z=np.meshgrid(xs,zs); low=np.full(X.shape,np.inf)
    for p in P:
        h=ConvexHull(p); tri=Delaunay(p)
        # vertical ray: sample y finely within part bbox
        lo,hi=p.min(0),p.max(0)
        m=(X>=lo[0])&(X<=hi[0])&(Z>=lo[2])&(Z<=hi[2])
        if not m.any(): continue
        ys=np.arange(lo[1],hi[1]+0.1,0.1)
        idx=np.argwhere(m)
        for (i,j) in idx:
            q=np.stack([np.full(ys.shape,X[i,j]),ys,np.full(ys.shape,Z[i,j])],1)
            ins=tri.find_simplex(q)>=0
            if ins.any(): low[i,j]=min(low[i,j],ys[ins][0])
    return X,Z,low,allp
f=sys.argv[1]
parts,d=load(f); print(f, 'parts',len(parts),'dims',d['dimensions'])
for roll in [0,15,25]:
    X,Z,low,allp=underside(parts,rot(roll))
    cov=np.isfinite(low); a=0.25
    stand=(low>=2.0)&cov; crouch=(low>=1.25)&(low<2.0)&cov; ground=(low<0.3)&cov
    # longest straight walk-under run along x (cells contiguous with low>=2.0)
    best=0
    for row in stand:
        run=0
        for v in row: run=run+1 if v else 0; best=max(best,run)
    bestz=0
    for col in stand.T:
        run=0
        for v in col: run=run+1 if v else 0; bestz=max(bestz,run)
    print(f" roll {roll:2d}: height {allp[:,1].max():.1f} m, footprint {cov.sum()*a:.0f} m2, touching ground {ground.sum()*a:.0f} m2, stand-under(>=2.0 m) {stand.sum()*a:.0f} m2, crouch-only(1.25-2.0) {crouch.sum()*a:.0f} m2, longest stand run x {best*0.5:.1f} m / z {bestz*0.5:.1f} m, max under {np.nanmax(np.where(cov,low,np.nan)):.1f} m")
