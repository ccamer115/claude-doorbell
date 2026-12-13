import numpy as np, json, math
from scipy import ndimage as ndi
n=6001; step=2.0; half=6000.0
raw=np.fromfile('/tmp/p2/h/height_2m.r16',dtype='<u2').reshape(n,n)
R=2100; c0=int((0+half)/step); k=int(R/step)
H=(raw[c0-k:c0+k+1,c0-k:c0+k+1].astype(np.float32)*0.005-50.0)
m=H.shape[0]; I,J=np.mgrid[0:m,0:m]; X=(J-k)*step; Z=(I-k)*step; Rr=np.hypot(X,Z)
Hs=ndi.gaussian_filter(H,1.0)
gz,gx=np.gradient(Hs,step); SL=np.degrees(np.arctan(np.hypot(gx,gz)))
ring=(Rr>=350)&(Rr<=2000)
# rise across 8 m perpendicular: use gradient * 8
rise8=np.tan(np.radians(SL))*8.0
# flat above/below: mean slope in 10 m discs offset +-9 m along gradient
ux=np.where(SL>0.1,gx/np.hypot(gx,gz).clip(1e-6),0); uz=np.where(SL>0.1,gz/np.hypot(gx,gz).clip(1e-6),0)
SLf=ndi.uniform_filter(SL,5)
off=5 # cells = 10 m
def sample(A,di,dj):
    ii=np.clip(I+di,0,m-1); jj=np.clip(J+dj,0,m-1); return A[ii,jj]
up=sample(SLf,np.round(uz*off).astype(int),np.round(ux*off).astype(int))
dn=sample(SLf,-np.round(uz*off).astype(int),-np.round(ux*off).astype(int))
cand=ring&(rise8>=2.3)&(rise8<=3.3)&(up<9)&(dn<9)
lab,nl=ndi.label(cand)
sizes=ndi.sum(cand,lab,range(1,nl+1))
objs=ndi.find_objects(lab)
out=[]
for idx,(sl,sz) in enumerate(zip(objs,sizes)):
    ys,xs=sl; ext=max((ys.stop-ys.start),(xs.stop-xs.start))*step
    if ext<30: continue
    msk=lab[sl]==idx+1; cy=(np.mean(np.nonzero(msk)[0])+ys.start); cx=(np.mean(np.nonzero(msk)[1])+xs.start)
    x=(cx-k)*step; z=(cy-k)*step; ang=(math.degrees(math.atan2(x,-z))+360)%360  # compass, 0 = north (z south)
    pocket='A' if (ang>=330 or ang<20) else 'B' if ang<75 else 'C' if ang<150 else 'D' if ang<215 else 'E' if ang<300 else 'A/E'
    out.append(dict(x=round(x,1),z=round(z,1),run_m=round(ext,0),cells=int(sz),compass=round(ang),pocket=pocket,r=round(math.hypot(x,z))))
out.sort(key=lambda o:-o['run_m'])
print('candidate terrace runs >=30 m:',len(out)); 
from collections import Counter; print(Counter(o['pocket'] for o in out))
for o in out[:15]: print(o)
json.dump(out,open('/root/dd1/terrace_spots.json','w'),indent=0)
print('ring share slope 13-22 deg %.1f%%'%(100*((SL>=13)&(SL<22)&ring).sum()/ring.sum()))
