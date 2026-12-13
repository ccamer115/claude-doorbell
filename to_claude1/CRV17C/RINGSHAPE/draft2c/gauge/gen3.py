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
VEH=[];FOOT=[];LANES={}
for r in R1['routes']:
    pl=[(p[0],p[1]) for p in r['polyline_xzy']]
    LANES[r['id']]=pl
    (VEH if r['mode']=='vehicle' else FOOT).extend(dens(pl))
TV=cKDTree(VEH); TF=cKDTree(FOOT)
TORS=[(t['x'],t['z']) for t in R1['b_gate_posts']]+[(R1['tor_T5_moved']['x'],R1['tor_T5_moved']['z'])]
TORS+= [(-1460,-1180),(-1580,-940),(-1620,-660),(-540,60),(-1540,1060),(1018,-1182)]   # the other F5 tors (T2,T6,T7,T4,T8) + T5's old spot
PADS=[(0,-800,250+30),(-640,640,120+30),(-544,-544,40+30),(0,0,300+30)]
P=[]; PINCH=False; GRID={}
def half(lib,h): d=LIB[lib][1]; return 0.5*math.hypot(d[0]*h,d[2]*h)
def clear(x,z,rad):
    if not PINCH and TV.query((x,z))[0]<30+6+rad*0.6: return False
    if TF.query((x,z))[0]<6+rad*0.6: return False
    if any(math.hypot(x-a,z-b)<25+rad*0.5 for a,b in TORS): return False
    if any(math.hypot(x-a,z-b)<r for a,b,r in PADS): return False
    # Titan Beetle keep-out (Y1 20:11Z): beetles spawn on r 475 m at game angles 355-95 deg (the Spire arc) and drive straight in with no nav;
    # nothing inside r 525 m in that arc (50 m off the spawn ring, and their straight 48 m lanes to the pad stay clear)
    bb=(math.degrees(math.atan2(z,x))+360)%360
    if (bb>=355 or bb<=95) and math.hypot(x,z)<525+rad*0.6: return False
    return math.hypot(x,z)<=2000
def pc(x,z,yaw,lib,h=None,y=None,dy=0.0,pocket='',role=''):
    mesh,d=LIB[lib]
    h=round(float(rng.uniform(0.8,1.25)) if h is None else h,3); y=round(float(rng.uniform(0.8,1.3)) if y is None else y,3)
    if dy==0 and not clear(x,z,half(lib,h)): return False
    gk=(int(x//60),int(z//60)); near=[q for dx in (-1,0,1) for dz in (-1,0,1) for q in GRID.get((gk[0]+dx,gk[1]+dz),[])]
    for _ in range(16):
        if not any(q['mesh']==mesh and math.hypot(q['x']-x,q['z']-z)<60 and abs(q['rv']['h']-h)<0.03*h and abs(q['rv']['y']-y)<0.03*y
                   and abs((q['yaw']-yaw+math.pi)%(2*math.pi)-math.pi)<math.radians(6) for q in near): break
        yaw+=math.radians(23)
    P.append({'id':'RS%04d'%len(P),'pocket':pocket,'role':role,'mesh':mesh,'x':round(x,2),'z':round(z,2),'yaw':round(yaw,4),
              'dim':[round(d[0]*h,3),round(d[1]*y,3),round(d[2]*h,3)],'nav':True,'kind':'rock','dy':round(dy,2),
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
        if pc(x,z,float(rng.uniform(0,6.28)),libs[int(rng.integers(len(libs)))],h=float(rng.uniform(*hr)),y=float(rng.uniform(*yr)),pocket=pocket,role=role): k+=1
def stack(x,z,pocket,role,tiers=2):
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
LOOKS=[(CL,(0.8,1.0),(0.8,1.1)),(['stair','saddle'],(0.9,1.2),(1.1,1.4)),(['flute','stair'],(0.85,1.05),(0.9,1.3)),(['ramp','keel'],(0.8,1.0),(0.8,1.2)),(['brow','saddle'],(0.8,1.1),(0.9,1.2))]
for qi,r in enumerate(R1['routes']):
    if r['mode']!='vehicle' or 'pinch' not in r: continue
    p=r['pinch']; pl=LANES[r['id']]; k=int(np.argmin([math.hypot(q[0]-p['x'],q[1]-p['z']) for q in pl])); a,b=pl[max(0,k-3)],pl[min(len(pl)-1,k+3)]
    L=max(1e-6,math.dist(a,b)); ux,uz=(b[0]-a[0])/L,(b[1]-a[1])/L
    W=60.0 if r['id'][:2] in ('D1','D2') else float(rng.uniform(44,56))
    libs,hr,yr=LOOKS[qi%len(LOOKS)]; st=float(rng.uniform(30,55))
    for s_ in (-1,1):
        for along in ((-st-14,-st,-st+14) if s_<0 else (st-14,st,st+14)):
            lib=libs[int(rng.integers(len(libs)))]; h=float(rng.uniform(*hr)); dep=LIB[lib][1][2]*h
            o=s_*(W/2+dep/2+float(rng.uniform(0,4)))
            x=p['x']+ux*along-uz*o; z=p['z']+uz*along+ux*o
            if TV.query((x,z))[0]>=W/2+dep/2-1:
                pc(x,z,math.atan2(-uz,ux)+math.radians(float(rng.uniform(-15,15))),lib,h,float(rng.uniform(*yr)),pocket=r['pocket'],role='pinch')
PINCH=False
# ---- 3) every proposed callout gets its piece
for c in R1['callouts_proposed']:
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
# ---- 4b) sight fins: narrow standing keels (one side < 6 m: not a standing layer) spread over the ring outside the Salt Pan, >= 100 m apart
nf=int(TX.get('fins',0)); k=0; t=0
while k<nf and t<nf*60:
    t+=1; r=math.sqrt(float(rng.uniform(400**2,1980**2))); b=float(rng.uniform(0,2*math.pi)); x,z=r*math.cos(b),r*math.sin(b)
    if math.hypot(x,z+800)<650: continue
    if any(math.hypot(x-q['x'],z-q['z'])<100 for q in P): continue
    if pc(x,z,float(rng.uniform(0,6.28)),'keel',h=float(rng.uniform(0.9,1.12)),y=float(rng.uniform(1.3,1.6)),pocket='edge',role='fin'): k+=1
# ---- 5) the NW sight wall as 4 staggered fins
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
for i,q in enumerate(P): q['id']='RS%04d'%i
with open(OUT,'w') as f:
    f.write('{"_comment": "ringshape_v70 DRAFT 2 pieces (CRV17C RINGSHAPE gen3.py, seed 1703, placed from CRV17C/R1/routes.json v2): five pockets, no rings. dim = drawn size after rv; y is set live from the ground by fps/v70/ringshape/ringshape.gd. Fiction: a video game.",\n "pieces": [\n')
    f.write(',\n'.join('  '+json.dumps(p,separators=(',',':')) for p in P)); f.write('\n ]\n}\n')
from collections import Counter
print(len(P),dict(Counter(p['pocket'] for p in P)),dict(Counter(p['role'] for p in P)))
