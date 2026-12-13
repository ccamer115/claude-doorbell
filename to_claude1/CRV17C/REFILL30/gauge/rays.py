import json,math,pickle,sys,numpy as np
OUT=sys.argv[1]
d=pickle.load(open(OUT+'/ring.pkl','rb'));H2,top2,occ2,slope2=d['H2'],d['top2'],d['occ2'],d['slope2']
B=2600.0;R=2000.0;PAD=300.0
def rc(x,z): return int(round((z+B)/2)), int(round((x+B)/2))
rng=np.random.default_rng(1313);E=1.7;G=H2+top2;spots=[]
while len(spots)<400:
    x,z=rng.uniform(-R,R,2)
    if not(PAD<math.hypot(x,z)<=R): continue
    i,j=rc(x,z)
    if occ2[i,j] or slope2[i,j]>=38: continue
    spots.append((x,z))
ds=np.arange(2.0,2500,2.0);rows=[]
for si,(x,z) in enumerate(spots):
    i0,j0=rc(x,z);h0=H2[i0,j0]+E
    for k,a in enumerate(np.linspace(0,2*math.pi,24,endpoint=False)):
        dx,dz=math.cos(a),math.sin(a);xx=x+dx*ds;zz=z+dz*ds
        inb=(np.abs(xx)<B-2)&(np.abs(zz)<B-2);dd=ds[inb]
        ii=((zz[inb]+B)/2).round().astype(int);jj=((xx[inb]+B)/2).round().astype(int)
        g=G[ii,jj];gt=H2[ii,jj]+E
        ab=np.maximum.accumulate((g-h0)/dd);prev=np.r_[-1e9,ab[:-1]];vis=(gt-h0)/dd>=prev
        fh=dd[~vis][0] if (~vis).any() else dd[-1]
        rows.append((si,k,x,z,a,float(fh)))
json.dump(rows,open(OUT+'/rays.json','w'))
fh=np.array([r[5] for r in rows]);print('share>400',(fh>400).mean(),'n',(fh>400).sum(),'need <=',int(0.12*len(fh)))
