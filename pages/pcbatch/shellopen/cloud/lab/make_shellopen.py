# SHELLOPEN_V68 data builder (cloud lab). Reads the E2 collision file (master 69eb44ca), cuts the drawn opening out of the shell parts it wraps,
# writes data/v68/shellopen/vulture_e2_open_v68.json. Game frame = the collision file's frame (craft local).
import sys, json, hashlib, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
src, out = sys.argv[1], sys.argv[2]
raw = open(src, 'rb').read(); sha = hashlib.sha256(raw).hexdigest()
assert sha.startswith('69eb44ca'), sha
col = json.loads(raw)
S = 0.34526  # ramp top slope (drawn: 3.84 at z -2.5, 0.56 at z 7.0)
def ramp_top(z): return 3.84 - S * (z + 2.5)
# a convex region = list of (a, b) meaning a.x <= b
def box(x0, x1, y0, y1, z0, z1):
    return [((-1,0,0), -x0), ((1,0,0), x1), ((0,-1,0), -y0), ((0,1,0), y1), ((0,0,-1), -z0), ((0,0,1), z1)]
def above_ramp(lift):   # y >= ramp_top(z) + lift  ->  -y - S*z <= -(3.84 - 2.5*S) - lift
    return ((0, -1, -S), -(3.84 - 2.5 * S) - lift)
def tunnel(z0, z1, ytop):   # x +-1.55 (drawn walls +-1.56..1.60), from 2 cm below the ramp's top up to ytop
    bx = box(-1.55, 1.55, -9, ytop, z0, z1)
    return bx[0:2] + [bx[3]] + bx[4:] + [above_ramp(-0.02)]
CUTS = {
    'T1_doorway': tunnel(-3.05, 1.26, 6.05),       # drawn ceiling 6.10 from z -3.0 to 1.25-1.30 (thin fittings at y 4.78, z 0.8-1.1, left out like the light rails)
    'T12_header': tunnel(1.24, 1.52, 4.82),        # under the doorway's back wall (face z 1.28-1.35, bevelled bottom from y 4.84; underside 4.95 from z 1.45)
    'T2_undertail': tunnel(1.48, 8.92, 4.90),      # drawn underside 4.95 from z 1.5 to the channel's back wall at z 8.96 (4.08 behind it; part 8 follows that)
    'I_bay': box(-2.40, 2.40, 4.03, 6.45, -9.18, -3.55),        # drawn bay: floor 4.00, ceiling 6.50, benches from |x| 2.45
    'I_bay_rear': box(-2.03, 2.03, 4.03, 6.45, -3.60, -3.02),   # a box at x -2.39..-2.05 y 4.41-4.51 by the rear corner
    'I_bay_upper': box(-3.05, 3.05, 5.45, 6.45, -9.18, -3.55),  # above the wall rail (y 5.26-5.40); walls at |x| 3.10
    'I_bay_front': box(-2.40, 2.40, 5.02, 6.45, -10.80, -9.15), # above the centre step (top 4.97) and clear of the front wall's fittings
}
def hs_of_points(pts):
    h = ConvexHull(pts); return [(tuple(e[:3]), -e[3]) for e in h.equations]
def solve(hs):
    A = np.array([a for a, b in hs], float); b = np.array([bb for a, bb in hs], float)
    n = np.linalg.norm(A, axis=1); A = A / n[:, None]; b = b / n
    res = linprog([0, 0, 0, -1], A_ub=np.hstack([A, np.ones((len(A), 1))]), b_ub=b, bounds=[(None, None)] * 3 + [(0, None)], method='highs')
    if not res.success or res.x[3] < 0.005: return None   # empty or thinner than 1 cm
    hi = HalfspaceIntersection(np.hstack([A, -b[:, None]]), res.x[:3])
    v = hi.intersections; h = ConvexHull(v)
    return v[h.vertices], h.volume, res.x[3]
def minus(pts, cut):
    pieces = []; keep = []
    base = hs_of_points(pts)
    if solve(base + cut) is None: return None   # no overlap
    for k, (a, b) in enumerate(cut):
        hs = base + [(tuple(-np.array(a, float)), -b)] + keep
        r = solve(hs)
        if r is not None: pieces.append(r)
        keep.append((a, b))
    return pieces
parts = [np.array(p, float) for p in col['parts']]
zones = col['zones']
rep = []
for i, p in enumerate(parts):
    if i in (4,): continue   # the shut ramp: switched off whole while the ramp is down
    cur = [p]; touched = []
    for name, cut in CUTS.items():
        nxt = []
        for q in cur:
            r = minus(q, cut)
            if r is None: nxt.append(q)
            else:
                touched.append(name); nxt += [v for v, vol, th in r]
        cur = nxt
    if touched:
        vol0 = ConvexHull(p).volume; vol1 = sum(ConvexHull(q).volume for q in cur)
        rep.append({'part': i, 'zone': zones[i], 'cuts': sorted(set(touched)), 'aabb': [p.min(0).round(4).tolist(), p.max(0).round(4).tolist()], 'npoints': len(p),
                    'pieces': [[[round(float(c), 4) for c in v] for v in q] for q in cur]})
        print('part %d %s cut by %s: %d pieces, volume %.2f -> %.2f m3 (removed %.2f)' % (i, zones[i], sorted(set(touched)), len(cur), vol0, vol1, vol0 - vol1))
doc = ("SHELLOPEN_V68 (Claude2, 9 Dec 2026; Claude1 6252882643: a walk-in shell stopping direct rounds in the ramp opening is an invisible wall). "
       "While the E2's ramp is down, fps/v68/shellopen/shellopen.gd switches off the shut-ramp part and swaps each listed shell part for its pieces: the part minus the drawn "
       "doorway tunnel, the space under the tail above the ramp and the bay inside (cuts below, craft frame, inside the drawn faces by 2-5 cm). Ramp up: the original parts come back. "
       "Each piece keeps its part's damage zone. aabb + npoints guard the part (no match: nothing changes). Built by make_shellopen.py from the collision file " + sha[:8] + ".")
shut = [{'part': 4, 'zone': zones[4], 'aabb': [parts[4].min(0).round(4).tolist(), parts[4].max(0).round(4).tolist()], 'npoints': len(parts[4])}]
data = {'_doc': doc, 'craft': 'vulture', 'collision_sha256': sha, 'shut': shut, 'replace': rep,
        'cuts': {k: [[list(a), b] for a, b in v] for k, v in CUTS.items()}}
open(out, 'w', newline='\n').write(json.dumps(data, indent=1))
print('pieces total', sum(len(r['pieces']) for r in rep), 'parts', [r['part'] for r in rep])
