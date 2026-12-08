# ADD1 data: clip the Elephant aft jamb collision pieces (lab shapes 3 +x, 4 -x) at y=2.30
# and build convex hulls for the drawn rear pillars (+ back plate) and posts. glTF/model frame.
import json, sys, collections
import numpy as np
from scipy.spatial import ConvexHull
lab = json.load(open("../lab_model.json"))
Y = 2.30
def pts_of(i):
    s = lab["shapes"][i]; p = s["points"]; return np.array(p).reshape(-1, 3)
def clip_above(P, y):
    h = ConvexHull(P)
    edges = set()
    for s in h.simplices:
        for a in range(3):
            i, j = sorted((s[a], s[(a + 1) % 3])); edges.add((i, j))
    out = [p for p in P[h.vertices] if p[1] >= y - 1e-9]
    for i, j in edges:
        a, b = P[i], P[j]
        if (a[1] - y) * (b[1] - y) < 0:
            t = (y - a[1]) / (b[1] - a[1]); out.append(a + t * (b - a))
    Q = np.array(out); hq = ConvexHull(Q)
    return Q[hq.vertices], h, hq
res = {}
for i, tag in ((3, "+x"), (4, "-x")):
    P = pts_of(i)
    Q, h, hq = clip_above(P, Y)
    lo, hi = P.min(0), P.max(0)
    res[tag] = {"shape": i, "orig_box": [lo.round(3).tolist(), hi.round(3).tolist()],
                "orig_vol": h.volume, "clip_vol": hq.volume, "points": Q.round(5).tolist()}
    print(tag, "shape", i, "pts", len(P), "-> clipped", len(Q), "box", lo.round(3), hi.round(3),
          "clip miny %.4f maxy %.4f" % (Q[:, 1].min(), Q[:, 1].max()), "vol %.3f -> %.3f" % (h.volume, hq.volume))
# drawn pillars/posts
vis = json.load(open("../vis/vis_pillar.json"))
key = lambda p: (round(p[0], 3), round(p[1], 3), round(p[2], 3))
def clusters(sg):
    T = [t["t"] for t in vis if all(sg * p[0] > 0 for p in t["t"])]
    par = {}
    def f(a):
        while par.setdefault(a, a) != a: a = par[a]
        return a
    for P in T:
        ks = [key(p) for p in P]
        for k in ks[1:]: par[f(k)] = f(ks[0])
    cl = collections.defaultdict(list)
    for P in T: cl[f(key(P[0]))].append(P)
    return list(cl.values())
def bb(L, sg):
    ps = np.array([p for P in L for p in P]); ps[:, 0] *= sg
    return ps.min(0), ps.max(0)
def near(a, b): return all(abs(x - y) < 0.006 for x, y in zip(a, b))
for sg, tag in ((1, "+x"), (-1, "-x")):
    C = clusters(sg)
    pil = [L for L in C if near(bb(L, sg)[0], (6.08, 0.99, -13.5)) and near(bb(L, sg)[1], (6.85, 8.5, -12.8))]
    plate = [L for L in C if near(bb(L, sg)[0], (6.08, 1.59, -13.53)) and near(bb(L, sg)[1], (6.85, 2.79, -13.5))]
    post = [L for L in C if near(bb(L, sg)[0], (6.16, 1.49, -12.29)) and near(bb(L, sg)[1], (6.25, 8.5, -12.11))]
    assert len(pil) == 1 and len(plate) == 1 and len(post) == 1, (len(pil), len(plate), len(post))
    for nm, Ls in (("pillar", pil + plate), ("pillar_only", pil), ("post", post)):
        tris = [np.array(P) for L in Ls for P in L]
        V = np.unique(np.round(np.concatenate(tris), 5), axis=0)
        h = ConvexHull(V)
        # how far does the hull stand proud of the drawn surface: sample hull faces, distance to nearest drawn tri (approx by point sampling of drawn tris)
        samp = []
        for P in tris:
            for u in np.linspace(0, 1, 9):
                for v in np.linspace(0, 1 - u, max(2, int(9 * (1 - u)))):
                    samp.append(P[0] + u * (P[1] - P[0]) + v * (P[2] - P[0]))
        samp = np.array(samp)
        hs = []
        for s in h.simplices:
            A = V[s]
            for u in np.linspace(0, 1, 7):
                for v in np.linspace(0, 1 - u, max(2, int(7 * (1 - u)))):
                    hs.append(A[0] + u * (A[1] - A[0]) + v * (A[2] - A[0]))
        hs = np.array(hs)
        dmax = 0.0
        for k in range(0, len(hs), 500):
            d = np.sqrt(((hs[k:k + 500, None, :] - samp[None, :, :]) ** 2).sum(-1)).min(1)
            dmax = max(dmax, d.max())
        res.setdefault("draw", {})[tag + nm] = {"points": V[h.vertices].round(5).tolist(), "nverts": len(V), "hullverts": len(h.vertices),
                                               "proud_max": round(float(dmax), 4), "box": [V.min(0).round(3).tolist(), V.max(0).round(3).tolist()]}
        print(tag, nm, "verts", len(V), "hull", len(h.vertices), "hull surface max dist to drawn (sampled) %.4f" % dmax, V.min(0).round(3), V.max(0).round(3))
json.dump(res, open("add1_geom.json", "w"), indent=1)
