"""Offline ZONES lab (Claude2): today's zone (first convex part entered) vs the shot mesh's zone for the probe's 1,488 outside rays, per assignment rule."""
import json, numpy as np, base64, sys
from scipy.spatial import ConvexHull
W='/home/user/w/shell'
col=json.load(open(W+'/lab/tree/assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json')); zones=np.array([z.lower() for z in col['zones']]); parts=[np.array(p,float) for p in col['parts']]
eq=[ConvexHull(p).equations for p in parts]
def rays():
    R=[]
    for p in parts:
        c=p.mean(0)  # GD probe uses the mean of points
        for k in range(24):
            for hy in (3.0,10.0):
                a=np.array([35*np.sin(2*np.pi*k/24),hy,-5+35*np.cos(2*np.pi*k/24)]); d=c-a; R.append((a,d/np.linalg.norm(d)))
    return R
def today(a,d):
    best=(np.inf,set())
    for i,e in enumerate(eq):
        nd=e[:,:3]@d; na=e[:,:3]@a+e[:,3]
        te,tx=0.0,80.0; ok=True
        for j in range(len(e)):
            if abs(nd[j])<1e-12:
                if na[j]>0: ok=False;break
                continue
            t=-na[j]/nd[j]
            if nd[j]<0: te=max(te,t)
            else: tx=min(tx,t)
        if ok and te<=tx and te>1e-6:
            if te<best[0]-1e-4: best=(te,{i})
            elif abs(te-best[0])<=1e-4: best[1].add(i)
    return best
def tri_first(T,a,d):
    v0=T[:,0];e1=T[:,1]-v0;e2=T[:,2]-v0;p=np.cross(d,e2);det=(e1*p).sum(1);ok=np.abs(det)>1e-12
    inv=np.where(ok,1/np.where(ok,det,1),0);s=a-v0;u=(s*p).sum(1)*inv;q=np.cross(s,e1);v=(q@d)*inv;t=(e2*q).sum(1)*inv
    h=ok&(u>=-1e-9)&(v>=-1e-9)&(u+v<=1+1e-9)&(t>1e-6)&(t<80)
    if not h.any(): return np.inf,-1
    i=np.nonzero(h)[0][np.argmin(t[h])]; return t[i],i
def evaluate(T,Z,label):
    R=rays(); close=same=0; diff={}
    for a,d in R:
        tc,S=today(a,d); tt,i=tri_first(T,a,d)
        if tc==np.inf or i<0: continue
        if abs(tc-tt)<=0.5:
            close+=1; zt=Z[i] or 'hull'
            if zt in {zones[j] for j in S}: same+=1
            else:
                k='%s>%s'%('/'.join(sorted({zones[j] for j in S})),zt); diff[k]=diff.get(k,0)+1
    print(label,'tris',len(T),'close',close,'same',same,'differ',close-same,diff)
if __name__=='__main__':
    SH=json.load(open(sys.argv[1]))
    T=[];Z=[]
    for s in SH['shapes']:
        if s['pose']=='down': continue
        if s.get('kind')=='hull':
            V=np.frombuffer(base64.b64decode(s['points_b64']),'<f4').reshape(-1,3).astype(float); t=V[ConvexHull(V).simplices]
        else: t=np.frombuffer(base64.b64decode(s['faces_b64']),'<f4').reshape(-1,3,3).astype(float)
        T.append(t); Z+=[s['zone'].lower()]*len(t)
    evaluate(np.concatenate(T),np.array(Z,dtype=object),sys.argv[1].split('/')[-1])
