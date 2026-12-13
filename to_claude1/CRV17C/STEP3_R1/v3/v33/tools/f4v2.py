#!/usr/bin/env python3
"""V70 RINGCOVER v2 (CRV17C refill 17 step 4): cover clumps on the R1 FOOT CUTS (not the old straight cover_plan spokes).
Rules (terrain owner, refill 17): cover hops 20-40 m, never over 54 m; crouch-height rocks nearest the path; clumps of 2-6 on the side away from
the vehicle lane; none inside a vehicle lane strip or a heavy gate. Default OFF (same ringcover_v70 switch and guarded loader as F4 v1: the output
replaces data/v70/ringcover/props_add.json). Existing DFB-01 boulder kinds only (0 new draws). Deterministic.
    python3 -I f4v2.py --tree <v3 tree> --height <Rim v4 r16> --routes routes.json [--moves F2 moves.json] --out props_add.json
Fiction: a video game."""
import argparse, hashlib, json, math, os
import numpy as np
from scipy.spatial import cKDTree

ap = argparse.ArgumentParser()
ap.add_argument('--tree', required=True); ap.add_argument('--height', required=True); ap.add_argument('--routes', required=True)
ap.add_argument('--moves', default=None); ap.add_argument('--out', required=True)
ap.add_argument('--hop', type=float, default=30.0)        # target spacing of cover along a foot cut (rule: 20-40 m)
ap.add_argument('--corridor', type=float, default=20.0)   # "covered" = cover within this of the line (P2's own measure)
ap.add_argument('--lane_strip', type=float, default=15.0) # half of the narrowest lane (28.8 m) rounded up
ap.add_argument('--foot_strip', type=float, default=3.0)
ap.add_argument('--extra_props', default=None)   # ringshape pieces.json: bodies + cover F4 must not overlap (and that already cover a hop)
ap.add_argument('--entries', default=None)          # json {entries: [[x, z], ...]}: no F4 rock within --entry_keep of a ring-edge entry (AA1's 25)
ap.add_argument('--entry_keep', type=float, default=150.0)
ap.add_argument('--beetle_paths', default=None)     # json {paths: [{pts}]}: AA1's Beetle-size walker paths; no F4 rock within --path_keep of one
ap.add_argument('--path_keep', type=float, default=30.0)   # scarab half-width 24 m + 6 m
ap.add_argument('--pinch_keep', type=float, default=60.0)   # no F4 rock within this of a vehicle route's pinch centre (R1 routes.json pinch x/z)
ap.add_argument('--beetle_keep', type=float, default=24.0)
ap.add_argument('--gate_r', type=float, default=45.0)     # heavy gate keep-out radius if a gate has no width (75-80 m gate -> ~40 m half + margin)
a = ap.parse_args()
T = a.tree.rstrip('/') + '/'
RF = T + 'data/v68/ridgefix/'
props_raw = open(RF + 'props.json', 'rb').read(); props = json.loads(props_raw)['props']
pois = json.load(open(RF + 'desert_map.json'))['pois']
RJ = json.load(open(a.routes)); routes = RJ['routes']
if a.moves:
    for m in json.load(open(a.moves))['moves']:
        props[m['i']] = dict(props[m['i']], x=m['x'], z=m['z'], y=m['y'])
SEED = 1412171
def u01(*k): return int(hashlib.sha1(('/'.join(map(str, (SEED,) + k))).encode()).hexdigest()[:8], 16) / 0xFFFFFFFF
H = np.memmap(a.height, dtype='<u2', mode='r', shape=(6001, 6001))
def h_at(x, z):
    return float(H[min(max(int(round((z + 6000) / 2)), 0), 6000), min(max(int(round((x + 6000) / 2)), 0), 6000)]) * 0.005 - 50.0
def slope_deg(x, z):
    gx = (h_at(x + 4, z) - h_at(x - 4, z)) / 8.0; gz = (h_at(x, z + 4) - h_at(x, z - 4)) / 8.0
    return math.degrees(math.atan(math.hypot(gx, gz)))
KINDS = {'cleat': ('dfb_rock_boulder_cleat_R1', [2.5, 1.4, 2.0]), 'sail': ('dfb_rock_boulder_sail_R1', [4.0, 3.0, 2.5]),
         'table': ('dfb_rock_boulder_table_R1', [5.5, 2.3, 4.0])}
TRIS = {'dfb_rock_boulder_cleat_R1': 1080, 'dfb_rock_boulder_sail_R1': 1224, 'dfb_rock_boulder_table_R1': 1368}   # dfb_rock_R1_manifest.json

def samp(poly, step=2.0):
    P = np.array([(p[0], p[1]) for p in poly], float); L = np.hypot(*np.diff(P, axis=0).T); cum = np.r_[0, np.cumsum(L)]
    t = np.arange(0, cum[-1] + 1e-6, step); return t, np.c_[np.interp(t, cum, P[:, 0]), np.interp(t, cum, P[:, 1])]
veh = [samp(r['polyline_xzy'])[1] for r in routes if r['mode'] != 'foot']
foot = [r for r in routes if r['mode'] == 'foot']
VT = cKDTree(np.vstack(veh)); FT = cKDTree(np.vstack([samp(r['polyline_xzy'])[1] for r in foot]))
gates = []
for g in RJ.get('heavy_gates', []) or []:
    gates.append((float(g['x']), float(g['z']), float(g.get('width_m', max(g.get('design_width_m') or [2 * a.gate_r - 10]))) / 2 + 10))
for r in routes:
    g = r.get('heavy_gate')
    if isinstance(g, dict) and 'x' in g: gates.append((float(g['x']), float(g['z']), float(g.get('width_m', 2 * a.gate_r - 10)) / 2 + 10))
# existing cover and bodies (props of any kind with a body 1 m or taller; same idea as cover_plan's cover objects)
ex = [(float(p['x']), float(p['z']), max(p['dim'][0], p['dim'][2]) / 2) for p in props if p.get('nav') and p['dim'][1] >= 1.0 and abs(p['x']) < 2300 and abs(p['z']) < 2300]
if a.extra_props:
    ex += [(float(q['x']), float(q['z']), max(q['dim'][0], q['dim'][2]) / 2) for q in json.load(open(a.extra_props))['pieces'] if q['dim'][1] >= 1.0]
EX = np.array(ex); EXT = cKDTree(EX[:, :2])
BEETLE = [(math.sin(math.radians(22.5 * k)), -math.cos(math.radians(22.5 * k))) for k in range(16)]
def beetle_d(x, z):
    best = 1e9
    for ux, uz in BEETLE:
        t = max(160.0, min(475.0, x * ux + z * uz)); best = min(best, math.hypot(x - t * ux, z - t * uz))
    return best
ENT = json.load(open(a.entries))['entries'] if a.entries else []
BP = [np.array(p['pts'], float) for p in json.load(open(a.beetle_paths))['paths']] if a.beetle_paths else []
BPT = cKDTree(np.vstack([np.c_[np.interp(np.arange(0, np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))][-1] + 1e-6, 2.0), np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))], P[:, 0]),
                               np.interp(np.arange(0, np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))][-1] + 1e-6, 2.0), np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))], P[:, 1])] for P in BP if len(P) > 1])) if BP else None
PINCH = [(float(r['pinch']['x']), float(r['pinch']['z'])) for r in routes if r['mode'] != 'foot' and isinstance(r.get('pinch'), dict) and 'x' in r['pinch']]
def why_not(x, z, r):
    for px_, pz_ in PINCH:
        if math.hypot(x - px_, z - pz_) < a.pinch_keep + r: return 'pinch'
    for ex_, ez_ in ENT:
        if math.hypot(x - ex_, z - ez_) < a.entry_keep + r: return 'entry'
    if BPT is not None and BPT.query((x, z))[0] < a.path_keep + r: return 'beetle_path'
    if beetle_d(x, z) < a.beetle_keep + r: return 'beetle'
    d, _ = VT.query((x, z))
    if d < a.lane_strip + r: return 'lane'
    d, _ = FT.query((x, z))
    if d < a.foot_strip + r: return 'foot'
    for gx, gz, gr in gates:
        if math.hypot(x - gx, z - gz) < gr + r: return 'gate'
    for p in pois.values():
        if math.hypot(x - p['x'], z - p['z']) < float(p['pad_m']) + 10.0 + r: return 'pad'
    if slope_deg(x, z) > 15.0: return 'slope'
    for j in EXT.query_ball_point((x, z), r + 16.0):
        if math.hypot(x - EX[j, 0], z - EX[j, 1]) < r + EX[j, 2] + 1.0: return 'prop'
    for q in placed:
        if math.hypot(x - q[0], z - q[1]) < r + q[2] + 0.8: return 'self'
    return ''

placed = []; clumps = []; refused = {}; cover_new = []
def covered(x, z):
    if EXT.query_ball_point((x, z), a.corridor): return True
    return any(math.hypot(x - c[0], z - c[1]) <= a.corridor for c in cover_new)
def try_clump(rid, x, z, tx, tz, wide=False):
    nx, nz = -tz, tx   # left normal
    dl, il = VT.query((x + nx * 30, z + nz * 30)); dr, ir = VT.query((x - nx * 30, z - nz * 30))
    sides = [1, -1] if dl > dr else [-1, 1]     # the side whose 30 m probe is farther from any vehicle lane
    lane_near = min(VT.query((x, z))[0], 1e9)
    if lane_near < 45.0 and not wide: sides = sides[:1]       # a lane close by: only the far side (the fallback pass may use the near side if it is clear of the strip)
    n = 2 + int(u01('n', rid, round(x), round(z)) * 4.999)
    for s in sides:
        for off in ((6.0, 8.0, 10.0, 12.0) if not wide else (5.0, 7.0, 9.0, 12.0, 15.0)):
            for sh in ((0.0, 4.0, -4.0, 8.0, -8.0) if not wide else (0.0, 3.0, -3.0, 6.0, -6.0, 10.0, -10.0, 14.0, -14.0)):
                cx, cz = x + tx * sh + s * nx * off, z + tz * sh + s * nz * off
                rocks = []; snap = list(placed)
                kinds = ['cleat'] + [['sail', 'table', 'cleat'][int(u01('k', rid, k, round(cx)) * 2.999)] for k in range(1, n)]
                ok = True
                for k, kind in enumerate(kinds):
                    mesh, dim = KINDS[kind]; r = max(dim[0], dim[2]) / 2
                    if k == 0: px, pz = cx, cz        # the crouch rock (1.4 m) nearest the path
                    else:
                        ang = (u01('a', rid, k, round(cx)) - 0.5) * 2.4; back = 3.5 + 2.5 * u01('b', rid, k)
                        along = (k - (n - 1) / 2) * (3.5 + 2.5 * u01('s', rid, k))
                        px = cx + tx * along + s * nx * back * math.cos(ang) ; pz = cz + tz * along + s * nz * back * math.cos(ang)
                    w = why_not(px, pz, r)
                    if w:
                        refused[w] = refused.get(w, 0) + 1
                        if k < 2: ok = False; break
                        continue
                    yaw = round(u01('y', rid, k, round(px)) * 2 * math.pi, 4)
                    gy = min(h_at(px + dx, pz + dz) for dx in (-r, 0, r) for dz in (-r, 0, r)) - 0.1
                    rocks.append({'mesh': mesh, 'x': round(px, 2), 'z': round(pz, 2), 'y': round(gy, 3), 'yaw': yaw, 'dim': dim, 'nav': True,
                                  'kind': 'cover_clump_v70', 'route': rid})
                    placed.append((px, pz, r))
                if ok and len(rocks) >= 2:
                    clumps.append({'route': rid, 'x': round(cx, 1), 'z': round(cz, 1), 'side_away_from_lane': True, 'n': len(rocks), 'rocks': rocks})
                    cover_new.extend((q['x'], q['z']) for q in rocks); return True
                del placed[len(snap):]
    return False

for r in foot:
    t, pts = samp(r['polyline_xzy'])
    last = 0.0
    for k in range(len(t)):
        x, z = pts[k]
        if covered(x, z): last = t[k]; continue
        if t[k] - last >= a.hop and t[-1] - t[k] > 8.0:
            k2 = min(k + 1, len(t) - 1); k1 = max(k - 1, 0); tx, tz = pts[k2] - pts[k1]; L = math.hypot(tx, tz) or 1.0
            if try_clump(r['id'], x, z, tx / L, tz / L) or try_clump(r['id'], x, z, tx / L, tz / L, True): last = t[k]

# measure: hops along every foot cut, cover within 20 m (existing + new)
allc = np.vstack([EX[:, :2]] + ([np.array(cover_new)] if cover_new else [])); CT = cKDTree(allc)
hops = []; per = {}
for r in foot:
    t, pts = samp(r['polyline_xzy']); has = np.array([len(i) > 0 for i in CT.query_ball_point(pts, a.corridor)])
    e = np.unique(np.r_[0, t[has], t[-1]]); g = np.diff(e); g = g[g > 2.01]; hops += list(g); per[r['id']] = round(float(g.max()) if len(g) else 0.0, 1)
g = np.array(hops); add = [q for c in clumps for q in c['rocks']]
from collections import Counter
bym = Counter(q['mesh'] for q in add)
stats = {'clumps': len(clumps), 'rocks': len(add), 'by_mesh': dict(bym), 'tris_added_full_detail': sum(TRIS[m] * n for m, n in bym.items()),
         'clump_size_min': min(c['n'] for c in clumps) if clumps else 0, 'clump_size_max': max(c['n'] for c in clumps) if clumps else 0,
         'hops_n': len(g), 'hop_share_over_54m': round(float((g > 54).mean()), 4), 'hop_share_over_40m': round(float((g > 40).mean()), 4),
         'hop_p90_m': round(float(np.percentile(g, 90)), 1), 'hop_max_m': round(float(g.max()), 1), 'worst_per_route': sorted(per.items(), key=lambda kv: -kv[1])[:6],
         'refused_rock_spots': refused, 'heavy_gates_seen': len(gates), 'pinches_seen': len(PINCH), 'pinch_min_m': round(min([min(math.hypot(q['x'] - p[0], q['z'] - p[1]) for p in PINCH) - max(q['dim'][0], q['dim'][2]) / 2 for c in clumps for q in c['rocks']] or [1e9]) if PINCH else -1, 1), 'entry_min_m': round(min([min(math.hypot(q['x'] - e[0], q['z'] - e[1]) for e in ENT) - max(q['dim'][0], q['dim'][2]) / 2 for c in clumps for q in c['rocks']] or [1e9]) if ENT else -1, 1), 'beetle_path_min_m': round(min([BPT.query((q['x'], q['z']))[0] - max(q['dim'][0], q['dim'][2]) / 2 for c in clumps for q in c['rocks']] or [1e9]) if BPT is not None else -1, 1), 'beetle_line_min_m': round(min([beetle_d(q['x'], q['z']) - max(q['dim'][0], q['dim'][2]) / 2 for c in clumps for q in c['rocks']] or [1e9]), 1)}
out = {'_comment': 'V70 RINGCOVER v2 props_add (f4v2.py): cover clumps on the R1 foot cuts. Same format as F4 v1; served only through the guarded ringcover_v70 loader after a PC bake.',
       'seed': SEED, 'routes_sha256': hashlib.sha256(open(a.routes, 'rb').read()).hexdigest(), 'base_props_sha256': hashlib.sha256(props_raw).hexdigest(),
       'moves_sha256': hashlib.sha256(open(a.moves, 'rb').read()).hexdigest() if a.moves else None, 'stats': stats, 'clumps': clumps, 'props': add}
json.dump(out, open(a.out, 'w'), separators=(',', ':'))
print('RINGCOVER v2 ' + json.dumps(stats))
