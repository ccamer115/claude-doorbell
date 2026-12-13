# ringshape_v70 mass generator (CRV17C RINGSHAPE, refill 16 step 2): writes data/v70/ringshape/pieces.json
# Every piece = an existing Astra DFB-01 R1 rock mesh with its own size (h, y), tilt (<= 8 deg about a level axis) and turn (yaw).
# Bearings: 0 = east (+x), 90 = south (+z), 180 = west, 270 = north. Fiction: a video game.
import json, math, sys
import numpy as np
OUT=sys.argv[1]
rng=np.random.default_rng(170)
LIB={'ramp':('dfb_rock_cliff_ramp_R1',[35,11.84,14.01]),'flute':('dfb_rock_cliff_flute_R1',[30,11.5,14.22]),'brow':('dfb_rock_cliff_brow_R1',[25,11.91,13.27]),
     'stair':('dfb_rock_outcrop_stair_R1',[20,7,9]),'saddle':('dfb_rock_outcrop_saddle_R1',[15,5.5,8]),'keel':('dfb_rock_outcrop_keel_R1',[10,3.8,5])}
P=[]
# keep clear of the ringtor tors (T1/T3 are pocket B's gate posts, terrain ruling 19:38Z) and of T5's new zone (bearing 15-25, 1.2-1.5 km)
TORS=[(t['x'],t['z']) for t in json.load(open(sys.argv[4]))['tors']] if len(sys.argv)>4 else []
def clear(x,z):
    if any(math.hypot(x-a,z-b)<45 for a,b in TORS): return False
    bb=(math.degrees(math.atan2(z,x))+360)%360; rr=math.hypot(x,z)
    if 12<=bb<=28 and 1150<=rr<=1550: return False
    # the 16 ring-edge entry points the waves come in by stay open (120 m)
    return all(math.hypot(x-1990*math.cos(math.radians(a)),z-1990*math.sin(math.radians(a)))>=120 for a in range(0,360,45)) and \
           all(math.hypot(x-1990*math.cos(math.radians(a+22.5)),z-1990*math.sin(math.radians(a+22.5)))>=120 for a in range(0,360,45))
def pc(x,z,yaw,lib,h=None,y=None,tilt=None,dy=0.0,pocket='',role=''):
    if not clear(x,z): return
    mesh,d=LIB[lib]
    h=round(float(rng.uniform(0.8,1.25)) if h is None else h,3)
    y=round(float(rng.uniform(0.8,1.3)) if y is None else y,3)
    # no copy-paste: a same-mesh piece within 60 m with size and height within 3 % must differ in turn by >= 5 deg (else turn this one 23 deg)
    for _ in range(16):
        if not any(q['mesh']==mesh and math.hypot(q['x']-x,q['z']-z)<60 and abs(q['rv']['h']-h)<0.03*h and abs(q['rv']['y']-y)<0.03*y
                   and abs((q['yaw']-yaw+math.pi)%(2*math.pi)-math.pi)<math.radians(6) for q in P[-400:]): break
        yaw+=math.radians(23)
    tilt=float(rng.uniform(0,8)) if tilt is None else tilt
    ax=float(rng.uniform(0,360))
    P.append({'id':'RS%04d'%len(P),'pocket':pocket,'role':role,'mesh':mesh,'x':round(x,2),'z':round(z,2),'yaw':round(yaw,4),
              'dim':[round(d[0]*h,3),round(d[1]*y,3),round(d[2]*h,3)],'nav':True,'kind':'rock','dy':round(dy,2),
              'rv':{'h':round(h,3),'y':round(y,3),'tilt_deg':round(tilt,2),'axis_deg':round(ax,1)}})
def pol(r,b): a=math.radians(b); return r*math.cos(a),r*math.sin(a)
def line(p0,p1,libs,pocket,role,step=None,jit=4.0,foot_every=None,foot_w=8.0,hr=(0.85,1.25),yr=(0.8,1.3)):
    """a broken mass along p0->p1: overlapping pieces, each turned +-25 deg off the line, pushed +-jit m sideways;
       foot_every: leave a 6-10 m foot gap every so many m (not a vehicle gate)"""
    L=math.dist(p0,p1); ux,uz=(p1[0]-p0[0])/L,(p1[1]-p0[1])/L; base=math.atan2(-uz,ux)
    s=0.0; nextfoot=foot_every if foot_every else 1e9
    while s<L:
        lib=libs[int(rng.integers(len(libs)))]; d=LIB[lib][1]; h=float(rng.uniform(*hr)); y=float(rng.uniform(*yr))
        ln=d[0]*h
        if s+ln*0.5>nextfoot:
            s+=float(rng.uniform(6,8)); nextfoot+=foot_every; continue
        c=s+ln*0.45; off=float(rng.uniform(-jit,jit))
        x=p0[0]+ux*c-uz*off; z=p0[1]+uz*c+ux*off
        pc(x,z,base+math.radians(float(rng.uniform(-25,25))),lib,h,y,pocket=pocket,role=role)
        s+=ln*float(rng.uniform(0.55,0.75))
def arc(r,b0,b1,libs,pocket,role,**kw):
    # chords of ~120 m along the arc (each chord its own broken line)
    tr=math.degrees(12.0/r); b0+=tr; b1-=tr   # trim the overhang of the end pieces so the gate keeps its drawn width
    n=max(1,int(round(abs(b1-b0)*math.pi/180*r/120)))
    bs=np.linspace(b0,b1,n+1)
    for i in range(n):
        rr0=r+float(rng.uniform(-3,3)); rr1=r+float(rng.uniform(-3,3))
        line(pol(rr0,bs[i]),pol(rr1,bs[i+1]),libs,pocket,role,**kw)
def stack(x,z,pocket,role,tiers=2):
    # a gate post / callout pedestal: 2-4 base pieces + 1-2 on top (25-40 m across, 15-25 m tall)
    for k in range(int(rng.integers(2,4))):
        a=float(rng.uniform(0,2*math.pi)); rr=float(rng.uniform(2,9))
        pc(x+rr*math.cos(a),z+rr*math.sin(a),float(rng.uniform(0,2*math.pi)),['flute','ramp','brow'][k%3],pocket=pocket,role=role)
    for t in range(1,tiers):
        pc(x+float(rng.uniform(-4,4)),z+float(rng.uniform(-4,4)),float(rng.uniform(0,2*math.pi)),'brow' if t==1 else 'stair',dy=9.0*t,pocket=pocket,role=role)
spec=json.load(open(sys.argv[2])) if len(sys.argv)>2 and sys.argv[2]!='-' else {}
FS=float(sys.argv[3]) if len(sys.argv)>3 else 150.0
CL=['flute','ramp','brow']; OC=['stair','saddle','stair']
# ---- inner broken ring r ~1000 (gates are what is left open) ----------------------------------------------------------
INNER=spec.get('inner',[[286,350.5,'B'],[353.5,404,'B',],[46.5,94,'C'],[97,149,'D'],[152,204,'E'],[207,255,'E']])
for b0,b1,pk in INNER:
    arc(1000,b0,b1,CL+OC,pk,'inner_mass',foot_every=50,jit=2.5)
# A: one low shelf line across the north, 2.5-3.5 m, 4 segments with 40-50 m vehicle gaps, 2-3 foot notches each
for b0,b1 in spec.get('shelf',[[253,259.9],[262.5,269.4],[272,278.9],[281.5,288.4]]):
    arc(1000,b0,b1,['keel'],'A','shelf',foot_every=40,hr=(0.9,1.3),yr=(0.68,0.9),jit=0.8)
# ---- outer broken ring r ~1400, gates staggered from the inner ones -----------------------------------------------------
OUTER=spec.get('outer',[[300,321,'B'],[323.2,374,'B'],[16.2,64,'C'],[66.2,124,'D'],[126.2,179,'E'],[181.2,240,'E']])
for b0,b1,pk in OUTER: arc(1400,b0,b1,CL+OC,pk,'outer_mass',foot_every=55,jit=2.5)
# ---- radial spurs join the two rings into compartments: each compartment has one outer gate and one inner gate, offset ~30 deg
SPURS=spec.get('spurs',[[300,'B'],[5,'B'],[50,'C'],[100,'D'],[155,'E'],[240,'E']])
for b,pk in SPURS: line(pol(1012,b),pol(1388,b),CL+OC,pk,'spur',foot_every=70,jit=2.5)
# one unbroken sight wall (MAPSTUDY3 pattern 6, Crimson): 550 m of rock with no gap from the outer ring to the ring edge, between A and E
for p0,p1 in spec.get('sightwall',[[pol(1412,239),pol(1960,236)]]): line(p0,p1,CL,'E','sight_wall',foot_every=None,jit=2.0)
GATES=spec.get('gates',[[1000,350.5],[1000,45.2],[1000,95.5],[1000,150.5],[1000,205.5],[1000,260.5],[1000,270.6],[1000,280.2],[1400,322],[1400,15.2],[1400,65.1],[1400,125.1],[1400,180.1]])
# ---- D: the south central mass on the butte foot: 3 rows deep (~80 m), 2 tiers, 2 foot cuts 6-10 m wide -------------------
for rr in (1370,1405,1440):
    line(pol(rr,98),pol(rr,120),CL,'D','central_mass',foot_every=None,jit=3)
for b in np.arange(99,120,3.2):
    x,z=pol(1405+float(rng.uniform(-20,20)),b); pc(x,z,float(rng.uniform(0,6.28)),['brow','flute','stair'][int(rng.integers(3))],dy=10.0,pocket='D',role='central_mass_top')
# ---- B: NE neck from the R1/B spec (posts + belts), C: canyon walls past the Kilo Pelican, E: west mass + pinches + callouts
# B gate posts = ringtor T1 and T3 (terrain ruling 19:38Z): no posts here
for p0,p1 in spec.get('belts',[]):   # B belts: fitted to the R1 full-ring routes when they land (the R1/B draft was stopped 19:18Z)
    line(p0,p1,OC+['keel'],'B','belt',foot_every=70,hr=(0.6,1.2))
# C canyon: two broken walls flanking a ~60 m channel from the plateau foot in past the Kilo Pelican (50 deg, 1.7 km), clear of the 45 deg entry
for p0,p1 in spec.get('canyon',[[pol(1480,53.2),pol(1880,53.6)],[pol(1480,58.0),pol(1880,57.6)]]): line(p0,p1,CL,'C','canyon_wall',foot_every=150)
line(*spec.get('west_mass',[[-1150,-120],[-1080,130]]),CL,'E','west_mass',foot_every=80)
for x,z in spec.get('callouts',[[-296,408],[-452,548],[-1192,236],[-316,-272],[-760,420],[-900,-300]]): stack(x,z,'E','callout',tiers=2)
# ---- infantry-by-texture fields of standable outcrops (>= 4 m tall, both sides >= 6 m) in B, C, D, E; none in A ----------------
FIELD=spec.get('field',{'B':[[315,30],[500,1950],FS*1.2],'C':[[30,80],[500,1950],FS*0.8],'D':[[80,140],[450,1950],FS*0.8],'E':[[140,225],[450,1950],FS*0.9]})
pts=[(p['x'],p['z']) for p in P]
from scipy.spatial import cKDTree
for pk,((b0,b1),(r0,r1),sp) in FIELD.items():
    n=0; tries=0
    span=(b1-b0)%360 or 360
    while tries<20000:
        tries+=1
        b=(b0+float(rng.uniform(0,span)))%360; r=math.sqrt(float(rng.uniform(r0*r0,r1*r1)))
        x,z=pol(r,b)
        if any(math.dist((x,z),pol(gr,gb))<90 for gr,gb in GATES): continue
        t=cKDTree(pts) if pts else None
        if t is not None and t.query((x,z))[0]<sp: continue
        lib=OC[int(rng.integers(3))]; pc(x,z,float(rng.uniform(0,6.28)),lib,h=float(rng.uniform(0.75,1.2)),y=float(rng.uniform(0.9,1.4)),pocket=pk,role='field')
        pts.append((x,z)); n+=1
# ---- sight fins (MAPSTUDY3 pattern 13): narrow tall keel fins (one side < 6 m, so not a standing layer) at the A edges and in B/C/E, ~130 m apart
FINS=spec.get('fins',[[[225,248],[500,1950]],[[292,318],[500,1950]],[[318,40],[600,1950]],[[140,225],[600,1950]],[[30,80],[600,1950]]])
FSP=float(spec.get('fin_spacing',85))
for (b0,b1),(r0,r1) in FINS:
    span=(b1-b0)%360; tries=0
    while tries<4000:
        tries+=1
        b=(b0+float(rng.uniform(0,span)))%360; r=math.sqrt(float(rng.uniform(r0*r0,r1*r1))); x,z=pol(r,b)
        if any(math.dist((x,z),pol(gr,gb))<90 for gr,gb in GATES): continue
        if cKDTree(pts).query((x,z))[0]<FSP: continue
        pc(x,z,float(rng.uniform(0,6.28)),'keel',h=float(rng.uniform(0.9,1.12)),y=float(rng.uniform(1.3,1.6)),pocket={True:'A'}.get(225<=b<315,'BCE'),role='fin')
        pts.append((x,z))
with open(OUT,'w') as f:
    f.write('{"_comment": "ringshape_v70 pieces (CRV17C RINGSHAPE gen.py, seed 170). dim = drawn size after rv; y is set live from the ground by fps/v70/ringshape/ringshape.gd. Fiction: a video game.",\n "pieces": [\n')
    f.write(',\n'.join('  '+json.dumps(p,separators=(',',':')) for p in P)); f.write('\n ]\n}\n')
from collections import Counter
print(len(P),Counter(p['pocket'] for p in P),Counter(p['role'] for p in P))
