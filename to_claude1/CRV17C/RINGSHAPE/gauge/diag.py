import pickle, math, sys, json
import numpy as np
d=pickle.load(open(sys.argv[1]+'/ring.pkl','rb')); occ2=d['occ2']; slope2=d['slope2']; B=2600.0
for r in (1000,1400):
    n=int(2*math.pi*r/2); ok=[]
    for k in range(n):
        a=2*math.pi*k/n; x,z=r*math.cos(a),r*math.sin(a); i,j=int(round((z+B)/2)),int(round((x+B)/2)); ok.append(slope2[i,j]<22 and not occ2[i,j])
    ok=np.array(ok); s=np.argmin(ok); okr=np.roll(ok,-s); e=np.flatnonzero(np.diff(np.r_[0,okr.astype(int),0]))
    runs=[((s+a)%n*360/n,(b-a)*2.0) for a,b in zip(e[::2],e[1::2])]
    print(r,'gates>=28:',[(round(b,1),w) for b,w in runs if w>=28])
