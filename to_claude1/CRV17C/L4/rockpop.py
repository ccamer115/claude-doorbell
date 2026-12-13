# L4 rock pop-in numbers (cloud, from props.json + the rockcell_v66 code path). Fiction: a video game.
import json, math, random, collections, sys
props = json.load(open(sys.argv[1]))['props']
CELL, END, MARGIN = 2048.0, 900.0, 50.0
TRIS = {'dfb_rock_boulder_cleat_R1':1080,'dfb_rock_boulder_sail_R1':1224,'dfb_rock_boulder_table_R1':1368,'dfb_rock_outcrop_keel_R1':1656,
        'dfb_rock_outcrop_saddle_R1':2088,'dfb_rock_outcrop_stair_R1':2088,'dfb_rock_cliff_brow_R1':2520,'dfb_rock_cliff_flute_R1':2952,'dfb_rock_cliff_ramp_R1':3240}
rocks = [p for p in props if p['nav'] and p['mesh']]
small = [p for p in rocks if max(p['dim']) < 8.0]
big = [p for p in rocks if max(p['dim']) >= 8.0]
# one MMI per (kind, cell); its AABB centre = centre of the instances' boxes (yaw ignored: boxes are small vs the cell)
cells = collections.defaultdict(list)
for p in small:
    cells[(p['mesh'], math.floor(p['x']/CELL), math.floor(p['z']/CELL))].append(p)
cen = {}
for k, ps in cells.items():
    xs=[p['x'] for p in ps]; zs=[p['z'] for p in ps]; ys=[p['y'] for p in ps]; hs=[p['y']+p['dim'][1] for p in ps]
    cen[k] = ((min(xs)+max(xs))/2, (min(ys)+max(hs))/2, (min(zs)+max(zs))/2)
print('rocks %d: small (boulders, ranged) %d, big (outcrops/cliffs, no range) %d; boulder MMIs (kind x cell) %d' % (len(rocks), len(small), len(big), len(cells)))
xs=[p['x'] for p in rocks]; zs=[p['z'] for p in rocks]
print('rock extent x %.0f..%.0f z %.0f..%.0f' % (min(xs),max(xs),min(zs),max(zs)))
grid = collections.defaultdict(list)
for i,p in enumerate(small): grid[(int(p['x']//100), int(p['z']//100))].append(i)
def near(x, z, r):
    out=[]
    for gx in range(int((x-r)//100), int((x+r)//100)+1):
        for gz in range(int((z-r)//100), int((z+r)//100)+1):
            for i in grid.get((gx,gz),[]):
                p=small[i]; d=math.hypot(p['x']-x, p['z']-z)
                if d<r: out.append((d,p))
    return out
def cdist(k, x, y, z):
    c=cen[k]; return math.sqrt((c[0]-x)**2+(c[1]-y)**2+(c[2]-z)**2)
random.seed(7)
# 1. stand at random spots on the rock field (a random boulder's spot, 30 m off it): how many boulders within 50 / 150 / 300 m are not drawn?
# visible if cell-centre distance < END (the hysteresis band +-50 m depends on history: counted with END exactly, then the band separately)
stats = {50:[0,0],150:[0,0],300:[0,0]}; spots_any_hidden50=0; N=3000
for _ in range(N):
    p=random.choice(small); a=random.random()*6.283; x=p['x']+30*math.cos(a); z=p['z']+30*math.sin(a); y=p['y']+1.7
    hid50=False
    for d,q in near(x,z,300):
        k=(q['mesh'], math.floor(q['x']/CELL), math.floor(q['z']/CELL))
        hidden = cdist(k,x,y,z) > END
        for r in stats:
            if d<r:
                stats[r][0]+=1; stats[r][1]+=hidden
        if d<50 and hidden: hid50=True
    spots_any_hidden50+=hid50
for r,(n,h) in stats.items(): print('boulders within %3d m of the player: %6d seen, %5.1f%% NOT drawn' % (r, n, 100.0*h/max(n,1)))
print('player spots with a missing boulder within 50 m: %.1f%% of %d' % (100.0*spots_any_hidden50/N, N))
# 2. walk straight lines (2 m steps, 40 random 3 km walks): when a boulder cell switches ON (centre comes inside END-MARGIN), how far are its boulders?
pops=[]; popn=[]
for w in range(40):
    p=random.choice(small); a=random.random()*6.283; x0,z0=p['x'],p['z']; y=p['y']+1.7
    state={}
    for s in range(1500):
        x=x0+2*s*math.cos(a); z=z0+2*s*math.sin(a)
        for k in cen:
            d=cdist(k,x,y,z)
            on=state.get(k)
            if on is None: state[k]= d<END; continue
            if not on and d < END-MARGIN:
                state[k]=True
                ds=[math.hypot(q['x']-x,q['z']-z) for q in cells[k]]
                pops.append(min(ds)); popn.append(len(ds))
            elif on and d > END+MARGIN: state[k]=False
pops.sort()
q=lambda f: pops[int(f*(len(pops)-1))]
print('cell switch-ons on 40 walks: %d; boulders per switch-on: median %d, max %d' % (len(pops), sorted(popn)[len(popn)//2], max(popn)))
print('nearest boulder of a cell at its switch-on: min %.0f m, 10%% %.0f m, median %.0f m, 90%% %.0f m' % (q(0), q(0.1), q(0.5), q(0.9)))
print('switch-ons whose nearest boulder is closer than 100 m: %d of %d (%.0f%%)' % (sum(1 for d in pops if d<100), len(pops), 100.0*sum(1 for d in pops if d<100)/len(pops)))
# 3. draw cost per ring around a typical spot (all rocks as if each were drawn at LOD0; MMI LOD is per cell, distance to the cell box: inside it = LOD0)
rings=[(0,100),(100,300),(300,600),(600,900),(900,1500),(1500,3000)]
acc=collections.defaultdict(lambda:[0,0]); S=200
for _ in range(S):
    p=random.choice(small); x,z=p['x'],p['z']
    for gx in range(int((x-3000)//100), int((x+3000)//100)+1):
        pass
    for q2 in rocks:
        d=math.hypot(q2['x']-x,q2['z']-z)
        for a,b in rings:
            if a<=d<b: acc[(a,b)][0]+=1; acc[(a,b)][1]+=TRIS[q2['mesh']]; break
for a,b in rings:
    n,t=acc[(a,b)]; print('ring %4d-%4d m: %6.0f rocks, %8.0f triangles at LOD0 (mean of %d spots on the rock field)' % (a,b,n/S,t/S,S))
