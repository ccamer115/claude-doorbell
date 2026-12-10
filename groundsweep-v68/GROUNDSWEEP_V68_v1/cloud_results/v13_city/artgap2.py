import json,sys,numpy as np,trimesh
S=sys.argv[1]
coll=json.load(open(S+"/data/v66/desert/anvil_collision_art.json"))["pieces"]
for name in sys.argv[2:]:
    m=trimesh.load(S+"/assets/c2/anvil_v66/buildings/"+name,force="scene").to_geometry()
    for k,r in enumerate(coll[name]):
        if "p" in r: continue
        c=np.array(r["c"]); s=np.array(r["s"]); X=np.array(r["x"]).reshape(3,3)
        cs=np.array([c+((1 if i&1 else -1)*s[0]/2)*X[0]+((1 if i&2 else -1)*s[1]/2)*X[1]+((1 if i&4 else -1)*s[2]/2)*X[2] for i in range(8)])
        lo,hi=cs.min(0),cs.max(0)
        if hi[1]<3: continue
        g=[(x,z) for x in np.arange(lo[0]+0.05,hi[0],0.2) for z in np.arange(lo[2]+0.05,hi[2],0.2)]
        if not g: continue
        g=np.array(g); org=np.c_[g[:,0],np.full(len(g),hi[1]+0.3),g[:,1]]
        loc,ri,_=m.ray.intersects_location(org,np.tile([0,-1,0],(len(g),1)),multiple_hits=True)
        top=np.full(len(g),-9.0)
        for p,i in zip(loc,ri): top[i]=max(top[i],p[1])
        near=(top>=lo[1]).mean()   # art inside the box's height span under that point
        if near<0.6: print("%s #%d c%s s%s top %.1f: art under %.0f%% of its top"%(name[8:-4],k,np.round(c,1).tolist(),np.round(s,1).tolist(),hi[1],near*100))
