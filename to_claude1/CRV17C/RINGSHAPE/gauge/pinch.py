import pickle, math, sys, json
import numpy as np
from scipy import ndimage as ndi
from scipy.spatial import cKDTree
d=pickle.load(open(sys.argv[1]+'/ring.pkl','rb')); occ2=d['occ2']; slope2=d['slope2']; B=2600.0
sl4=slope2[::2,::2]; occ4=ndi.maximum_filter(occ2,size=2)[::2,::2]; n4=sl4.shape[0]
X4,Z4=np.meshgrid(-B+4*np.arange(n4),-B+4*np.arange(n4)); RR4=np.hypot(X4,Z4)
free=(sl4<22.0)&~occ4; edt=ndi.distance_transform_edt(free)*4.0
a=float(sys.argv[2]); w=float(sys.argv[3])
x=1990*math.cos(math.radians(a)); z=1990*math.sin(math.radians(a)); r=int((z+B)/4); c=int((x+B)/4)
ok=free&(edt>=w/2); lab,_=ndi.label(ok)
st=set(np.unique(lab[(RR4>300)&(RR4<320)&ok]))-{0}
win=lab[r-10:r+11,c-10:c+11]; tl=[v for v in np.unique(win) if v]
A=np.argwhere(np.isin(lab,list(st))); T=np.argwhere(np.isin(lab,tl))
dd,ii=cKDTree(A).query(T); k=np.argmin(dd); p=T[k]; q=A[ii[k]]
print('target comp cells',len(T),'gap between comps at', (-B+4*p[1],-B+4*p[0]),(-B+4*q[1],-B+4*q[0]),'dist',dd[k]*4)
pc=json.load(open(sys.argv[4]))['pieces']; mx,mz=(-B+4*(p[1]+q[1])/2,-B+4*(p[0]+q[0])/2)
near=sorted(pc,key=lambda t:math.hypot(t['x']-mx,t['z']-mz))[:5]
for t in near: print(t['role'],t['pocket'],t['x'],t['z'],t['dim'],round(math.hypot(t['x']-mx,t['z']-mz)))
