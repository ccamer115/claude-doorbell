import json,sys,numpy as np,trimesh
S=sys.argv[1]
coll=json.load(open(S+"/data/v66/desert/anvil_collision_art.json"))["pieces"]
for name in ["unsc_fb_sensor_tower_R1.glb","unsc_fb_shield_tower_R2.glb","unsc_fb_supply_depot_R3.glb"]:
    sc=trimesh.load(S+"/assets/c2/anvil_v66/buildings/"+name,force="scene")
    m=sc.to_geometry() if hasattr(sc,"to_geometry") else sc.dump(concatenate=True)
    # collision top-surface per xz: highest box top over the point
    boxes=[]
    for r in coll[name]:
        if "p" in r: continue
        x=np.array(r["x"]).reshape(3,3); c=np.array(r["c"]); s=np.array(r["s"])
        # assume axis aligned-ish: compute AABB of corners
        B=np.array([x[0:3],x[3:6],x[6:9]]) if False else None
        corners=[]
        for i in range(8):
            v=np.array([(1 if i&1 else -1),(1 if i&2 else -1),(1 if i&4 else -1)])*s/2
            corners.append(c + v[0]*np.array(r["x"][0:3]) + v[1]*np.array(r["x"][3:6]) + v[2]*np.array(r["x"][6:9]))
        corners=np.array(corners); boxes.append((corners.min(0),corners.max(0)))
    lo=np.min([b[0] for b in boxes],0); hi=np.max([b[1] for b in boxes],0)
    xs=np.arange(lo[0],hi[0],0.25); zs=np.arange(lo[2],hi[2],0.25)
    pts=[];tops=[]
    for X in xs:
        for Z in zs:
            t=max([b[1][1] for b in boxes if b[0][0]<=X<=b[1][0] and b[0][2]<=Z<=b[1][2]],default=None)
            if t is not None and t>1.0: pts.append((X,Z)); tops.append(t)
    pts=np.array(pts); tops=np.array(tops)
    org=np.c_[pts[:,0],np.full(len(pts),100.0),pts[:,1]]; d=np.tile([0,-1,0],(len(pts),1))
    loc,ri,_=m.ray.intersects_location(org,d,multiple_hits=True)
    # highest art hit at or below box top+0.5 (the surface a body standing on the box would be over)
    art=np.full(len(pts),-1.0)
    for p,i in zip(loc,ri):
        if p[1]<=tops[i]+0.3 and p[1]>art[i]: art[i]=p[1]
    # also: any art at all above? (art higher than collision)
    gap=tops-np.maximum(art,0)
    over=gap>0.5
    print(name,"collision-top pts",len(pts),"over0.5m area m2 %.1f"%(over.sum()*0.0625),"worst %.2f"%gap.max())
    w=np.argsort(-gap)[:6]
    for i in w: print("   at x%.2f z%.2f box top %.2f art below %.2f"%(pts[i][0],pts[i][1],tops[i],art[i]))
    print("   art bounds",m.bounds.round(2).tolist())
