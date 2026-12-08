"""EDGECAPS_V68: the sharp edges of a collider dump (tests/v68/edgecaps/edge_dump.gd json), world frame.
   python3 -I edges.py <dump.json> <edges.json> [min_ext_deg=25] [min_len=0.1]
For every box, convex hull and trimesh: each edge where the solid turns by at least min_ext_deg (exterior angle; a trimesh's open
border counts 180), with its two face normals, the inward bisector, the piece's thickness across the edge's end (t: the solid's
extent along the bisector's level direction, capped at 1 m), and the shape it belongs to. Round shapes (sphere, capsule, cylinder)
and heightmaps have no sharp edges. Fiction (a video game)."""
import json, sys, math
import numpy as np
from scipy.spatial import ConvexHull

def xf(a):
    B = np.array(a[:9], float).reshape(3, 3).T   # columns = basis x, y, z
    o = np.array(a[9:12], float)
    return B, o

def world(rec, P):
    Bb, ob = xf(rec["body_xf"]); Bs, os_ = xf(rec["shape_xf"])
    return (P @ Bs.T + os_) @ Bb.T + ob

def box_pts(h):
    hx, hy, hz = h
    return np.array([[sx*hx, sy*hy, sz*hz] for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)], float)

def hull_edges(P):
    """edges of the convex hull of P with the outward normals of their two faces (coplanar facets merged)"""
    if len(P) < 4: return []
    try:
        H = ConvexHull(P)
    except Exception:
        return []
    eq = H.equations   # n.x + d <= 0 inside
    # merge coplanar facets: key by rounded plane
    fid = {}
    planes = []
    for i, e in enumerate(eq):
        k = tuple(np.round(e, 4))
        if k not in fid:
            fid[k] = len(planes); planes.append(e)
        fid[i] = fid[k]
    edges = {}
    for i, s in enumerate(H.simplices):
        for a, b in ((s[0], s[1]), (s[1], s[2]), (s[2], s[0])):
            k = (min(a, b), max(a, b))
            edges.setdefault(k, set()).add(fid[i])
    out = []
    for (a, b), fs in edges.items():
        fs = sorted(fs)
        if len(fs) != 2: continue   # inside a merged face
        n1 = np.array(planes[fs[0]][:3]); n2 = np.array(planes[fs[1]][:3])
        out.append((P[a], P[b], n1, n2))
    # collinear hull edges on the same face pair: join them
    return join(out)

def join(es):
    groups = {}
    for a, b, n1, n2 in es:
        k = (tuple(np.round(n1, 3)), tuple(np.round(n2, 3)))
        k2 = (k[1], k[0])
        kk = k if k in groups or k2 not in groups else k2
        groups.setdefault(kk, []).append((a, b, n1, n2))
    out = []
    for k, L in groups.items():
        d = np.cross(L[0][2], L[0][3]); nd = np.linalg.norm(d)
        if nd < 1e-9: continue
        d /= nd
        # segments on one line (same face pair = same line for a convex piece)
        ts = []
        for a, b, _, _ in L: ts += [float(np.dot(a, d)), float(np.dot(b, d))]
        a0 = L[0][0]
        base = a0 - d * np.dot(a0, d)
        out.append((base + d * min(ts), base + d * max(ts), L[0][2], L[0][3]))
    return out

def tri_edges(F, backface):
    """sharp edges of a triangle soup (welded at 1 mm): convex creases and open borders"""
    T = F.reshape(-1, 3, 3)
    key = lambda p: tuple(np.round(p / 0.001).astype(np.int64))
    N = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    ln = np.linalg.norm(N, axis=1); ok = ln > 1e-12
    N[ok] /= ln[ok, None]
    em = {}
    for i, t in enumerate(T):
        if not ok[i]: continue
        for j in range(3):
            a, b, c = t[j], t[(j + 1) % 3], t[(j + 2) % 3]
            ka, kb = key(a), key(b)
            k = (min(ka, kb), max(ka, kb))
            em.setdefault(k, []).append((i, a, b, c))
    out = []
    for k, L in em.items():
        if len(L) == 1:
            i, a, b, c = L[0]
            n = N[i]
            # an open border: the sheet ends here (a 180 deg turn); the "other face" is the sheet's back
            out.append((a, b, n, -n if backface else n, 180.0, True))
        elif len(L) == 2:
            (i, a, b, c), (j, _, _, c2) = L
            n1, n2 = N[i], N[j]
            cosang = float(np.clip(np.dot(n1, n2), -1, 1))
            turn = math.degrees(math.acos(cosang))
            convex = np.dot(n1, c2 - a) < -1e-6   # the other triangle bends away behind this one's plane
            if convex: out.append((a, b, n1, n2, turn, False))
    return out

def main():
    src, dst = sys.argv[1], sys.argv[2]
    min_ext = float(sys.argv[3]) if len(sys.argv) > 3 else 25.0
    min_len = float(sys.argv[4]) if len(sys.argv) > 4 else 0.1
    D = json.load(open(src))
    out = []
    for si, rec in enumerate(D["shapes"]):
        t = rec["type"]
        es = []
        if t in ("box", "convex"):
            P = box_pts(rec["half"]) if t == "box" else np.array(rec["points"], float).reshape(-1, 3)
            W = world(rec, P)
            for a, b, n1, n2 in hull_edges(W):
                turn = math.degrees(math.acos(float(np.clip(np.dot(n1, n2), -1, 1))))
                es.append((a, b, n1, n2, turn, False, W))
        elif t == "concave":
            F = world(rec, np.array(rec["faces"], float).reshape(-1, 3))
            for a, b, n1, n2, turn, border in tri_edges(F, rec.get("backface", False)):
                es.append((a, b, n1, n2, turn, border, None))
        for a, b, n1, n2, turn, border, W in es:
            L = float(np.linalg.norm(b - a))
            if turn < min_ext or L < min_len: continue
            d = (b - a) / L
            bis = -(n1 + n2)
            if np.linalg.norm(bis) < 1e-6: bis = -n1   # a sheet's border: inward = into the sheet's plane, away from the edge
            bis = bis - d * np.dot(bis, d)
            if border:
                # inward along the sheet, perpendicular to the edge
                bis = np.cross(n1, d)
            bis /= max(np.linalg.norm(bis), 1e-9)
            # thickness across the end (convex pieces): extent of the piece along the bisector's level part, from the edge
            th = 0.0
            if W is not None:
                lv = bis.copy(); lv[1] = 0.0
                if np.linalg.norm(lv) > 1e-6:
                    lv /= np.linalg.norm(lv)
                    perp = np.cross([0, 1, 0], lv)
                    # the piece's width across the end: its extent perpendicular to the bisector (level)
                    pr = (W - a) @ perp
                    th = float(min(pr.max() - pr.min(), 1.0))
            out.append({"s": si, "node": rec.get("node", ""), "type": t, "a": [round(float(x), 4) for x in a], "b": [round(float(x), 4) for x in b],
                        "len": round(L, 4), "turn": round(turn, 1), "up_deg": round(math.degrees(math.acos(min(1.0, abs(float(d[1]))))), 1),
                        "n1": [round(float(x), 4) for x in n1], "n2": [round(float(x), 4) for x in n2], "bis": [round(float(x), 4) for x in bis],
                        "border": border, "t": round(th, 4)})
    json.dump({"src": src, "min_ext_deg": min_ext, "min_len": min_len, "edges": out}, open(dst, "w"))
    import collections
    print("EDGES: %d sharp edges from %d shapes; up_deg<=60: %d; by type %s" % (len(out), len(D["shapes"]),
          sum(1 for e in out if e["up_deg"] <= 60), dict(collections.Counter(e["type"] for e in out))))

if __name__ == "__main__":
    main()
