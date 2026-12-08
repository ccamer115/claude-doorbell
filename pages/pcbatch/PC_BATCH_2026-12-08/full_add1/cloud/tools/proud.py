# exact: max distance from the convex hull surface (dense samples) to the drawn triangles, per hull
import json, numpy as np, collections, sys
from scipy.spatial import ConvexHull
def pt_tri(p, a, b, c):
    # Ericson closest point on triangle
    ab, ac, ap = b - a, c - a, p - a
    d1, d2 = ab @ ap, ac @ ap
    if d1 <= 0 and d2 <= 0: return np.linalg.norm(p - a)
    bp = p - b; d3, d4 = ab @ bp, ac @ bp
    if d3 >= 0 and d4 <= d3: return np.linalg.norm(p - b)
    vc = d1 * d4 - d3 * d2
    if vc <= 0 and d1 >= 0 and d3 <= 0: v = d1 / (d1 - d3); return np.linalg.norm(p - (a + v * ab))
    cp = p - c; d5, d6 = ab @ cp, ac @ cp
    if d6 >= 0 and d5 <= d6: return np.linalg.norm(p - c)
    vb = d5 * d2 - d1 * d6
    if vb <= 0 and d2 >= 0 and d6 <= 0: w = d2 / (d2 - d6); return np.linalg.norm(p - (a + w * ac))
    va = d3 * d6 - d5 * d4
    if va <= 0 and (d4 - d3) >= 0 and (d5 - d6) >= 0:
        w = (d4 - d3) / ((d4 - d3) + (d5 - d6)); return np.linalg.norm(p - (b + w * (c - b)))
    den = 1 / (va + vb + vc); v, w = vb * den, vc * den
    return np.linalg.norm(p - (a + ab * v + ac * w))
vis = json.load(open("../vis/vis_pillar.json"))
g = json.load(open("add1_geom.json"))
for nm, e in g["draw"].items():
    sg = 1 if nm.startswith("+") else -1
    lo, hi = np.array(e["box"][0]) - 0.01, np.array(e["box"][1]) + 0.01
    T = [np.array(t["t"]) for t in vis if all((lo <= np.array(p)).all() and (np.array(p) <= hi).all() for p in t["t"])]
    V = np.array(e["points"]); h = ConvexHull(V)
    worst = (0, None)
    for s in h.simplices:
        A = V[s]
        for u in np.linspace(0, 1, 13):
            for v in np.linspace(0, 1 - u, max(2, int(13 * (1 - u)))):
                p = A[0] + u * (A[1] - A[0]) + v * (A[2] - A[0])
                d = min(pt_tri(p, *t) for t in T)
                if d > worst[0]: worst = (d, p)
    print(nm, "drawn tris in box", len(T), "max hull-surface gap to drawn %.4f at" % worst[0], np.round(worst[1], 3))
