import json,numpy as np,math,sys
D=sys.argv[1]
N=6001
h=np.fromfile(D+'/height_2m.r16',dtype='<u2').reshape(N,N).astype(np.float32)*0.005-50
H=lambda x,z: float(h[int(round((z+6000)/2)),int(round((x+6000)/2))])
m=json.load(open(D+'/desert_map.json'))
allok=True
for r in m['features']['rim']['ridgefix_v68']['roads']:
    pts=r['road_path']; n=len(pts); narrow=[]; steps=[]
    for i in range(1,n):
        x,z,hp=pts[i]; (px,pz,pp)=pts[i-1]; L=math.hypot(x-px,z-pz); nx,nz=-(z-pz)/L,(x-px)/L
        w=sum(1 for o in range(-16,17,2) if abs(H(x+nx*o,z+nz*o)-hp)<1.0)*2
        if w<20: narrow.append((i,w))
        g=math.degrees(math.atan2(abs(H(x,z)-H(px,pz)),L))
        if g>14: steps.append((i,round(g,1)))
    ok=not narrow and not steps; allok&=ok
    print("RFROAD %s: %s (len %s m, %d pts, narrow<20m %s, steps>14deg %s)"%(r['id'],"PASS" if ok else "FAIL",r['len_m'],n,narrow[:8],steps[:8]))
print("RFROAD-ALL:", "PASS" if allok else "FAIL")
# RFSTRIP (v1.4): each fighter strip flat to its graded line across 60 m, no rock within 20 m, 3 deg approach clear at both ends
import os
props = json.load(open(D + '/props.json'))['props'] if os.path.exists(D + '/props.json') else []
P = np.array([[p['x'], p['z']] for p in props]) if props else np.zeros((0, 2))
rf = m['features']['rim']['ridgefix_v68']
sok = True
for rw in (rf.get('runways') or ([rf['runway']] if rf.get('runway') else [])):
    (ax, az), (bx, bz) = rw['a'], rw['b']; L = math.hypot(bx - ax, bz - az); ux, uz = (bx - ax) / L, (bz - az) / L
    ya, yb = rw.get('y_a', rw['y']), rw.get('y_b', rw['y'])
    dev = 0.0
    for t in np.linspace(0, 1, 111):
        for o in np.linspace(-rw['width_m'] / 2 + 2, rw['width_m'] / 2 - 2, 9):
            x, z = ax + (bx - ax) * t - uz * o, az + (bz - az) * t + ux * o
            dev = max(dev, abs(H(x, z) - (ya + (yb - ya) * t)))
    rocks = 0
    if len(P):
        t = np.clip(((P[:, 0] - ax) * ux + (P[:, 1] - az) * uz) / L, 0, 1)
        rocks = int((np.hypot(P[:, 0] - ax - t * ux * L, P[:, 1] - az - t * uz * L) < rw['width_m'] / 2 + 20).sum())
    clr = 1e9
    for (ex, ez, he, sg) in ((ax, az, ya, -1), (bx, bz, yb, 1)):
        for s in range(50, 1501, 50):
            x, z = ex + sg * ux * s, ez + sg * uz * s
            if abs(x) > 5900 or abs(z) > 5900: break
            clr = min(clr, he + s * math.tan(math.radians(3)) - H(x, z))
    ok = dev <= 0.3 and rocks == 0 and clr > 0
    sok &= ok
    print("RFSTRIP %s: %s (%.0f m, ends %s %s, surface off its line max %.2f m, rocks within 20 m %d, 3 deg approach clear by %.1f m)" % (
        rw.get('id', 'strip'), "PASS" if ok else "FAIL", L, rw['a'], rw['b'], dev, rocks, clr))
print("RFSTRIP-ALL:", "PASS" if sok else "FAIL")
