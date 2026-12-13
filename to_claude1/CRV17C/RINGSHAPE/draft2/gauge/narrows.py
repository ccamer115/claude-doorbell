# widest-route narrows per ring-edge bearing (tank class): the largest width w such that a tank can drive from the ring edge to Anvil's pad
# edge keeping >= w/2 clear on both sides the whole way (maximin over all routes). Least-cost paths hug corners, so their p10 width says little.
import pickle, math, sys
import numpy as np
from scipy import ndimage as ndi
d=pickle.load(open(sys.argv[1]+'/ring.pkl','rb')); occ2=d['occ2']; slope2=d['slope2']; B=2600.0
sl4=slope2[::2,::2]; occ4=ndi.maximum_filter(occ2,size=2)[::2,::2]; n4=sl4.shape[0]
X4,Z4=np.meshgrid(-B+4*np.arange(n4),-B+4*np.arange(n4)); RR4=np.hypot(X4,Z4)
free=(sl4<22.0)&~occ4
edt=ndi.distance_transform_edt(free)*4.0
start=(RR4>300)&(RR4<320)
res={}
for a in np.arange(0,360,22.5):
    x=1990*math.cos(math.radians(a)); z=1990*math.sin(math.radians(a)); r=int((z+B)/4); c=int((x+B)/4)
    lo,hi=0.0,200.0
    for _ in range(14):
        w=(lo+hi)/2; ok=free&(edt>=w/2)
        lab,_n=ndi.label(ok); ls=set(np.unique(lab[start&ok]))-{0}
        win=lab[r-10:r+11,c-10:c+11]; hit=any(v in ls for v in np.unique(win) if v)
        lo,hi=(w,hi) if hit else (lo,w)
    res[float(a)]=round(lo,1)
print('narrows_m by bearing',res); print('min',min(res.values()),'count_under_28',sum(v<28 for v in res.values()))
