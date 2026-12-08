# plan of the Firebase Command ring corner v0 / v16 with the CTR-01 footprint at offset d along the outward bisector
import sys, json, math, numpy as np
sys.path.insert(0,'/root/tools')
from kitboxes import *
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from shapely.geometry import Polygon
from shapely.ops import unary_union
import trimesh
L,C=load('/root/src')
m=trimesh.load('/root/ctr/CTR_01_intact.glb').to_geometry()
def ctr_poly(vx,vz,d,yaw=90,y=(0.0,2.8)):
    # union of horizontal sections of the intact mesh from y0..y1 (pedestal), as a world polygon
    R=rot_y(yaw); pts=[]
    polys=[]
    for yy in np.linspace(y[0]+0.05,y[1]-0.05,12):
        s=m.section(plane_origin=[0,yy,0],plane_normal=[0,1,0])
        if s is None: continue
        P=s.vertices
        W=(R@P.T).T+np.array([vx+d,0,vz])
        hull=Polygon(W[:,[0,2]]).convex_hull if len(W)>3 else None
        from shapely.geometry import MultiPoint
        polys.append(MultiPoint([tuple(p) for p in W[:,[0,2]]]).convex_hull)
    return unary_union(polys)
def box_poly(b):
    c=corners(b); from shapely.geometry import MultiPoint
    return MultiPoint([tuple(p) for p in c[:,[0,2]]]).convex_hull, c[:,1].min(), c[:,1].max()
def plan(vid,vx,vz,d,fn):
    fig,ax=plt.subplots(figsize=(8,8))
    for b in boxes(L,C,near=(vx,vz),r=12):
        p,y0,y1=box_poly(b)
        col={'turret':'#c33','socket_titanium':'#933'}.get(b['kind'], '#2a6' if 'walk' in b['kind'] or 'landing' in b['kind'] or 'firing' in b['kind'] else '#555')
        xs,ys=p.exterior.xy; ax.fill(xs,ys,alpha=0.35,color=col,lw=0.3)
    cp=ctr_poly(vx,vz,d)
    xs,ys=cp.exterior.xy; ax.plot(xs,ys,'b-',lw=2)
    ax.plot([vx],[vz],'k+',ms=12)
    ax.set_aspect('equal'); ax.set_xlim(vx-9,vx+7); ax.set_ylim(vz+8,vz-8)
    ax.set_title(f'{vid} CTR-01 pedestal (blue) offset d={d} m east; red=corner post, green=walkway/landing, grey=wall')
    ax.set_xlabel('x east (m)'); ax.set_ylabel('z south (m)'); fig.savefig(fn,dpi=80); plt.close(fig)
if __name__=='__main__':
    for d in [0.0,2.9]:
        plan('v0',45,-15.588,d,f'/root/tools/plan_v0_d{d}.png')
