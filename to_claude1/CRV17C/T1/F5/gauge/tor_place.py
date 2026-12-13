"""T1 F5 ringtor_v70: place 7 tors (stacks of 4 existing cliff pieces) in the W and N of the 2 km ring. Fiction: a video game.
Greedy: candidate sites on a 40 m grid, W sector (x < -0.5 r) or N sector (z < -0.7 r), 450-1900 m from Anvil, flat (slope<12 deg over the footprint), >=60 m from
foot routes, props of kind rock/footprint_*, POIs and landmarks; tors >=250 m apart. Each pick maximises the number of the 200 gauge spots
that see fewer than 3 landmarks within 1.5 km and would see this tor (terrain-only LOS to its top, as ring2.py).
Usage: python3 -I tor_place.py <ring.pkl> <ring_part2.json> <tree> <out tors.json>"""
import json, math, pickle, sys
import numpy as np
pkl, p2, tree, outp = sys.argv[1:5]
d = pickle.load(open(pkl, 'rb')); H2, occ2, slope2 = d['H2'], d['occ2'], d['slope2']; froutes = d['froutes']
B = 2600.0; R = 2000.0; PAD = 300.0; E = 1.7; TOR_H = 23.0   # conservative: the top over the centre ground (the stack is ~26 m over its lowest ground)
def rc(x, z): return int(round((z + B) / 2)), int(round((x + B) / 2))
o2 = json.load(open(p2)); LM = [l for l in o2['landmarks']['list']]
rng = np.random.default_rng(1313); spots = []
while len(spots) < 400:
    x, z = rng.uniform(-R, R, 2)
    if not (PAD < math.hypot(x, z) <= R): continue
    i, j = rc(x, z)
    if occ2[i, j] or slope2[i, j] >= 38: continue
    spots.append((x, z))
spots = spots[:200]
def los(x, z, lx, lz, top):
    i0, j0 = rc(x, z); h0 = H2[i0, j0] + E; D = math.hypot(lx - x, lz - z)
    if D < 4: return True
    n = int(D / 2); t = np.linspace(0, 1, n)[1:-1]
    xx = x + (lx - x) * t; zz = z + (lz - z) * t
    ii = ((zz + B) / 2).round().astype(int); jj = ((xx + B) / 2).round().astype(int)
    line = h0 + (top - h0) * t; m = (D * (1 - t)) > 40
    return bool(np.all(H2[ii, jj][m] <= line[m]))
def vis_count(x, z):
    return sum(1 for l in LM if l.get('top') is not None and math.hypot(l['x'] - x, l['z'] - z) <= 1500 and los(x, z, l['x'], l['z'], l['top']))
vis = np.array([vis_count(x, z) for x, z in spots])
props = json.load(open(tree + '/data/v68/ridgefix/props.json'))['props']
big = np.array([(p['x'], p['z']) for p in props if p['kind'] != 'scatter' and max(p['dim']) >= 4.0])
pois = json.load(open(tree + '/data/v68/ridgefix/desert_map.json'))['pois']
avoid = [(l['x'], l['z'], 120.0) for l in LM] + [(p['x'], p['z'], 120.0) for p in pois.values()]
def route_d(x, z):
    best = 1e9
    for b, ux, uz, ts in froutes:
        t = np.clip(x * ux + z * uz, ts[0], ts[-1]); best = min(best, math.hypot(x - t * ux, z - t * uz))
    return best
cands = []
for x in np.arange(-1900, 1901, 40.0):
    for z in np.arange(-1900, 1901, 40.0):
        r = math.hypot(x, z)
        if not (450 <= r <= 1900) or not (x < -0.5 * r or z < -0.7 * r): continue   # W sector (bearing ~240-300 deg) or N sector (~315-45 deg)
        i, j = rc(x, z)
        if slope2[max(0, i - 10):i + 11, max(0, j - 10):j + 11].max() >= 12: continue
        if occ2[max(0, i - 15):i + 16, max(0, j - 15):j + 16].any(): continue
        if any(math.hypot(x - ax, z - az) < ar for ax, az, ar in avoid): continue
        if len(big) and np.min(np.hypot(big[:, 0] - x, big[:, 1] - z)) < 30: continue
        if route_d(x, z) < 60: continue
        cands.append((x, z, float(H2[i, j])))
print('candidates', len(cands))
need = [k for k in range(len(spots)) if vis[k] < 3]
picked = []
for n in range(int(sys.argv[5]) if len(sys.argv) > 5 else 7):
    best = None
    for (x, z, g) in cands:
        if any(math.hypot(x - px, z - pz) < 250 for px, pz, _ in picked): continue
        near_all = [math.hypot(x - l['x'], z - l['z']) for l in LM] + [math.hypot(x - px, z - pz) for px, pz, _ in picked]
        if min(near_all) > 300: continue   # spacing target: each tor within 300 m of a landmark or another tor
        gain = 0
        for k in range(len(spots)):
            if vis[k] >= 3: continue
            sx, sz = spots[k]
            if math.hypot(x - sx, z - sz) <= 1500 and los(sx, sz, x, z, g + TOR_H): gain += 1
        if best is None or gain > best[0]: best = (gain, x, z, g)
    gain, x, z, g = best; picked.append((x, z, g))
    for k in range(len(spots)):
        sx, sz = spots[k]
        if vis[k] < 3 and math.hypot(x - sx, z - sz) <= 1500 and los(sx, sz, x, z, g + TOR_H): vis[k] += 1
    print('tor %d at (%.0f, %.0f) ground %.1f: %d spots gain; spots under 3 now %d' % (n + 1, x, z, g, gain, int((vis < 3).sum())))
# the stack: 2 cliff pieces crossed at the base, a brow on them, an outcrop stair on top (all existing R1 meshes; y = ground - 15 % bedded as props.json)
def stack(tid, x, z, g, yaw0):
    P = []
    def add(mesh, dim, dx, dy, dz, yaw):
        c, s = math.cos(yaw0), math.sin(yaw0)
        P.append({'mesh': mesh, 'x': round(x + c * dx + s * dz, 2), 'z': round(z - s * dx + c * dz, 2), 'y': round(g + dy - 0.15 * dim[1], 3),
                  'yaw': round(yaw0 + yaw, 4), 'dim': dim, 'nav': True, 'kind': 'rock', 'tor': tid, 'dy': dy})
    add('dfb_rock_cliff_flute_R1', [30.0, 11.5, 14.22], 0, 0, 0, 0.0)
    add('dfb_rock_cliff_ramp_R1', [35.0, 11.84, 14.01], 2, 0, -1, 1.5708)
    add('dfb_rock_cliff_brow_R1', [25.0, 11.91, 13.27], 0, 10.0, 0, 0.7854)
    add('dfb_rock_outcrop_stair_R1', [20.0, 7.0, 9.0], 1, 20.0, 0, 2.3562)
    return P
tors = []
for n, (x, z, g) in enumerate(picked):
    tid = 'T%d' % (n + 1)
    tors.append({'id': tid, 'x': x, 'z': z, 'ground': round(g, 2), 'top': round(g + TOR_H, 2), 'pieces': stack(tid, x, z, g, 0.37 * (n + 1))})
json.dump({'_comment': 'V70 RINGTOR (ringtor_v70, CRV17C T1 F5, MONDAY): 7 tors in the W and N of the 2 km ring, each a stack of 4 existing Astra DFB-01 R1 cliff/outcrop pieces (no new art), about 26 m tall. Placed by tor_place.py (gauge spots that see < 3 landmarks). Read by sim/v66/desert/loader.gd json("props.json") when the switch is on. Fiction: a video game.',
           'tors': tors}, open(outp, 'w'), indent=1)
