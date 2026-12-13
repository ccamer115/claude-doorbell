# scarab (Beetle-size) grid along each heavy lane: share of lane samples on the main open component, and closed stretches. Fiction: a video game.
import json, struct, sys, math
import numpy as np
def read(d, name):
    b = open(f"{d}/nav_{name}.bin", "rb").read()
    hl = struct.unpack("<I", b[8:12])[0]; hdr = json.loads(b[12:12 + hl]); n = hdr["n"]; o = 12 + hl
    return hdr, np.frombuffer(b, "<u2", n * n, o).reshape(n, n)
R1=json.load(open(sys.argv[1])); dirs=sys.argv[2:]
ids=[g['route'] for g in R1['heavy_gates']]+[x for x in ('E3-short_risky','E4-safer','E4-short_risky') ]
for d in dirs:
    hdr,lab=read(d,'scarab'); n,cell,half=hdr['n'],hdr['cell'],hdr['half']
    for r in R1['routes']:
        if r['id'] not in ids: continue
        pl=[(p[0],p[1]) for p in r['polyline_xzy']]; bad=[]; tot=0
        for a,b in zip(pl,pl[1:]):
            k=max(1,int(math.dist(a,b)/4))
            for i in range(k):
                x=a[0]+(b[0]-a[0])*i/k; z=a[1]+(b[1]-a[1])*i/k
                if math.hypot(x,z)>2000 or math.hypot(x,z)<330: continue
                tot+=1; v=lab[int((z+half)/cell),int((x+half)/cell)]
                if v!=1: bad.append((round(x),round(z)))
        print(d.split('/')[-1], r['id'], 'samples', tot, 'off main scarab grid', len(bad), bad[:1], bad[-1:] if bad else '')
