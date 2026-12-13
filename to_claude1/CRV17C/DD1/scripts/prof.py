import numpy as np, json, sys
sys.argv=['x','/root/w/tJ/fps/assets/models/seraph-collision.json']
exec(open('clear.py').read().split("f=sys.argv[1]")[0])
parts,d=load('/root/w/tJ/fps/assets/models/seraph-collision.json')
for roll in [12,15,18]:
    X,Z,low,allp=underside(parts,rot(roll))
    zs=Z[:,0]; mid=len(zs)//2
    rows=[mid-20,mid,mid+20]
    print('roll',roll,'width x from',round(X[0,0],1),'to',round(X[0,-1],1))
    for r in rows:
        prof=low[r]; s=' '.join(('--' if not np.isfinite(v) else f'{v:.1f}') for v in prof[::3])
        print(f'  z={zs[r]:+.1f}: {s}')
    # stand strip: cells >=2.0 per z row -> widths
    w=[( (low[r]>=2.0)&np.isfinite(low[r]) ).sum()*0.5 for r in range(len(zs))]
    good=[zs[r] for r in range(len(zs)) if w[r]>=2.0]
    print('  rows with >=2 m wide stand strip: z %.1f..%.1f (%.1f m)'%(min(good),max(good),max(good)-min(good)) if good else '  none')
