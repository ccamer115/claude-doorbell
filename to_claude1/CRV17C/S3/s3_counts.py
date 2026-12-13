#!/usr/bin/env python3
"""CRV17C S3 (Claude2, 13 Dec 2026): real counts for the Q1 ring proposals, from the game data and the game's own render/collision rules.
python -I s3_counts.py <tree>   (tree = a CRV17 stack tree with data/v68/ridgefix/props.json, data/v66/desert/desert.json, the DFB-01 manifest)
Render rule (fps/v66/desert/desert_game_node.gd _rocks/_rock_cells, rockcell_v66 ON in data): one MultiMeshInstance3D per rock kind per
square cell of rockcell_m, one material per kind -> 1 colour-pass draw per (kind, cell) in view; kinds whose longest side < rock_small_m get
visibility_range_end rock_small_end_m. Collision rule (_rock_bodies): one StaticBody3D per nav rock within 300 m of the player, re-chosen every 2 s;
rockfit_v68 ON = one shared HeightMapShape3D per kind (else a box).
"""
import json, math, sys, collections
T = sys.argv[1].rstrip('/') + '/'
props = json.load(open(T + 'data/v68/ridgefix/props.json'))['props']
des = json.load(open(T + 'data/v66/desert/desert.json'))
man = json.load(open(T + 'assets/candidates/astra/dfb01_r1/dfb_rock_R1_manifest.json'))
hf = json.load(open(T + 'data/v68/rockfit/rockfit_hf.json')).get('kinds', {})
cp = json.load(open(T + 'data/v68/ridgefix/cover_plan.json'))
dmap = json.load(open(T + 'data/v68/ridgefix/desert_map.json'))
def val(k):
    for sec in des.values():
        if isinstance(sec, dict) and k in sec: return sec[k]
    return des.get(k)
CELL = float(val('rockcell_m')); SMALL = float(val('rock_small_m')); SMALL_END = float(val('rock_small_end_m'))
tri = {p['mesh']: p['triangles'] for p in man['pieces']}
dim = {p['mesh']: p['dimensions_game_XYZ'] for p in man['pieces']}
small = {m: max(d) < SMALL for m, d in dim.items()}
R = 2000.0
drawn = [p for p in props if p['nav'] and p.get('mesh')]
cellk = lambda x, z: (math.floor(x / CELL), math.floor(z / CELL))
out = {'rules': {'rockcell_m': CELL, 'rock_small_m': SMALL, 'rock_small_end_m': SMALL_END, 'body_radius_m': 300, 'bodies_rechosen_s': 2,
                 'rockfit_kinds': {m: [hf[m]['w'], hf[m]['d']] for m in hf}}}
# ---- today
ring = [p for p in drawn if math.hypot(p['x'], p['z']) <= R]
c = collections.Counter(p['mesh'] for p in ring)
out['today_ring'] = {'instances': len(ring), 'by_mesh': dict(c), 'tris_full_detail': sum(tri[m] * n for m, n in c.items())}
cells = collections.defaultdict(list)
for p in drawn: cells[(p['mesh'],) + cellk(p['x'], p['z'])].append(p)
ringcells = sorted({(p['mesh'],) + cellk(p['x'], p['z']) for p in ring})
out['today_map'] = {'instances': len(drawn), 'multimesh_cells_whole_map': len(cells)}
# draws in a 360 view from Anvil (camera at 0,0): every cell that holds a ring rock; small kinds only if the cell's AABB centre is within range
rows = []; d360 = 0
for k in ringcells:
    ps = cells[k]; xs = [p['x'] for p in ps]; zs = [p['z'] for p in ps]
    cx, cz = (min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2
    dist = math.hypot(cx, cz); vis = (not small[k[0]]) or dist <= SMALL_END + 50
    d360 += vis
    rows.append({'mesh': k[0], 'cell': [k[1], k[2]], 'instances_in_cell': len(ps), 'aabb_centre_dist_from_anvil_m': round(dist), 'small': small[k[0]], 'visible_from_anvil_if_range_uses_aabb_centre': vis})
out['today_cells_touching_ring'] = rows
out['today_draws_360_from_anvil'] = {'cells_touching_ring': len(ringcells), 'visible_if_range_uses_aabb_centre': d360}
# bodies: worst count within 300 m over a 50 m grid of player spots in the ring (and at Anvil)
def bodies(pl, spots):
    from collections import defaultdict
    g = defaultdict(list)
    for p in pl: g[(int(p['x'] // 100), int(p['z'] // 100))].append(p)
    best = (0, None)
    for (x, z) in spots:
        n = 0
        for gx in range(int(x // 100) - 3, int(x // 100) + 4):
            for gz in range(int(z // 100) - 3, int(z // 100) + 4):
                for p in g.get((gx, gz), ()):
                    if (p['x'] - x) ** 2 + (p['z'] - z) ** 2 < 90000: n += 1
        if n > best[0]: best = (n, (x, z))
    return best
spots = [(x, z) for x in range(-2000, 2001, 50) for z in range(-2000, 2001, 50) if math.hypot(x, z) <= R]
w = bodies(drawn, spots); a = bodies(drawn, [(0, 0)])
out['today_bodies'] = {'worst_in_ring': w[0], 'worst_spot': w[1], 'at_anvil': a[0]}
# ---- foot routes (P2 rule: cover_plan lines from Anvil, clipped 300-2000 m; cover = obstacle >= 1.0 m tall within 8 m)
pois = dmap['pois']; routes = []
for x, y in cp['routes']:
    if x != 'firebase_anvil' or y not in pois: continue
    bx, bz = pois[y]['x'], pois[y]['z']; L = math.hypot(bx, bz); routes.append((y, bx / L, bz / L, min(R, L)))
cov = [p for p in props if p.get('nav') and p['dim'][1] >= 1.0 and math.hypot(p['x'], p['z']) < R + 60]
def line_dist(p, ux, uz, L):
    t = p['x'] * ux + p['z'] * uz
    if t < 300 or t > L: return None, t
    return abs(-p['x'] * uz + p['z'] * ux), t
# F2: rocks inside a 10 m / 20 m clear strip (half widths 5 / 10 m) on the foot routes = rocks to move (net 0 new)
f2 = {}
for half in (5, 10):
    ids = set()
    for _, ux, uz, L in routes:
        for i, p in enumerate(ring):
            d, t = line_dist(p, ux, uz, L)
            if d is not None and d <= half: ids.add(i)
    f2[f'strip_{2*half}m_rocks_to_move'] = len(ids)
# F4: clumps needed so no foot gap > 45 m (P2 gaps: runs with no cover within 8 m)
f4 = {'routes': [], 'clumps': 0}
for name, ux, uz, L in routes:
    ts = []
    for p in cov:
        d, t = line_dist(p, ux, uz, L)
        if d is not None and d <= 8: ts.append(t)
    edges = sorted(set([300.0] + [round(t / 2) * 2 for t in ts] + [L]))
    gaps = [b - a for a, b in zip(edges, edges[1:]) if b - a > 2.01]
    need = sum(max(0, math.ceil(g / 45.0) - 1) for g in gaps if g > 54)
    f4['routes'].append({'to': name, 'gaps_over_54m': sum(g > 54 for g in gaps), 'worst_gap_m': max(gaps) if gaps else 0, 'clumps_needed': need})
    f4['clumps'] += need
out['F2'] = f2; out['F4'] = f4
json.dump(out, open('/tmp/s3_today.json', 'w'), indent=1)
print(json.dumps({k: v for k, v in out.items() if k != 'today_cells_touching_ring'}, indent=1))
for r in rows: print(r)
