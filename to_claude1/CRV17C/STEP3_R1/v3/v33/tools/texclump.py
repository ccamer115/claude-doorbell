#!/usr/bin/env python3
# REFILL 30 condition 4: regroup the ringshape draft 3.1 'texture' outcrop carpets (teal on the sheets) of pockets D (west of
# the south butte + south of it) and C (SE canyon) into clumps of 2-6 with open ground between clumps.
# Meshes stay the pocket's own (stair/saddle are in both pockets' palettes); size, tilt and turn (rv) are kept per piece.
# A moved piece must not break any keep the original spot met (vehicle lane 14 m, foot strip 3 m, Beetle paths/lines 40 m,
# vehicle pinches 60 m, ring-edge entries 150 m, heavy gates); where the original was already inside a keep, the new spot
# must be no closer. Pieces that find no legal slot in any clump are dropped (counted).
# usage: python3 -I texclump.py pieces_in.json routes.json beetle_paths.json entries.json pieces_out.json [--pockets D,C]
import json, math, sys, argparse
import numpy as np
from scipy.cluster.vq import kmeans2
from scipy.spatial import cKDTree

ap = argparse.ArgumentParser()
ap.add_argument('pieces'); ap.add_argument('routes'); ap.add_argument('beetle_paths'); ap.add_argument('entries'); ap.add_argument('out')
ap.add_argument('--pockets', default='D,C')
ap.add_argument('--per', type=float, default=4.0)        # mean pieces per clump
ap.add_argument('--touch', type=float, default=0.8)      # member spacing = touch * (r_centre + r_member)
ap.add_argument('--gap_m', type=float, default=12.0)     # min open ground between two clumps (edge to edge)
ap.add_argument('--jitter_m', type=float, default=15.0)   # break the k-means lattice: clump centre jitter
ap.add_argument('--seed', type=int, default=30)
a = ap.parse_args()

D = json.load(open(a.pieces)); P = D['pieces']
RJ = json.load(open(a.routes)); routes = RJ['routes']
pk_set = set(a.pockets.split(','))

def rad(p): return (p['dim'][0] + p['dim'][2]) / 4.0          # mean footprint radius
def seg_d(px, pz, P2):
    A = P2[:-1]; B = P2[1:]; AB = B - A; L2 = (AB ** 2).sum(1) + 1e-9
    t = np.clip(((px - A[:, 0]) * AB[:, 0] + (pz - A[:, 1]) * AB[:, 1]) / L2, 0, 1)
    return float(np.min(np.hypot(A[:, 0] + t * AB[:, 0] - px, A[:, 1] + t * AB[:, 1] - pz)))
def dense(pts, step=4.0):
    out = []
    for (x0, z0), (x1, z1) in zip(pts[:-1], pts[1:]):
        n = max(1, int(math.hypot(x1 - x0, z1 - z0) / step))
        out += [(x0 + (x1 - x0) * k / n, z0 + (z1 - z0) * k / n) for k in range(n)]
    out.append(pts[-1]); return out

veh = []; foot = []
for r in routes:
    pl = r['polyline_xzy']; pl = json.loads(pl.replace("'", '"')) if isinstance(pl, str) else pl
    (foot if r['mode'] == 'foot' else veh).extend(dense([(q[0], q[1]) for q in pl]))
VT = cKDTree(veh); FT = cKDTree(foot)
bp = json.load(open(a.beetle_paths)); bpts = []
for p in bp['paths']:
    pts = p['pts'] if isinstance(p, dict) else p
    bpts += dense([(q[0], q[1]) if not isinstance(q, dict) else (q['x'], q['z']) for q in pts])
for k in range(16):                                          # survival Titan Beetle straight lines r 475 -> 160
    b = math.radians(22.5 * k); bpts += dense([(475 * math.sin(b), -475 * math.cos(b)), (160 * math.sin(b), -160 * math.cos(b))])
BT = cKDTree(bpts)
def pin(r):
    p = r.get('pinch')
    if isinstance(p, str):
        try: p = json.loads(p.replace("'", '"').replace('True', 'true').replace('False', 'false'))
        except Exception: return None
    return p if isinstance(p, dict) and 'x' in p else None
PIN = [(pin(r)['x'], pin(r)['z']) for r in routes if r['mode'] != 'foot' and pin(r)]
EJ = json.load(open(a.entries)); ENT = [(e['x'], e['z']) if isinstance(e, dict) else (e[0], e[1]) for e in (EJ['entries'] if isinstance(EJ, dict) else EJ)]
GATES = [(g['x'], g['z'], (g.get('design_width_m') or [78])[0] / 2 + 10) for g in RJ.get('heavy_gates', []) if isinstance(g, dict) and 'x' in g]

KEEPS = [  # name, distance fn, threshold beyond piece radius
    ('vehicle_lane', lambda x, z: VT.query((x, z))[0], 14.0),
    ('foot_strip', lambda x, z: FT.query((x, z))[0], 3.0),
    ('beetle', lambda x, z: BT.query((x, z))[0], 40.0),
    ('pinch', lambda x, z: min([math.hypot(x - px, z - pz) for px, pz in PIN] or [1e9]), 60.0),
    ('entry', lambda x, z: min([math.hypot(x - ex, z - ez) for ex, ez in ENT] or [1e9]), 150.0),
    ('gate', lambda x, z: min([math.hypot(x - gx, z - gz) - gr for gx, gz, gr in GATES] or [1e9]), 0.0)]
def keep_ok(p, x, z):
    r = rad(p)
    for name, fn, thr in KEEPS:
        d_new = fn(x, z) - r; d_old = fn(p['x'], p['z']) - r
        if d_new < min(thr, d_old) - 0.01: return name
    return None

sel = [i for i, p in enumerate(P) if p['role'] == 'texture' and p['pocket'] in pk_set]
other = [p for i, p in enumerate(P) if i not in set(sel)]
OT = cKDTree([(p['x'], p['z']) for p in other]); orad = np.array([rad(p) for p in other])
def hits_other(x, z, r):
    for j in OT.query_ball_point((x, z), r + 20.0):
        if math.hypot(x - other[j]['x'], z - other[j]['z']) < 0.7 * (r + orad[j]): return True
    return False

stats = {'pockets': sorted(pk_set), 'pieces_in': len(sel)}
np.random.seed(a.seed)
newpos = {}; dropped = []; clumps_out = []
for pk in sorted(pk_set):
    idx = [i for i in sel if P[i]['pocket'] == pk]
    X = np.array([(P[i]['x'], P[i]['z']) for i in idx])
    k = max(1, int(round(len(idx) / a.per)))
    _, lab = kmeans2(X, k, minit='++', seed=a.seed, iter=30)
    groups = [[idx[j] for j in range(len(idx)) if lab[j] == c] for c in range(k)]
    # split groups over 6, then fold singletons into the nearest group with room
    out = []
    for g in groups:
        while len(g) > 6:
            G = np.array([(P[i]['x'], P[i]['z']) for i in g]); _, l2 = kmeans2(G, 2, minit='++', seed=a.seed)
            g1 = [g[j] for j in range(len(g)) if l2[j] == 0]; g2 = [g[j] for j in range(len(g)) if l2[j] == 1]
            if not g1 or not g2: g1, g2 = g[:len(g) // 2], g[len(g) // 2:]
            out.append(g1 if len(g1) <= len(g2) else g2); g = g2 if len(g1) <= len(g2) else g1
        if g: out.append(g)
    def cen(g): return np.mean([(P[i]['x'], P[i]['z']) for i in g], 0)
    singles = [g for g in out if len(g) == 1]; out = [g for g in out if len(g) > 1]
    for s in singles:
        c0 = np.array((P[s[0]]['x'], P[s[0]]['z']))
        room = sorted([g for g in out if len(g) < 6], key=lambda g: np.hypot(*(cen(g) - c0)))
        if room and np.hypot(*(cen(room[0]) - c0)) < 120: room[0].append(s[0])
        else: dropped.append(s[0])
    # pack each group: biggest piece at the centroid, the rest round it touching
    for g in out:
        g = sorted(g, key=lambda i: -rad(P[i])); c = cen(g) + np.random.uniform(-a.jitter_m, a.jitter_m, 2); placed = []; a0 = np.random.uniform(0, 1); sq = np.random.uniform(0.75, 1.25)
        for n, i in enumerate(g):
            p = P[i]; r = rad(p); ok = False
            cands = [(c[0], c[1])] if n == 0 else []
            if n > 0:
                for ring in (1.0, 1.35, 1.7):
                    for s in range(12):
                        ang = 2 * math.pi * (s / 12.0 + 0.37 * n + a0)
                        ref = P[g[0]]; d = a.touch * (rad(ref) + r) * ring * sq
                        cands.append((c[0] + d * math.cos(ang), c[1] + d * math.sin(ang)))
            cands.append((p['x'], p['z']) if n == 0 else cands[-1])
            for (x, z) in cands:
                if any(math.hypot(x - qx, z - qz) < a.touch * (r + qr) * 0.9 for qx, qz, qr in placed): continue
                if keep_ok(p, x, z) or hits_other(x, z, r): continue
                placed.append((x, z, r)); newpos[i] = (x, z); ok = True; break
            if not ok: dropped.append(i)
        mem = [i for i in g if i in newpos]
        if len(mem) == 1: dropped.append(mem[0]); newpos.pop(mem[0])
        elif mem: clumps_out.append({'pocket': pk, 'members': mem})

# clump-to-clump gaps; merge two clumps whose edges are closer than gap_m if they fit in 6, else report
def ext(cl):
    xs = [(newpos[i][0], newpos[i][1], rad(P[i])) for i in cl['members']]
    cx = np.mean([q[0] for q in xs]); cz = np.mean([q[1] for q in xs])
    return cx, cz, max(math.hypot(q[0] - cx, q[1] - cz) + q[2] for q in xs)
# push clumps apart (whole clump moves) where open ground between two clumps is under gap_m; a move must keep every keep
for it in range(40):
    E = [ext(c) for c in clumps_out]; moved = 0
    for u in range(len(E)):
        for v in range(u + 1, len(E)):
            dx = E[v][0] - E[u][0]; dz = E[v][1] - E[u][1]; dd = math.hypot(dx, dz) + 1e-6
            deficit = a.gap_m - (dd - E[u][2] - E[v][2])
            if deficit <= 0: continue
            for cl, sgn in ((clumps_out[u], -1), (clumps_out[v], 1)):
                sx = sgn * dx / dd * (deficit / 2 + 0.5); sz = sgn * dz / dd * (deficit / 2 + 0.5)
                if all(not keep_ok(P[i], newpos[i][0] + sx, newpos[i][1] + sz) and not hits_other(newpos[i][0] + sx, newpos[i][1] + sz, rad(P[i])) for i in cl['members']):
                    for i in cl['members']: newpos[i] = (newpos[i][0] + sx, newpos[i][1] + sz)
                    moved += 1
    if not moved: break
# clumps still too close after pushing: merge when the pair fits in 6, else thin the smaller one from the near side
for it in range(60):
    E = [ext(c) for c in clumps_out]; bad = None
    for u in range(len(E)):
        for v in range(u + 1, len(E)):
            if math.hypot(E[v][0] - E[u][0], E[v][1] - E[u][1]) - E[u][2] - E[v][2] < a.gap_m - 0.01: bad = (u, v); break
        if bad: break
    if not bad: break
    u, v = bad; cu, cv = clumps_out[u], clumps_out[v]
    if len(cu['members']) + len(cv['members']) <= 6:
        cu['members'] += cv['members']; clumps_out.pop(v); stats['merged'] = stats.get('merged', 0) + 1
    else:
        sm, bg = (cu, cv) if len(cu['members']) <= len(cv['members']) else (cv, cu); eb = ext(bg)
        far = min(sm['members'], key=lambda i: math.hypot(newpos[i][0] - eb[0], newpos[i][1] - eb[1]))
        sm['members'].remove(far); newpos.pop(far); dropped.append(far); stats['thinned'] = stats.get('thinned', 0) + 1
        if len(sm['members']) < 2:
            for i in sm['members']: newpos.pop(i); dropped.append(i)
            clumps_out.remove(sm)
E = [ext(c) for c in clumps_out]
gaps = []
for u in range(len(E)):
    best = 1e9
    for v in range(len(E)):
        if u != v: best = min(best, math.hypot(E[u][0] - E[v][0], E[u][1] - E[v][1]) - E[u][2] - E[v][2])
    gaps.append(best)
gaps = np.array(gaps)

Pout = []
for i, p in enumerate(P):
    if i in set(dropped): continue
    q = dict(p)
    if i in newpos:
        q['x'] = round(newpos[i][0], 2); q['z'] = round(newpos[i][1], 2); q['clump30'] = 1
    Pout.append(q)
for n, c in enumerate(clumps_out):
    for i in c['members']: pass
sizes = [len(c['members']) for c in clumps_out]
move = [math.hypot(newpos[i][0] - P[i]['x'], newpos[i][1] - P[i]['z']) for i in newpos]
stats.update({'clumps': len(clumps_out), 'clump_size_hist': {s: sizes.count(s) for s in range(1, 8) if sizes.count(s)},
              'pieces_kept': len(newpos), 'pieces_dropped': len(dropped), 'move_median_m': round(float(np.median(move)), 1), 'move_max_m': round(max(move), 1),
              'clump_radius_median_m': round(float(np.median([e[2] for e in E])), 1),
              'gap_to_nearest_clump_m': {'min': round(float(gaps.min()), 1), 'p10': round(float(np.percentile(gaps, 10)), 1), 'median': round(float(np.median(gaps)), 1)},
              'gaps_under_gap_m': int((gaps < a.gap_m).sum()),
              'pieces_total_out': len(Pout)})
D2 = dict(D); D2['pieces'] = Pout
D2['_comment'] = (D.get('_comment', '') + ' | REFILL 30 cond 4: texture carpets of pockets %s regrouped into clumps of 2-6 (texclump.py)' % a.pockets)
json.dump(D2, open(a.out, 'w'), indent=0)
print('TEXCLUMP', json.dumps(stats))
