# X1 counts per arm, S3's rules (render: one MultiMesh per (kind, 2,048 m cell) + ringvar's own cells for rv rows; collision: nav rocks <= 300 m)
import json, sys, math, collections
import numpy as np
T='/home/user/w/x1/'
man=json.load(open(T+'assets/candidates/astra/dfb01_r1/dfb_rock_R1_manifest.json'))
tri={p['mesh']:p['triangles'] for p in man['pieces']}
CELL=2048.0
out={}
for arm in sys.argv[1:]:
    P=json.load(open(f'/tmp/x1/arms/{arm}.json'))['props']
    rocks=[p for p in P if p.get('nav') and p.get('mesh')]
    ring=[p for p in rocks if 0<=math.hypot(p['x'],p['z'])<=2000]
    mm=set((p['mesh'],math.floor(p['x']/CELL),math.floor(p['z']/CELL),int(p.get('rv',0))) for p in rocks if p['mesh'] in tri or True)
    mm_ring=set(k for k in mm if any(True for _ in [0]))  # whole map set
    # MultiMeshes touching the ring: cells overlapping the 2 km disc
    def touches(cx,cz):
        x0,z0=cx*CELL,cz*CELL; nx=min(max(0,x0),x0+CELL); nz=min(max(0,z0),z0+CELL)
        return math.hypot(nx,nz)<=2000
    mmr=[k for k in mm if touches(k[1],k[2])]
    tris=sum(tri.get(p['mesh'],0) for p in ring)
    xy=np.array([[p['x'],p['z']] for p in rocks])
    worst=(0,None)
    for gx in range(-2000,2001,25):
        sel=xy[np.abs(xy[:,0]-gx)<300]
        for gz in range(-2000,2001,25):
            if math.hypot(gx,gz)>2000: continue
            s=sel[np.abs(sel[:,1]-gz)<300]
            n=int(((s[:,0]-gx)**2+(s[:,1]-gz)**2<90000).sum())
            if n>worst[0]: worst=(n,(gx,gz))
    out[arm]={'instances_ring':len(ring),'instances_map':len(rocks),'multimeshes_map':len(mm),'multimeshes_touching_ring':len(mmr),'tris_ring_M':round(tris/1e6,2),'worst_bodies_300m':worst[0],'worst_at':worst[1]}
    print(arm,out[arm],flush=True)
json.dump(out,open('/tmp/x1/counts.json','w'),indent=1)
