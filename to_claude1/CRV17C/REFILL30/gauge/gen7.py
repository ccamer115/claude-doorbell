# ringshape_v70 DRAFT 2 generator (CRV17C RINGSHAPE), placed from the R1 whole-ring routes (CRV17C/R1/routes.json, v2 ~19:55Z):
# five different pockets, NO rings (terrain review 19:47Z). Each R1 split mass gets its pocket's kind of mass, every route pinch is built
# 40-60 m wide from rock, every proposed callout gets its piece, and nothing comes within 36 m of a vehicle lane's centre line (lanes
# drawn 60 m wide + 6 m) or 6 m of a foot path, except the pinch pieces that make the 40-60 m gate.
# usage: python3 gen3.py <out pieces.json> <height_2m.r16> <routes.json> [texture json]
# Pieces: existing Astra DFB-01 R1 rock meshes, each its own size (h, y), tilt (<= 8 deg) and turn. Fiction: a video game.
import json, math, sys, os
import numpy as np
from scipy.spatial import cKDTree
OUT=sys.argv[1]
raw=np.fromfile(sys.argv[2],dtype='<u2').reshape(6001,6001)
def H(x,z): return float(raw[int(round(z/2+3000))][int(round(x/2+3000))])*0.005-50.0
R1=json.load(open(sys.argv[3]))
TX=json.loads(sys.argv[4]) if len(sys.argv)>4 else {}
rng=np.random.default_rng(1703)
LIB={'ramp':('dfb_rock_cliff_ramp_R1',[35,11.84,14.01]),'flute':('dfb_rock_cliff_flute_R1',[30,11.5,14.22]),'brow':('dfb_rock_cliff_brow_R1',[25,11.91,13.27]),
     'stair':('dfb_rock_outcrop_stair_R1',[20,7,9]),'saddle':('dfb_rock_outcrop_saddle_R1',[15,5.5,8]),'keel':('dfb_rock_outcrop_keel_R1',[10,3.8,5])}
CL=['flute','ramp','brow']; OC=['stair','saddle','stair']
def dens(poly,step=4.0):
    out=[]
    for a,b in zip(poly[:-1],poly[1:]):
        n=max(1,int(math.dist(a,b)/step))
        for i in range(n): out.append((a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n))
    out.append(poly[-1]); return out
VEH=[];FOOT=[];LANES={};HV=[]
# AA1 ruling 20:17Z point 1: one 75-80 m HEAVY gate in pocket B and one in pocket E, on the pocket's long SAFE lane; that whole lane is kept
# >= 40 m + 6 m clear of rock (an 80 m lane a Titan Beetle-size mover fits), the 40-60 m pinches elsewhere stay
HEAVY=set(TX.get('heavy',[g['route'] for g in R1.get('heavy_gates',[]) if 'route' in g]))
# R1 v3.2: the heavy lanes ARE the Beetle's own least-cost lines (heavy_lanes_beetle); nothing within 40 m of them (+ the 78 m gates)
for i,hb in enumerate(R1.get('heavy_lanes_beetle',[])):
    LANES['HEAVY_'+hb['pocket']]=[tuple(p) for p in hb['pts']]; HV.extend(dens([tuple(p) for p in hb['pts']]))
for r in R1['routes']:
    pl=[(p[0],p[1]) for p in r['polyline_xzy']]
    LANES[r['id']]=pl
    (VEH if r['mode']=='vehicle' else FOOT).extend(dens(pl))
    if r['id'] in HEAVY: HV.extend(dens(pl))
XL=json.load(open(TX['xlanes'])) if TX.get('xlanes') else []
for xl in XL: VEH.extend(dens([tuple(p) for p in xl['pts']]))
TV=cKDTree(VEH); TF=cKDTree(FOOT); THV=cKDTree(HV) if HV else None
TORS=[(t['x'],t['z']) for t in R1['b_gate_posts']]+[(R1['tor_T5_moved']['x'],R1['tor_T5_moved']['z'])]
TORS+= [(-1460,-1180),(-1580,-940),(-1620,-660),(-540,60),(-1540,1060),(1018,-1182)]   # the other F5 tors (T2,T6,T7,T4,T8) + T5's old spot
PADS=[(0,-800,250+30),(-640,640,120+30),(-544,-544,40+30),(0,0,300+30)]
P=[]; PINCH=False; GRID={}; HVW=78.0; GRP=[0]; GATEPOST=[False]
def newgrp(): GRP[0]+=1
def inA(x,z): return 225<=(math.degrees(math.atan2(z,x))+360)%360<315
def half(lib,h): d=LIB[lib][1]; return 0.5*math.hypot(d[0]*h,d[2]*h)
def clear(x,z,rad):
    if not PINCH and TV.query((x,z))[0]<30+6+rad*0.6: return False
    if not PINCH and TF.query((x,z))[0]<6+rad*0.6: return False
    if (not PINCH or GATEPOST[0] is False) and THV is not None and THV.query((x,z))[0]<HVW/2+6+rad*0.6: return False
    if any(math.hypot(x-a,z-b)<25+rad*0.5 for a,b in TORS): return False
    if any(math.hypot(x-a,z-b)<r for a,b,r in PADS): return False
    # Titan Beetle keep-out (Y1 20:11Z): beetles spawn on r 475 m at game angles 355-95 deg (the Spire arc) and drive straight in with no nav;
    # nothing inside r 525 m in that arc (50 m off the spawn ring, and their straight 48 m lanes to the pad stay clear)
    rr=math.hypot(x,z)
    # rule 20:29Z: the 16 ring-edge entries (r 2,000 m, every 22.5 deg, where AA1's walkers start) stay open: nothing within 90 m
    if rr>1800 and any(math.hypot(x-2000*math.sin(math.radians(22.5*k)),z+2000*math.cos(math.radians(22.5*k)))<90+rad for k in range(16)): return False
    # AA1 point 3: the 16 straight Titan Beetle arrival lines (r 475 -> 160 m, every 22.5 deg) stay clear of new rock (48 m lane + 6 m)
    rr=math.hypot(x,z)
    if rr<480+rad:
        for k in range(16):
            ca,sa=math.sin(math.radians(22.5*k)),-math.cos(math.radians(22.5*k))
            t=x*ca+z*sa
            if 140<t<495+rad and abs(-x*sa+z*ca)<24+6+rad*0.6: return False
    # Y1 survival Titan Beetle lanes: game angles 355, 0, 5 ... 95 (atan2(z,x)), r 475 -> 160 m, 24 m clear each side (+6 m + piece)
    if rr<480+rad:
        for ga in list(range(0,100,5))+[355]:
            ca,sa=math.cos(math.radians(ga)),math.sin(math.radians(ga)); t=x*ca+z*sa
            if 140<t<495+rad and abs(-x*sa+z*ca)<24+6+rad*0.6: return False
    bb=(math.degrees(math.atan2(z,x))+360)%360
    if (bb>=355 or bb<=95) and math.hypot(x,z)<525+rad*0.6: return False
    return math.hypot(x,z)<=2000
def pc(x,z,yaw,lib,h=None,y=None,dy=0.0,pocket='',role=''):
    mesh,d=LIB[lib]
    h=round(float(rng.uniform(0.8,1.25)) if h is None else h,3); y=round(float(rng.uniform(0.8,1.3)) if y is None else y,3)
    # rule 20:29Z (AA1 point 2 applied here too): scale <= 1.0 within 40 m of a vehicle lane centreline and inside / near a heavy gate
    if TV.query((x,z))[0]<40+half(lib,h) or (THV is not None and THV.query((x,z))[0]<HVW/2+40+half(lib,h)):
        h=round(min(h,float(rng.uniform(0.9,1.0))),3); y=round(min(y,float(rng.uniform(0.9,1.0))),3)
    if dy==0 and not clear(x,z,half(lib,h)): return False
    gk=(int(x//60),int(z//60)); near=[q for dx in (-1,0,1) for dz in (-1,0,1) for q in GRID.get((gk[0]+dx,gk[1]+dz),[])]
    if inA(x,z) and dy==0 and (pocket in ('A','edge') or not PINCH):   # refill 17 / AA1 point 1: pocket A stays Beetle-passable: separate pieces there are >= 80 m apart (edge to edge)
        hh=0.5*math.hypot(d[0]*h,d[2]*h)
        for q in [q for dx in (-2,-1,0,1,2) for dz in (-2,-1,0,1,2) for q in GRID.get((gk[0]+dx,gk[1]+dz),[])]:
            if q['grp']!=GRP[0] and math.hypot(q['x']-x,q['z']-z)-hh-0.5*math.hypot(q['dim'][0],q['dim'][2])<80: return False
    for _ in range(16):
        if not any(q['mesh']==mesh and math.hypot(q['x']-x,q['z']-z)<60 and abs(q['rv']['h']-h)<0.03*h and abs(q['rv']['y']-y)<0.03*y
                   and abs((q['yaw']-yaw+math.pi)%(2*math.pi)-math.pi)<math.radians(6) for q in near): break
        yaw+=math.radians(23)
    P.append({'id':'RS%04d'%len(P),'pocket':pocket,'role':role,'mesh':mesh,'x':round(x,2),'z':round(z,2),'yaw':round(yaw,4),
              'dim':[round(d[0]*h,3),round(d[1]*y,3),round(d[2]*h,3)],'nav':True,'kind':'rock','dy':round(dy,2),'grp':GRP[0],
              'rv':{'h':h,'y':y,'tilt_deg':round(float(rng.uniform(0,8)),2),'axis_deg':round(float(rng.uniform(0,360)),1)}})
    GRID.setdefault(gk,[]).append(P[-1])
    return True
def onrise(p,rad=35):
    best=p; hb=H(*p)
    for a in range(0,360,45):
        for rr in (rad*0.5,rad):
            q=(p[0]+rr*math.cos(math.radians(a)),p[1]+rr*math.sin(math.radians(a)))
            if H(*q)>hb+0.3: best,hb=q,H(*q)
    return best
def bend(ctrl,seg=40.0,wob=9.0):
    out=[ctrl[0]]
    for a,b in zip(ctrl[:-1],ctrl[1:]):
        L=max(1e-6,math.dist(a,b)); n=max(1,int(math.ceil(L/seg))); ux,uz=(b[0]-a[0])/L,(b[1]-a[1])/L
        for i in range(1,n+1):
            o=float(rng.uniform(-wob,wob)) if i<n else 0.0; t=i/n
            out.append((a[0]+(b[0]-a[0])*t-uz*o,a[1]+(b[1]-a[1])*t+ux*o))
    return out
def ridge(ctrl,libs,pocket,role,foot_every=None,thick=0.3,hr=(0.85,1.25),yr=(0.8,1.3),rise=True,jit=3.0):
    newgrp()
    ctrl=[onrise(p) for p in ctrl] if rise else ctrl
    pts=bend(ctrl); st=0.0; nf=foot_every or 1e9
    for a,b in zip(pts[:-1],pts[1:]):
        L=max(1e-6,math.dist(a,b)); ux,uz=(b[0]-a[0])/L,(b[1]-a[1])/L; base=math.atan2(-uz,ux); s=0.0
        while s<L:
            lib=libs[int(rng.integers(len(libs)))]; h=float(rng.uniform(*hr)); y=float(rng.uniform(*yr)); ln=LIB[lib][1][0]*h
            if st+s>nf: s+=float(rng.uniform(6,8)); nf+=foot_every*float(rng.uniform(0.7,1.3)); continue
            c=s+ln*0.4; off=float(rng.uniform(-jit,jit))
            pc(a[0]+ux*c-uz*off,a[1]+uz*c+ux*off,base+math.radians(float(rng.uniform(-30,30))),lib,h,y,pocket=pocket,role=role)
            if rng.uniform()<thick:
                o2=float(rng.choice([-1,1]))*float(rng.uniform(9,16))
                pc(a[0]+ux*c-uz*o2,a[1]+uz*c+ux*o2,base+math.radians(float(rng.uniform(-40,40))),libs[int(rng.integers(len(libs)))],pocket=pocket,role=role)
            s+=ln*float(rng.uniform(0.5,0.7))
        st+=L
def cluster(cx,cz,rad,n,libs,pocket,role,sp=12.0,hr=(0.75,1.2),yr=(0.9,1.4)):
    k=0;t=0
    while k<n and t<n*40:
        t+=1; a=float(rng.uniform(0,2*math.pi)); r=rad*math.sqrt(float(rng.uniform())); x,z=cx+r*math.cos(a),cz+r*math.sin(a)
        if any(math.hypot(x-q['x'],z-q['z'])<sp for q in P[-400:]): continue
        newgrp()
        if pc(x,z,float(rng.uniform(0,6.28)),libs[int(rng.integers(len(libs)))],h=float(rng.uniform(*hr)),y=float(rng.uniform(*yr)),pocket=pocket,role=role): k+=1
def stack(x,z,pocket,role,tiers=2):
    newgrp()
    ok=False
    for k in range(int(rng.integers(2,4))):
        a=float(rng.uniform(0,2*math.pi)); rr=float(rng.uniform(2,7))
        ok|=pc(x+rr*math.cos(a),z+rr*math.sin(a),float(rng.uniform(0,6.28)),CL[k%3],h=float(rng.uniform(0.75,1.0)),pocket=pocket,role=role)
    if ok:
        for t in range(1,tiers): pc(x+float(rng.uniform(-3,3)),z+float(rng.uniform(-3,3)),float(rng.uniform(0,6.28)),'brow' if t==1 else 'stair',h=0.85,dy=9.0*t,pocket=pocket,role=role)
    return ok
G=math.atan2(1,1)   # NW-SE wind grain (toward SE)
def ang(): return G+math.radians(float(rng.uniform(-25,25)))

# ---- 1) the split masses (one per R1 route pair), each in its pocket's character
for m in R1['split_masses']:
    cx,cz,room,pk=m['x'],m['z'],m['room_for_mass_m'],m['pocket']; R=min(160.0,max(60.0,room*0.5))
    if pk=='A':    # A = open Salt Pan ground: only a low broken shelf (keel 2.6-3.4 m, under the 4 m standing-layer line), bending, with gaps
        a=ang(); ux,uz=math.cos(a),math.sin(a)
        ctrl=[(cx-ux*R*1.6+float(rng.uniform(-20,20)),cz-uz*R*1.6),(cx,cz),(cx+ux*R*1.6,cz+uz*R*1.6+float(rng.uniform(-20,20)))]
        ridge(ctrl,['keel'],pk,'shelf',foot_every=45,thick=0.15,hr=(0.9,1.3),yr=(0.68,0.9),rise=False,jit=1.5)
    elif pk=='B':  # B = layered rock: a bent spine + a dense rock fill (tanks go round, foot goes through)
        a=ang(); ux,uz=math.cos(a),math.sin(a)
        ridge([(cx-ux*R,cz-uz*R),(cx+uz*R*0.3,cz-ux*R*0.3),(cx+ux*R,cz+uz*R)],CL+OC,pk,'split_mass',foot_every=60,thick=0.5)
        cluster(cx,cz,R,int(R*R/260),OC,pk,'split_fill',sp=14)
    elif pk=='C':  # C = canyon: two converging ridges (a V opening toward Anvil) + rubble in the mouth
        to=math.atan2(-cz,-cx); 
        for s_ in (-1,1):
            a=to+s_*math.radians(28); ridge([(cx-math.cos(to)*R*0.8,cz-math.sin(to)*R*0.8),(cx+math.cos(a)*R*0.9,cz+math.sin(a)*R*0.9),(cx+math.cos(a)*R*1.6,cz+math.sin(a)*R*1.6)],CL,pk,'canyon_ridge',foot_every=80,thick=0.45)
        cluster(cx,cz,R*0.8,int(R*R/260),OC+['keel'],pk,'canyon_rubble',sp=15)
    elif pk=='D':  # D = the butte grown out: irregular fins on the wind grain with foot cuts, and a rock maze between them
        for k in range(3):
            a=ang(); o=(float(rng.uniform(-R*0.6,R*0.6)),float(rng.uniform(-R*0.6,R*0.6))); L=float(rng.uniform(R*0.9,R*1.5))
            ridge([(cx+o[0]-math.cos(a)*L/2,cz+o[1]-math.sin(a)*L/2),(cx+o[0]+math.cos(a)*L/2,cz+o[1]+math.sin(a)*L/2)],CL,pk,'butte_fin',foot_every=50,thick=0.5)
        cluster(cx,cz,R,int(R*R/260),['saddle','keel','stair'],pk,'rock_maze',sp=13,hr=(0.7,1.1),yr=(1.0,1.5))
    else:          # E = loosest: wreck-field rubble and raised posts (hull art owed: rock stand-ins)
        for k in range(3):
            a=float(rng.uniform(0,2*math.pi)); rr=float(rng.uniform(0,R*0.7)); stack(cx+rr*math.cos(a),cz+rr*math.sin(a),pk,'post')
        cluster(cx,cz,R,int(R*R/700),OC+['keel'],pk,'wreck_rubble',sp=22)
# ---- 2) every vehicle route pinch built 40-60 m wide as STAGGERED posts on the bend (one side earlier, the other later along the lane, so
#      the lane bends between them and you cannot see straight through), each pinch with its own look; never under 28 m.
#      Butte Gate (D1/D2 through the gap north of the south butte): 60 m (terrain ruling 19:53Z).
PINCH=True
LT={k:cKDTree(dens(v)) for k,v in LANES.items()}
def cornerd(x,z,yaw,lib,h,T):
    d=LIB[lib][1]; c,s=math.cos(yaw),math.sin(yaw)
    return min(T.query((x+kx*c+kz*s,z-kx*s+kz*c))[0] for kx in (-d[0]*h/2,-d[0]*h/4,0,d[0]*h/4,d[0]*h/2) for kz in (-d[2]*h/2,d[2]*h/2))
def fitpost(cx,cz,nx,nz,o,yaw,lib,h,want,T):
    # push a post out along the lane normal until its nearest footprint corner is `want` m off its own lane centre (yaw turns the long rock)
    d=LIB[lib][1]; c,s=math.cos(yaw),math.sin(yaw)
    for _ in range(8):
        x,z=cx+nx*o,cz+nz*o
        m=min(T.query((x+kx*c+kz*s,z-kx*s+kz*c))[0] for kx in (-d[0]*h/2,0,d[0]*h/2) for kz in (-d[2]*h/2,d[2]*h/2))
        if abs(m-want)<0.5: break
        o+=want-m
    return x,z
LOOKS=[(CL,(0.8,1.0),(0.8,1.1)),(['stair','saddle'],(0.9,1.2),(1.1,1.4)),(['flute','stair'],(0.85,1.05),(0.9,1.3)),(['ramp','keel'],(0.8,1.0),(0.8,1.2)),(['brow','saddle'],(0.8,1.1),(0.9,1.2))]
def looklibs(look):
    # R1 v3 post looks -> existing DFB-01 meshes (no new art): slabs/blocks = stair+saddle, fins/spires/pillars = flute+keel,
    # buttress/dome/arch/overhang = brow+ramp, hull/wreck stand-ins = ramp+keel (hull stand-in, as the callouts), boulders/cairns = saddle+keel
    l=look.lower()
    if any(w in l for w in ('hull','wreck','engine','spar','rib','strut','wing')): return ['ramp','keel'],(0.7,0.95),(0.6,0.9)
    if any(w in l for w in ('buttress','dome','arch','overhang','lip')): return ['brow','ramp'],(0.8,1.0),(0.85,1.0)
    if any(w in l for w in ('fin','spire','pillar','needle','post','column','spur','standing')): return ['flute','keel'],(0.8,1.0),(0.9,1.0)
    if any(w in l for w in ('slab','plate','shelf','block','ledge','step','ridge')): return ['stair','saddle'],(0.85,1.0),(0.85,1.0)
    return ['saddle','keel','stair'],(0.85,1.0),(0.85,1.0)
def buildpost(px,pz,lane,W,look,pocket,role,n,fr=12.0):
    # piece 0 sits on the R1 post spot; the others within its footprint radius. Each keeps its nearest corner >= W/2 off its own lane,
    # >= 29 m off every other vehicle lane (60 m strips stay open) and >= 3 m off foot paths
    T=LT[lane]; D=dens(LANES[lane]); k=int(T.query((px,pz))[1])
    a,b=D[max(0,k-8)],D[min(len(D)-1,k+8)]; L=max(1e-6,math.dist(a,b)); ux,uz=(b[0]-a[0])/L,(b[1]-a[1])/L
    cx,cz=D[k]; side=1 if (ux*(pz-cz)-uz*(px-cx))>0 else -1; nx,nz=-uz*side,ux*side
    libs,hr,yr=looklibs(look); newgrp(); placed=0
    # nudge the post spot along its lane (<= 40 m) and outward (<= 10 m) until piece 0 clears foot paths and other lanes (R1 spot first)
    lib0=libs[0]; h0=hr[1]; yaw0=math.atan2(-uz,ux); best=None
    for pull in (True,False):
     if best: break
     for al in (0,8,-8,16,-16,24,-24,32,-32,40,-40):
        for out in (0,5,10):
            x,z=px+ux*al+nx*out,pz+uz*al+nz*out
            if cornerd(x,z,yaw0,lib0,h0,T)<W/2-1.5 or (pull and cornerd(x,z,yaw0,lib0,h0,T)>W/2+3): x,z=fitpost(cx+ux*al,cz+uz*al,nx,nz,math.hypot(x-cx-ux*al,z-cz-uz*al),yaw0,lib0,h0,W/2+0.5+out,T)
            if math.hypot(x-px,z-pz)<=45 and cornerd(x,z,yaw0,lib0,h0,TV)>=min(W/2,29.0)-1.5 and cornerd(x,z,yaw0,lib0,h0,TF)>=3.5 and clear(x,z,half(lib0,h0)): best=(x,z); break
        if best: break
    if best: px,pz=best
    for j in range(n):
        lib=libs[j%len(libs)]; h=float(rng.uniform(*hr)); y=float(rng.uniform(*yr))
        yaw=math.atan2(-uz,ux)+math.radians(float(rng.uniform(-20,20)))
        ox,oz=(0.0,0.0) if j==0 else (float(rng.uniform(-fr,fr))*ux+nx*float(rng.uniform(0,fr)),float(rng.uniform(-fr,fr))*uz+nz*float(rng.uniform(0,fr)))
        x,z=px+ox,pz+oz
        if cornerd(x,z,yaw,lib,h,T)<W/2-1.5:
            x,z=fitpost(x-nx*0,z-nz*0,nx,nz,0.0,yaw,lib,h,W/2+0.5,T) if False else fitpost(cx,cz,nx,nz,math.hypot(x-cx,z-cz),yaw,lib,h,W/2+0.5,T)
        co=cornerd(x,z,yaw,lib,h,TV); cf=cornerd(x,z,yaw,lib,h,TF)
        if math.hypot(x-px,z-pz)<=fr+20 and co>=min(W/2,29.0)-1.5 and cf>=3.0 and pc(x,z,yaw,lib,h,y,pocket=pocket,role=role): placed+=1
        elif os.environ.get('RS_WHY'): print('WHY',lane,j,'own %.1f any %.1f want %.1f foot %.1f'%(cornerd(x,z,yaw,lib,h,T),co,W/2-1.5,cf),'tor %.0f'%min(math.hypot(x-a_,z-b_) for a_,b_ in TORS),'r %.0f'%math.hypot(x,z),'A' if inA(x,z) else '')
    return placed
POSTLOG=[]
for r in R1['routes']:
    if r['mode']!='vehicle' or 'pinch' not in r or r['pinch'].get('gate_posts') or (r['id'] in HEAVY and 'Heavy' in r['pinch'].get('name','')): continue   # B1 Kilo Neck: tors T1 + T3 are the posts (19:38Z)
    p=r['pinch']; W=float(p.get('gap_m') or p['design_width_m'][0]); nA=1 if r['pocket']=='A' else 3
    if r['id'] in HEAVY: W=78.0   # the heavy lane's own pinch is built at heavy width too, or the 50 m pinch would shut it to Beetle-size movers
    for q in p.get('posts',[]): POSTLOG.append((r['id'],p['name'],W,buildpost(q['x'],q['z'],r['id'],W,p.get('look',''),r['pocket'],'pinch',nA,float(q.get('footprint_radius_m',12)))))
GATEPOST[0]=True
for g in R1.get('heavy_gates',[]):
    W=float(g['design_width_m'][0]); ln=g['route'] if 'route' in g else 'HEAVY_'+g['pocket']; pk=g.get('pocket') or [r for r in R1['routes'] if r['id']==g['route']][0]['pocket']
    for q in g['posts']: POSTLOG.append((ln,g['name'],W,buildpost(q['x'],q['z'],ln,W,g.get('look','buttress'),pk,'heavy_post',3,float(q.get('footprint_radius_m',14)))))
GATEPOST[0]=False
print('POSTS', ' '.join('%s:%d' % (a,n) for a,_,_,n in POSTLOG))
for xi,xl in enumerate(XL):
    pl=[tuple(p) for p in xl['pts']]; p={'x':xl['pinch'][0],'z':xl['pinch'][1]}
    k=int(np.argmin([math.hypot(q[0]-p['x'],q[1]-p['z']) for q in pl])); a,b=pl[max(0,k-1)],pl[min(len(pl)-1,k+1)]
    L=max(1e-6,math.dist(a,b)); ux,uz=(b[0]-a[0])/L,(b[1]-a[1])/L; W=float(xl.get('w',50)); libs,hr,yr=LOOKS[(xi+2)%len(LOOKS)]; st=float(rng.uniform(30,55))
    for s_ in (-1,1):
        for along in ((-st-14,-st,-st+14) if s_<0 else (st-14,st,st+14)):
            lib=libs[int(rng.integers(len(libs)))]; h=float(rng.uniform(hr[0],min(1.0,hr[1]))); dep=LIB[lib][1][2]*h
            o=W/2+dep/2+float(rng.uniform(0,4)); yaw=math.atan2(-uz,ux)+math.radians(float(rng.uniform(-15,15)))
            x,z=fitpost(p['x']+ux*along,p['z']+uz*along,-uz*s_,ux*s_,o,yaw,lib,h,W/2+float(rng.uniform(0,3)),cKDTree(dens(pl)))
            if cornerd(x,z,yaw,lib,h,TV)>=W/2-1.5:
                pc(x,z,yaw,lib,h,float(rng.uniform(min(yr[0],0.95),1.0)),pocket=xl.get('pocket',''),role='pinch_xlane')
PINCH=False
# ---- 2a) REFILL 30 condition 1 (21:40Z): grow the split masses between route pairs along the 1 km band so the tank-passable share of the
#      1,000 m arc is <= 0.60. Pieces sit across the r 1,000 m line with a slow radial wobble, long side along the band, and every piece keeps
#      the normal rules (lanes 36 m + piece, foot paths, heavy gates/Beetle lines, tors, pads). Pocket A is left out (open vehicle sector).
if TX.get('arcfill'):
    AR=float(TX.get('arcr',1000)); WOB=float(TX.get('arcwob',6)); placed=0
    def secname(g): return 'A' if 225<=g<315 else 'B' if (g>=315 or g<30) else 'C' if g<80 else 'D' if g<140 else 'E'
    s_=0.0; Ltot=2*math.pi*AR; newgrp()
    while s_<Ltot:
        a=s_/AR; g=math.degrees(a)%360; pk=secname(g)
        if pk=='A' or pk in TX.get('arcskip',[]): s_+=4.0; newgrp(); continue
        r=AR+WOB*math.sin(s_/90.0)+float(rng.uniform(-1.5,1.5)); x,z=r*math.cos(a),r*math.sin(a)
        yaw=math.atan2(-math.cos(a),-math.sin(a))+math.radians(float(rng.uniform(-8,8)))
        ok=False
        for lib in ([CL[int(rng.integers(0,3))]]+['stair','saddle','keel']):
            h=float(rng.uniform(0.85,1.15)); y=float(rng.uniform(0.75,1.1)) if lib in CL else float(rng.uniform(0.9,1.3))
            hl=0.5*LIB[lib][1][0]*h
            xx,zz=(AR+WOB*math.sin((s_+hl)/90.0))*math.cos((s_+hl)/AR),(AR+WOB*math.sin((s_+hl)/90.0))*math.sin((s_+hl)/AR)
            if pc(xx,zz,yaw,lib,h,y,pocket=pk,role='mass_grow'):
                s_+=2*hl*0.9 if lib in CL else 2*hl*0.85; ok=True; placed+=1; break
        if not ok: s_+=4.0
        if placed%int(TX.get('arcgrp',4))==0: newgrp()
    print('MASS GROW pieces on the 1 km band: %d' % placed)
# ---- 2b) Beetle screens (AA1 ruling 20:17Z: C and D stay closed to Beetle-size movers): a staggered broken line of cliff pieces across an
#      open gap a scarab-grid walker used, gaps 22-34 m edge to edge (tank radius 4.5 m and Locust 6 m pass, the 24 m scarab radius does not)
for sc in TX.get('screens',[]):
    (ax_,az_),(bx_,bz_)=sc[:2]; L=math.dist((ax_,az_),(bx_,bz_)); ux,uz=(bx_-ax_)/L,(bz_-az_)/L; s_=0.0; k=0; newgrp()
    pk=sc[2] if len(sc)>2 else 'D'
    while s_<L:
        lib=CL[k%3]; h=float(rng.uniform(0.85,1.0)); ln=LIB[lib][1][0]*h; c=s_+ln/2; off=(10 if k%2 else -10)+float(rng.uniform(-3,3))
        newgrp(); pc(ax_+ux*c-uz*off,az_+uz*c+ux*off,math.atan2(-uz,ux)+math.radians(float(rng.uniform(-20,20))),lib,h,float(rng.uniform(0.9,1.1)),pocket=pk,role='beetle_screen')
        s_+=ln*0.9+float(rng.uniform(22,30)); k+=1
# ---- 2c) REFILL 30 condition 2: the NW sight wall (was 4 fins on one straight 450 m line) becomes 3 staggered clumps with a bend:
#      clumps ~170 m apart, the middle one pushed 60 m off the old line; each clump 4-5 pieces at mixed turns inside ~20 m (no straight run)
if TX.get('nwclumps'):
    for (cx,cz) in TX['nwclumps']:
        newgrp(); k=0; t=0
        while k<int(TX.get('nwn',5)) and t<200:
            t+=1; a=float(rng.uniform(0,2*math.pi)); rr=0 if k==0 else float(rng.uniform(8,20))
            lib=CL[int(rng.integers(0,3))] if k<3 else OC[int(rng.integers(0,3))]
            if pc(cx+rr*math.cos(a),cz+rr*math.sin(a),float(rng.uniform(0,6.28)),lib,h=float(rng.uniform(0.8,1.05)),y=float(rng.uniform(0.85,1.2)),pocket='A',role='sight_clump'): k+=1
# ---- 3) every proposed callout gets its piece
for c in R1['callouts_proposed']:
    newgrp()
    if c['type']=='low shelf piece':   # v3 pocket A callouts: one low shelf piece (under the 4 m standing-layer line)
        pc(c['x'],c['z'],float(rng.uniform(0,6.28)),'stair',h=float(rng.uniform(0.85,1.0)),y=float(rng.uniform(0.35,0.5)),pocket=c['pocket'],role='callout_low_shelf'); continue
    if c['type']=='tor': stack(c['x'],c['z'],c['pocket'],'callout_tor',tiers=2)
    elif c['type']=='pedestal rock':
        if c['pocket']=='A':   # A stays open vehicle ground: a pedestal is one narrow standing keel (not a standing layer)
            pc(c['x'],c['z'],float(rng.uniform(0,6.28)),'keel',h=float(rng.uniform(0.9,1.1)),y=float(rng.uniform(1.4,1.7)),pocket='A',role='callout_pedestal'); continue
        if pc(c['x'],c['z'],float(rng.uniform(0,6.28)),'saddle',h=float(rng.uniform(0.85,1.05)),pocket=c['pocket'],role='callout_pedestal'):
            pc(c['x']+float(rng.uniform(-2,2)),c['z']+float(rng.uniform(-2,2)),float(rng.uniform(0,6.28)),'keel',h=0.9,y=float(rng.uniform(1.3,1.6)),dy=4.0,pocket=c['pocket'],role='callout_pedestal')
    else: pc(c['x'],c['z'],float(rng.uniform(0,6.28)),'ramp',h=float(rng.uniform(0.6,0.8)),y=float(rng.uniform(0.45,0.6)),pocket=c['pocket'],role='callout_hull_standin')
# ---- 4) pocket texture (standable outcrops) round each pocket's masses, lanes kept clear; open ground kept between pockets
cent={}
for m in R1['split_masses']: cent.setdefault(m['pocket'],[]).append((m['x'],m['z']))
for pk,pts in cent.items():
    n=int(TX.get(pk,0))
    if n<=0: continue
    per=max(1,n//len(pts))
    for (x,z) in pts: cluster(x,z,float(TX.get('rad',260)),per,OC,pk,'texture',sp=float(TX.get('sp',22)))
for (x,z,n,pk) in TX.get('xtex',[]):   # extra texture spots (D second level + the D/E seam the Beetle-size walkers used)
    cluster(x,z,float(TX.get('xrad',220)),int(n),OC,pk,'texture',sp=float(TX.get('sp',22)))
# ---- 4b) sight fins: narrow standing keels (one side < 6 m: not a standing layer) spread over the ring outside the Salt Pan, >= 100 m apart
nf=int(TX.get('fins',0)); k=0; t=0
while k<nf and t<nf*60:
    t+=1; r=math.sqrt(float(rng.uniform(400**2,1980**2))); b=float(rng.uniform(0,2*math.pi)); x,z=r*math.cos(b),r*math.sin(b)
    if math.hypot(x,z+800)<650: continue
    if any(math.hypot(x-q['x'],z-q['z'])<100 for q in P): continue
    newgrp()
    if pc(x,z,float(rng.uniform(0,6.28)),'keel',h=float(rng.uniform(0.9,1.12)),y=float(rng.uniform(1.3,1.6)),pocket='edge',role='fin'): k+=1
# ---- 4c) aimed sight fins (q1 F6, 21:37Z): greedy keels where the most long (> 400 m) clear rays of the q1 sightline sample cross in their
#      first 400 m; same keep rules as every piece (lanes, foot paths, heavy gates + Beetle lines, Y1/AA1 Beetle lanes, ring-edge entries, A spacing)
if TX.get('sightrays'):
    RY=np.array([(r[2],r[3],math.cos(r[4]),math.sin(r[4])) for r in json.load(open(TX['sightrays'])) if r[5]>400])
    alive=np.ones(len(RY),bool); ns=int(TX.get('sightn',0)); placed=0; HIT=float(TX.get('sighthit',3.5))
    cand=np.array([(x,z) for x in range(-2000,2001,12) for z in range(-2000,2001,12) if 320<math.hypot(x,z)<1990 and (not TX.get('sightsec') or (lambda g: (140<=g<225) if TX['sightsec']=='E' else True)(math.degrees(math.atan2(z,x))%360))],float)
    def hits(px,pz):
        dx=px-RY[:,0]; dz=pz-RY[:,1]; t=dx*RY[:,2]+dz*RY[:,3]; pe=np.abs(-dx*RY[:,3]+dz*RY[:,2])
        return alive&(t>8)&(t<398)&(pe<HIT)
    sc=np.zeros(len(cand),int)
    for i,(px,pz) in enumerate(cand): sc[i]=hits(px,pz).sum()
    tried=np.zeros(len(cand),bool)
    while placed<ns and alive.any():
        i=int(np.argmax(np.where(tried,-1,sc))); tried[i]=True
        if sc[i]<int(TX.get('sightmin',3)): break
        px,pz=cand[i]; hm=hits(px,pz)
        if hm.sum()!=sc[i]: sc[i]=hm.sum(); tried[i]=False; continue
        if any(math.hypot(px-q['x'],pz-q['z'])<float(TX.get('sightsp',30)) for q in P): continue
        u=RY[hm][:,2:].mean(0); yaw=math.atan2(u[1],u[0])   # keel long side across the rays it cuts
        newgrp()
        if pc(px,pz,yaw,'keel',h=float(rng.uniform(0.9,1.1)),y=float(rng.uniform(1.3,1.6)),pocket='edge',role='sight_fin_aimed'):
            alive&=~hm; placed+=1
            near=np.hypot(cand[:,0]-px,cand[:,1]-pz)<400
            for j in np.flatnonzero(near&~tried): sc[j]=hits(*cand[j]).sum()
    print('AIMED SIGHT FINS %d placed, long rays cut (est.) %d of %d' % (placed,int((~alive).sum()),len(RY)))
# ---- 5) the NW sight wall as 4 staggered fins
if not TX.get('nwclumps'):
  for (x,z) in ((-1060,-990),(-1180,-1080),(-1300,-1200),(-1410,-1300)):
    ridge([(x-45,z-30+float(rng.uniform(-15,15))),(x+45,z+30)],CL,'A','sight_fin',thick=0.3,rise=False)
# ---- 6) body budget (ruling 20:01Z): rock bodies within 300 m of any spot (today's rocks + these) stay <= BUDGET; thin the lowest-priority
#      pieces (texture, fill, maze, rubble, edge fins) nearest each hot spot first; pinches, callouts, ridges, fins and the shelf stay
BUDGET=int(TX.get('budget',400))
BASE=[q for q in json.load(open(os.environ.get('RS_BASEPROPS','/root/w/rsw/data/v68/ridgefix/props.json')))['props'] if q.get('nav') and q.get('mesh')]
TB=cKDTree([(q['x'],q['z']) for q in BASE]); LOW={'texture':0,'split_fill':1,'rock_maze':1,'canyon_rubble':1,'wreck_rubble':1,'fin':2}
grid=[(x,z) for x in range(-2100,2101,50) for z in range(-2100,2101,50)]
basecount=np.array([len(TB.query_ball_point(g,300)) for g in grid])
for it in range(40):
    T=cKDTree([(q['x'],q['z']) for q in P]); cnt=basecount+np.array([len(v) for v in T.query_ball_point(grid,300)])
    k=int(np.argmax(cnt))
    if cnt[k]<=BUDGET: break
    g=grid[k]; idx=[i for i in T.query_ball_point(g,300) if P[i]['role'] in LOW and P[i]['dy']==0]
    idx.sort(key=lambda i:(LOW[P[i]['role']],-math.hypot(P[i]['x']-g[0],P[i]['z']-g[1])))
    drop=set(idx[:int(cnt[k]-BUDGET)+5])
    if not drop: break
    P=[q for i,q in enumerate(P) if i not in drop]
T=cKDTree([(q['x'],q['z']) for q in P]); cnt=basecount+np.array([len(v) for v in T.query_ball_point(grid,300)])
print('BODY BUDGET max within 300 m: %d (budget %d, today %d)' % (cnt.max(),BUDGET,basecount.max()))
if TX.get('arcdiag'):
    import collections; A=collections.Counter(); C=collections.Counter()
    def sec(g): return 'A' if 225<=g<315 else 'B' if (g>=315 or g<30) else 'C' if g<80 else 'D' if g<140 else 'E'
    for k in range(3142):
        a=2*math.pi*k/3142; x,z=1000*math.cos(a),1000*math.sin(a); sct=sec(math.degrees(a)%360); A[sct]+=1
        if clear(x,z,6): C[sct]+=1
    print('ARCDIAG clearable share at r1000 (rad 6):',{k:(A[k],round(C[k]/A[k],3)) for k in sorted(A)}, 'all',round(sum(C.values())/3142,3))
for i,q in enumerate(P): q['id']='RS%04d'%i
with open(OUT,'w') as f:
    f.write('{"_comment": "ringshape_v70 DRAFT 3 pieces (CRV17C RINGSHAPE gen3.py, seed 1703, placed from CRV17C/R1/routes.json v3): five pockets, no rings. dim = drawn size after rv; y is set live from the ground by fps/v70/ringshape/ringshape.gd. Fiction: a video game.",\n "pieces": [\n')
    f.write(',\n'.join('  '+json.dumps(p,separators=(',',':')) for p in P)); f.write('\n ]\n}\n')
from collections import Counter
print(len(P),dict(Counter(p['pocket'] for p in P)),dict(Counter(p['role'] for p in P)))
