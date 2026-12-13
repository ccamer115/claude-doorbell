# draft 2 path rules (terrain review 19:47Z): every tank path bends at least once round a mass; no two adjacent paths reach Anvil within 300 m
# of each other (arrival = where the corridor's path reaches the pad edge r 320 m; corridors = q1's merged least-cost paths). Plus open share.
import json, math, sys, pickle
import numpy as np
from scipy.spatial import cKDTree
from scipy import ndimage as ndi
a=json.load(open(sys.argv[1]+'/ring_part1.json')); d=pickle.load(open(sys.argv[1]+'/ring.pkl','rb')); B=2600.0
pc=json.load(open(sys.argv[2]))['pieces']; T=cKDTree([(p['x'],p['z']) for p in pc]) if pc else None
w=d['lanes']['wraith']; arr=[]; nb=0
for c in w['corridors']:
    pth=c['path']; X=-B+4*pth[:,1]; Z=-B+4*pth[:,0]; R=np.hypot(X,Z)
    i0=np.argmin(np.abs(R-1990)); i1=np.argmin(np.abs(R-320))
    ex,ez,ax_,az=X[i0],Z[i0],X[i1],Z[i1]; L=math.hypot(ax_-ex,az-ez); ux,uz=(ax_-ex)/L,(az-ez)/L
    lat=np.abs((X-ex)*uz-(Z-ez)*ux); k=int(np.argmax(lat))
    near=T.query((X[k],Z[k]))[0] if T is not None else 1e9
    bent=lat[k]>=60 and near<=150
    nb+=bent; arr.append((math.degrees(math.atan2(az,ax_))%360,c['bearings_deg'],round(float(lat[k])),round(float(near)),bent))
arr.sort(); gaps=[]
for i in range(len(arr)):
    b0=arr[i][0]; b1=arr[(i+1)%len(arr)][0]; gaps.append(round(((b1-b0)%360)*math.pi/180*320))
print('PATHS corridors %d, bent round a mass (lateral >= 60 m, piece within 150 m of the bend) %d of %d' % (len(arr),nb,len(arr)))
for x,g in zip(arr,gaps): print('  arrive %.0f deg  bearings %s  max lateral %d m  piece %d m from bend  bent %s  -> next arrival %d m' % (x[0],x[1],x[2],x[3],x[4],g))
print('PATHS min arrival spacing %d m (want >= 300); paths not bent %d' % (min(gaps),len(arr)-nb))
occ=d['occ2']; X2,Z2=np.meshgrid(-B+2*np.arange(occ.shape[0]),-B+2*np.arange(occ.shape[0])); RR=np.hypot(X2,Z2); ring=(RR>300)&(RR<=2000)
# open ground: farther than 30 m from any ringshape piece footprint
m=np.zeros_like(occ)
for p in pc:
    i=int(round((p['z']+B)/2)); j=int(round((p['x']+B)/2))
    if 0<=i<m.shape[0] and 0<=j<m.shape[1]: m[i,j]=True
near30=ndi.binary_dilation(m,iterations=int((30+12)/2))
print('OPEN ground share (no ringshape piece within ~30 m) %.3f (want ~0.70)' % (1-near30[ring].mean()))
