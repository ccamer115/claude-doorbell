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
