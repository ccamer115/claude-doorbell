#!/usr/bin/env python3
"""V70 RINGSTRIP v2 (Q1 fix F2, CRV17C T1; terrain rulings 13 Dec 19:13Z, refill 15): take the rocks OFF the straight spokes
(Anvil -> POI cover-plan lines) and off the least-cost tank lanes, and regroup them at landform feet in clumps of 2-6
(MAPSTUDY3 summary item 14). No edge piles along the spokes (strip-edge cover waits for real pocket routes), no clump on a
POI pad or its outer band (cover_plan's rule: max(pad_m, 60) + 40 m). Nothing is added or removed; only x, y, z change.
    python -I tools/desert/ringstrip.py --height <Rim v4 height_2m.r16> [--tree .] [--out data/v70/ringstrip/moves.json]
Landform foot = gentle ground (slope < foot_slope_max) within foot_reach_m of a steep face (slope >= face_slope_min), of a
standable rock mass (nav prop >= 4 m tall, both sides >= 6 m) or of ground rise_m higher (dune and rise feet). Inputs: data/v68/ridgefix/{props,cover_plan,desert_map}.json,
data/v70/ringstrip/lanes.json, data/v70/ringstrip.json (values). Deterministic (no random state). Fiction: a video game."""
import argparse, hashlib, json, math, os
import numpy as np

ap = argparse.ArgumentParser()
ap.add_argument('--tree', default='.')
ap.add_argument('--height', required=True)
ap.add_argument('--out', default='data/v70/ringstrip/moves.json')
ap.add_argument('--lanes', default=None)
ap.add_argument('--entries', default=None)   # json {entries}: no F2 clump within --entry_keep of AA1's 25 ring-edge entries
ap.add_argument('--entry_keep', type=float, default=150.0)
ap.add_argument('--beetle_paths', default=None)   # json {paths}: AA1 Beetle-size walker paths; no F2 clump within --path_keep (+ clump radius + rock half) of one
ap.add_argument('--path_keep', type=float, default=30.0)
ap.add_argument('--pinch_keep', type=float, default=60.0)   # no F2 clump within this (+ clump radius + rock half) of a vehicle route's pinch (needs --gates routes.json)
ap.add_argument('--extra_props', default=None)   # ringshape pieces.json: no F2 clump lands on or next to a ringshape piece
ap.add_argument('--no_spokes', action='store_true')   # variant: do not clear the old straight cover_plan spokes (R1 lanes replace them)
ap.add_argument('--gates', default=None)   # R1 routes.json: its heavy_gates (no F2 rock lands inside one)
ap.add_argument('--beetle_keep', type=float, default=24.0)   # AA1 ENTRY KEEP v2 / coordinator 20:40Z: F2 placements stay >= this from each survival Titan Beetle line (r 475 spawn -> r 160 standoff, 16 bearings, beetle_drive.gd steers straight)
a = ap.parse_args()
T = a.tree.rstrip('/') + '/'
RF = T + 'data/v68/ridgefix/'
cfg = json.load(open(T + 'data/v70/ringstrip.json'))['values']
props_raw = open(RF + 'props.json', 'rb').read()
props = json.loads(props_raw)['props']
cp = json.load(open(RF + 'cover_plan.json'))
pois = json.load(open(RF + 'desert_map.json'))['pois']
LJ = json.load(open(a.lanes or (T + 'data/v70/ringstrip/lanes.json')))
lanes = [l for l in LJ['lanes'] if l.get('mode', 'vehicle') != 'foot']
flanes = [l for l in LJ['lanes'] if l.get('mode') == 'foot']
V = lambda k: float(cfg[k])
KINDS = set(cfg['rock_kinds']); R0, R1 = V('ring_inner_m'), V('ring_outer_m')

# ---- ground: Rim v4 2 m grid -> 4 m slope grid over the ring box
B = R1 + 200.0
Hraw = np.memmap(a.height, dtype='<u2', mode='r', shape=(6001, 6001))
c0, c1 = int((-B + 6000) / 2), int((B + 6000) / 2) + 1
H2 = Hraw[c0:c1, c0:c1].astype(np.float32) * 0.005 - 50.0
def h_at(x, z):
    c = min(max(int(round((x + 6000) / 2)), 0), 6000); r = min(max(int(round((z + 6000) / 2)), 0), 6000)
    return float(Hraw[r, c]) * 0.005 - 50.0
H4 = H2[::2, ::2]; n4 = H4.shape[0]; S4 = 4.0
gz, gx = np.gradient(H4, S4); slope = np.degrees(np.arctan(np.hypot(gx, gz)))
steep = slope >= V('face_slope_min')
for p in props:   # standable rock masses count as a landform too
    if p.get('nav') and p['dim'][1] >= 4.0 and min(p['dim'][0], p['dim'][2]) >= 6.0 and abs(p['x']) < B and abs(p['z']) < B:
        r = int((p['z'] + B) / S4); c = int((p['x'] + B) / S4); h = int(math.ceil(max(p['dim'][0], p['dim'][2]) / 2 / S4))
        steep[max(r - h, 0):r + h + 1, max(c - h, 0):c + h + 1] = True
reach = int(math.ceil(V('foot_reach_m') / S4)); near = np.zeros_like(steep); hmax = H4.copy()
for dr in range(-reach, reach + 1):
    for dc in range(-reach, reach + 1):
        if dr * dr + dc * dc <= reach * reach:
            near |= np.roll(np.roll(steep, dr, 0), dc, 1); hmax = np.maximum(hmax, np.roll(np.roll(H4, dr, 0), dc, 1))
# a foot = the low side of a face, a rock mass or a dune / rise at least rise_m higher within foot_reach_m (the ring is 96 % under 15 deg)
foot_ok = (near | (hmax - H4 >= V('rise_m'))) & ~steep & (slope < V('foot_slope_max'))

# ---- keep-outs: spokes, lanes, pads
spokes = []
for s, e in cp['routes']:
    if s == 'firebase_anvil' and e in pois and not a.no_spokes:
        bx, bz = pois[e]['x'], pois[e]['z']; L = math.hypot(bx, bz); spokes.append((e, bx / L, bz / L, min(R1, L)))
def spoke_d(x, z):
    best = 1e9
    for _, ux, uz, L in spokes:
        t = x * ux + z * uz
        if R0 - 20 <= t <= L + 20: best = min(best, abs(-x * uz + z * ux))
    return best
def mkgrid(LL):
  g = {}
  for ln in LL:
    pts = ln['pts']
    for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
        k = (int((x0 + x1) / 2 // 100), int((z0 + z1) / 2 // 100)); g.setdefault(k, []).append((x0, z0, x1, z1))
  return g
lane_grid = {}
for ln in lanes:
    pts = ln['pts']
    for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
        k = (int((x0 + x1) / 2 // 100), int((z0 + z1) / 2 // 100)); lane_grid.setdefault(k, []).append((x0, z0, x1, z1))
foot_grid = mkgrid(flanes)
def lane_d(x, z, G=None):
    G = lane_grid if G is None else G
    best = 1e9; gx_, gz_ = int(x // 100), int(z // 100)
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            for x0, z0, x1, z1 in G.get((gx_ + i, gz_ + j), ()):
                dx, dz = x1 - x0, z1 - z0; L2 = dx * dx + dz * dz or 1e-9
                t = max(0.0, min(1.0, ((x - x0) * dx + (z - z0) * dz) / L2)); best = min(best, math.hypot(x - x0 - t * dx, z - z0 - t * dz))
    return best
BEETLE = [(math.sin(math.radians(22.5 * k)), -math.cos(math.radians(22.5 * k))) for k in range(16)]   # game bearing b: (sin b, -cos b), as AA1 nav_walk.gd
def beetle_d(x, z):
    best = 1e9
    for ux, uz in BEETLE:
        t = max(160.0, min(475.0, x * ux + z * uz)); best = min(best, math.hypot(x - t * ux, z - t * uz))
    return best
GATES = [(float(g['x']), float(g['z']), max(g.get('design_width_m') or [80]) / 2 + 10) for g in (json.load(open(a.gates)).get('heavy_gates') or [])] if a.gates else []
PINCH = [(float(r['pinch']['x']), float(r['pinch']['z'])) for r in (json.load(open(a.gates))['routes'] if a.gates else []) if r.get('mode') != 'foot' and isinstance(r.get('pinch'), dict) and 'x' in r['pinch']]
def near_pinch(x, z, d):
    return any(math.hypot(x - px_, z - pz_) < d for px_, pz_ in PINCH)
def in_gate(x, z):
    return any(math.hypot(x - gx, z - gz) < gr for gx, gz, gr in GATES)
XP = {}
if a.extra_props:
    for q in json.load(open(a.extra_props))['pieces']:
        XP.setdefault((int(q['x'] // 50), int(q['z'] // 50)), []).append((float(q['x']), float(q['z']), max(q['dim'][0], q['dim'][2]) / 2))
def near_piece(x, z, pad):
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            for px, pz, pr in XP.get((int(x // 50) + i, int(z // 50) + j), ()):
                if math.hypot(x - px, z - pz) < pr + pad: return True
    return False
ENT = json.load(open(a.entries))['entries'] if a.entries else []
BPB = {}
if a.beetle_paths:
    for pth in json.load(open(a.beetle_paths))['paths']:
        P = pth['pts']
        for (x0, z0), (x1, z1) in zip(P, P[1:]):
            n = max(2, int(math.hypot(x1 - x0, z1 - z0) / 2))
            for k in range(n + 1):
                px, pz = x0 + (x1 - x0) * k / n, z0 + (z1 - z0) * k / n
                BPB.setdefault((int(px // 50), int(pz // 50)), []).append((px, pz))
def near_path(x, z, d):
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            for px, pz in BPB.get((int(x // 50) + i, int(z // 50) + j), ()):
                if math.hypot(x - px, z - pz) < d: return True
    return False
def near_entry(x, z, d):
    return any(math.hypot(x - ex_, z - ez_) < d for ex_, ez_ in ENT)
def on_pad(x, z):
    return any(math.hypot(x - p['x'], z - p['z']) < max(float(p['pad_m']), 60.0) + 40.0 for p in pois.values())
def u01(*k):
    return int(hashlib.sha1(('/'.join(map(str, k))).encode()).hexdigest()[:8], 16) / 0xFFFFFFFF

# ---- which rocks leave
leave = []
for i, p in enumerate(props):
    if not p.get('nav') or not p.get('mesh') or p.get('kind', 'rock') not in KINDS: continue
    if max(p['dim']) >= V('max_size_m'): continue   # outcrops and cliff pieces are landforms, not loose rocks: they stay
    x, z = float(p['x']), float(p['z']); r = math.hypot(x, z)
    if r <= R0 or r > R1: continue
    if spoke_d(x, z) < V('spoke_half_m'): leave.append((i, 'spoke'))
    elif lane_d(x, z) < V('lane_half_m'): leave.append((i, 'lane'))
    elif flanes and lane_d(x, z, foot_grid) < cfg.get('foot_half_m', 4.0) + max(p['dim'][0], p['dim'][2]) / 2: leave.append((i, 'foot'))

# ---- foot sites (4 m cells) clear of every keep-out, bucketed for the nearest search
sites = {}
rr, cc = np.nonzero(foot_ok)
for r, c in zip(rr, cc):
    x, z = -B + c * S4, -B + r * S4; d = math.hypot(x, z)
    if d <= R0 + 20 or d > R1 - 20: continue
    if spoke_d(x, z) < V('spoke_keep_m') or lane_d(x, z) < V('lane_keep_m') or (flanes and lane_d(x, z, foot_grid) < cfg.get('foot_keep_m', 12.0)) or on_pad(x, z) or (ENT and near_entry(x, z, a.entry_keep + V('clump_r_m') + V('max_size_m') / 2)) or (BPB and near_path(x, z, a.path_keep + V('clump_r_m') + V('max_size_m') / 2)) or (XP and near_piece(x, z, V('clump_r_m') + V('max_size_m') / 2 + 2.0)) or near_pinch(x, z, a.pinch_keep + V('clump_r_m') + V('max_size_m') / 2) or in_gate(x, z) or beetle_d(x, z) < a.beetle_keep + V('clump_r_m') + V('max_size_m') / 2: continue
    sites.setdefault((int(x // 50), int(z // 50)), []).append((x, z))
nsites = sum(len(v) for v in sites.values())

# ---- clumps: each moved rock joins the nearest open clump (capacity 2-6) or opens one at the nearest free foot site
clumps = []; blocked = set(); MAXR = V('regroup_max_m'); GAP = V('clump_gap_m')
def open_site(x, z):
    best = None
    for ring in range(0, int(MAXR // 50) + 2):
        for i in range(-ring, ring + 1):
            for j in range(-ring, ring + 1):
                if max(abs(i), abs(j)) != ring: continue
                for sx, sz in sites.get((int(x // 50) + i, int(z // 50) + j), ()):
                    if (sx, sz) in blocked: continue
                    d = math.hypot(sx - x, sz - z)
                    if d <= MAXR and (best is None or d < best[0]): best = (d, sx, sz)
        if best is not None and best[0] < ring * 50: break
    return best
stayed = []
moves = []; stats = {'rocks_in_ring': 0, 'leave_spoke': 0, 'leave_lane': 0, 'leave_foot': 0, 'stayed_no_site': 0, 'foot_sites': nsites}
stats['rocks_in_ring'] = sum(1 for p in props if p.get('nav') and p.get('mesh') and p.get('kind', 'rock') in KINDS and R0 < math.hypot(p['x'], p['z']) <= R1)
for i, why in sorted(leave, key=lambda t: (props[t[0]]['x'], props[t[0]]['z'])):
    p = props[i]; x0, z0 = float(p['x']), float(p['z'])
    best = None
    for k, cl in enumerate(clumps):
        if len(cl['rocks']) < cl['cap']:
            d = math.hypot(cl['x'] - x0, cl['z'] - z0)
            if d <= MAXR and (best is None or d < best[0]): best = (d, k)
    s = open_site(x0, z0)
    if s is not None and (best is None or s[0] + 40.0 < best[0]):   # a new clump when it is clearly closer than an open one
        clumps.append({'x': s[1], 'z': s[2], 'cap': 2 + int(u01('cap', s[1], s[2]) * 4.999), 'rocks': []}); best = (s[0], len(clumps) - 1)
        for (bx, bz) in [(s[1] + dx * S4, s[2] + dz * S4) for dx in range(-int(GAP // S4), int(GAP // S4) + 1) for dz in range(-int(GAP // S4), int(GAP // S4) + 1)]:
            blocked.add((bx, bz))
    if best is None:
        stats['stayed_no_site'] += 1; stayed.append((x0, z0)); continue
    clumps[best[1]]['rocks'].append((i, why)); stats['leave_' + why] += 1
# one-rock clumps join the nearest clump with room (rule: clumps of 2-6)
for cl in clumps:
    if len(cl['rocks']) == 1:
        o = [c for c in clumps if c is not cl and 1 < len(c['rocks']) < 6]
        if o:
            t = min(o, key=lambda c: math.hypot(c['x'] - cl['x'], c['z'] - cl['z'])); t['rocks'] += cl['rocks']; cl['rocks'] = []
for k, cl in enumerate(clumps):
    n = len(cl['rocks'])
    for j, (i, why) in enumerate(cl['rocks']):
        p = props[i]; ang = 2 * math.pi * (j + u01('a', k)) / max(n, 1); rad = V('clump_r_m') * (0.3 + 0.7 * u01('r', i))
        x, z = cl['x'] + rad * math.cos(ang), cl['z'] + rad * math.sin(ang)
        y = float(p['y']) + h_at(x, z) - h_at(float(p['x']), float(p['z']))
        moves.append({'i': i, 'from': [round(float(p['x']), 2), round(float(p['z']), 2)], 'x': round(x, 2), 'y': round(y, 3), 'z': round(z, 2), 'why': why, 'clump': k})
sizes = [len(c['rocks']) for c in clumps if c['rocks']]
stats.update({'moved': len(moves), 'clumps': len(sizes), 'clump_size_min': min(sizes) if sizes else 0, 'clump_size_max': max(sizes) if sizes else 0,
              'move_dist_median_m': float(np.median([math.hypot(m['x'] - m['from'][0], m['z'] - m['from'][1]) for m in moves])) if moves else 0})
out = {'_comment': 'V70 RINGSTRIP v2 moves (tools/desert/ringstrip.py). Applied by fps/v70/ringstrip/ringstrip.gd when ringstrip_v70 is on and props.json matches props_sha256.',
       'props_sha256': hashlib.sha256(props_raw).hexdigest(), 'values': cfg, 'stats': stats, 'moves': moves}
os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
json.dump(out, open(a.out, 'w'), separators=(',', ':'))
stats['beetle_line_min_m'] = round(min([beetle_d(m['x'], m['z']) - max(props[m['i']]['dim'][0], props[m['i']]['dim'][2]) / 2 for m in moves] or [1e9]), 1)
print('RINGSTRIP v3 ' + json.dumps(stats))
import collections
print('stayed by bearing sector (0=E,90=S):', sorted(collections.Counter(int(((math.degrees(math.atan2(z, x)) + 360) % 360) // 45) * 45 for x, z in stayed).items()))
