import sys, json, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
col = json.load(open('/home/user/w/shell/lab/tree/assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json'))
def boxpts(w): return np.array([[x, y, z] for x in (w[0][0], w[1][0]) for y in (w[0][1], w[1][1]) for z in (w[0][2], w[1][2])], float)
def hs_of_points(pts):
    h = ConvexHull(pts); return [(tuple(e[:3]), -e[3]) for e in h.equations]
def solve(hs):
    A = np.array([a for a, b in hs], float); b = np.array([bb for a, bb in hs], float)
    n = np.linalg.norm(A, axis=1); A = A / n[:, None]; b = b / n
    res = linprog([0, 0, 0, -1], A_ub=np.hstack([A, np.ones((len(A), 1))]), b_ub=b, bounds=[(None, None)] * 3 + [(0, None)], method='highs')
    if not res.success or res.x[3] < 0.005: return None
    hi = HalfspaceIntersection(np.hstack([A, -b[:, None]]), res.x[:3]); v = hi.intersections; h = ConvexHull(v)
    return v[h.vertices]
def minus(pts, cut):
    pieces = []; keep = []; base = hs_of_points(pts)
    if solve(base + cut) is None: return None
    for (a, b) in cut:
        r = solve(base + [(tuple(-np.array(a, float)), -b)] + keep)
        if r is not None: pieces.append(r)
        keep.append((a, b))
    return pieces
def allowed_hull(part, pts):   # every voxel of the cut's hull (within the part) allowed?
    a = np.load('/home/user/w/shell/pods/air%d.npz' % part); air = a['air']; inh = a['inh']; lo = a['lo']; V = float(a['V'])
    eq = ConvexHull(pts).equations
    g = np.stack(np.meshgrid(*[lo[i] + V * (np.arange(air.shape[i]) + 0.5) for i in range(3)], indexing='ij'), -1).reshape(-1, 3)
    m = ((g @ eq[:, :3].T + eq[:, 3]) <= 0).all(1).reshape(air.shape)
    bad = m & inh & ~air
    return int(bad.sum()), float((m & inh).sum() * V**3)
def seg_hits(o, t, pieces):
    o = np.array(o, float); t = np.array(t, float); hits = []
    for k, q in enumerate(pieces):
        eq = ConvexHull(q).equations; t0, t1 = 0.0, 1.0; d = t - o; ok = True
        for e in eq:
            nd = e[:3] @ d; no = e[:3] @ o + e[3]
            if abs(nd) < 1e-12:
                if no > 0: ok = False; break
            elif nd > 0: t1 = min(t1, -no / nd)
            else: t0 = max(t0, -no / nd)
            if t0 > t1: ok = False; break
        if ok: hits.append((k, o + d * t0))
    return hits
