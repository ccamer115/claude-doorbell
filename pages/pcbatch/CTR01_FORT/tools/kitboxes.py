# Firebase Command ring kit collision boxes in the layout frame (x east, z south, y up from grade), as anvil_layout.gd builds them.
import json, math, numpy as np
def rot_y(deg):
    a=math.radians(deg); c,s=math.cos(a),math.sin(a)
    # Godot Basis(Vector3.UP, a): rotates +Z to (sin a,0,cos a), +X to (cos a,0,-sin a)
    return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def load(src):
    L=json.load(open(src+'/data/v66/desert/anvil_layout.json'))
    C=json.load(open(src+'/data/v66/desert/anvil_collision_art.json'))['pieces']
    return L,C
def boxes(L,C,ring='firebase_command',near=None,r=14.0,skip=()):
    out=[]
    for w in L['walls']:
        if ring and w['ring']!=ring: continue
        p=w['pos']; o=np.array([p['x'],0.0,p['z']])
        if near is not None and math.hypot(o[0]-near[0],o[2]-near[1])>r: continue
        if w['part_id'] in skip: continue
        B=rot_y(w['godot_rotation_y_deg'])@np.diag([1,float(w.get('height_scale',1)),1])
        for row in C.get(w['glb'].split('/')[-1],[]):
            if 'p' in row: continue
            x=row['x']; lb=np.array([[x[0],x[3],x[6]],[x[1],x[4],x[7]],[x[2],x[5],x[8]]])  # columns
            c=np.array(row['c'],float); s=np.array(row['s'],float)
            out.append(dict(part=w['part_id'],kind=w['kind'],box=row['n'],R=B@lb,c=o+B@c,h=s/2))
    return out
def corners(b):
    R,c,h=b['R'],b['c'],b['h']
    return np.array([c+R@(h*np.array([sx,sy,sz])) for sx in(-1,1) for sy in(-1,1) for sz in(-1,1)])
def obb_overlap(a,b):
    # SAT for two OBBs; returns min penetration depth (>0 overlap) 
    A=[a['R'][:,i] for i in range(3)]; B=[b['R'][:,i] for i in range(3)]
    axes=A+B+[np.cross(u,v) for u in A for v in B]
    d=b['c']-a['c']; best=1e9
    for ax in axes:
        n=np.linalg.norm(ax)
        if n<1e-9: continue
        ax=ax/n
        ra=sum(abs(np.dot(A[i],ax))*a['h'][i] for i in range(3))
        rb=sum(abs(np.dot(B[i],ax))*b['h'][i] for i in range(3))
        pen=ra+rb-abs(np.dot(d,ax))
        if pen<=0: return pen
        best=min(best,pen)
    return best
