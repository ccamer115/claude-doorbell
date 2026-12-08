"""EDGECAPS_V68 Elephant cap variants on the model lab (lab_model.json: 64 hulls + box ground, top y 0). Fiction: a video game.
usage: python3 -I eleph_caps.py <lab_model.json> <variant> <ground_top_y> <out json>
variants: none | plan[:top=..:yb=1.55] (per-unit skirts inside each unit's plan footprint + gap fills; the e68 form) | outline[:top=..:foot=1:cyl=1] (per-unit skirts on the units' own outlines + gap fills; the e68 form) | strip (one box per side flush with the tracks' outermost plane, ground to 0.40 m, each run of tracks incl. the 0.47 m gaps; the 5.1 m mid gap stays open)
          | strip2 (strip, 0.20 m high) | plate (per track a box flush with the outer plane, ground to 1.88 m + strip in the gaps)"""
import json, sys, copy
lab_p, var, gy, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4]
opt = dict(kv.split("=") for kv in var.split(":")[1:]); var = var.split(":")[0]   # e.g. fix:inset=0.02:top=0.40:foot=1
inset = float(opt.get("inset", 0.0)); top_y = float(opt.get("top", 0.40)); foot = opt.get("foot", "1") == "1"
L = json.load(open(lab_p)); sh = L["shapes"]
I = [1, 0, 0, 0, 1, 0, 0, 0, 1]
def rec(node, lo, hi, layer=4):
    return {"body_rid": 9100, "shape_i": 0, "node": node, "layer": layer, "mask": 0, "mode": 0, "type": "box",
            "half": [(hi[k] - lo[k]) / 2 for k in range(3)], "shape_xf": I + [(hi[k] + lo[k]) / 2 for k in range(3)], "body_xf": I + [0, 0, 0]}
def pts(s):
    p = s["points"]; o = s["shape_xf"][9:]
    return [(p[i] + o[0], p[i + 1] + o[1], p[i + 2] + o[2]) for i in range(0, len(p), 3)]
tracks = {}
for i, s in enumerate(sh):
    if s["type"] != "convex": continue
    P = pts(s); xs = [p[0] for p in P]; ys = [p[1] for p in P]; zs = [p[2] for p in P]
    if min(ys) < 0.05 and max(ys) < 2.5 and (min(xs) > 6.5 or max(xs) < -6.5):
        side = 1 if min(xs) > 0 else -1
        tracks.setdefault(side, []).append((min(zs), max(zs), max(xs) if side > 0 else min(xs), P))
add = []
for side, T in tracks.items():
    T.sort(); outer = max(t[2] for t in T) if side > 0 else min(t[2] for t in T)
    th = 0.14
    outer = outer - inset if side > 0 else outer + inset   # pulled in from the tracks' outermost vertex plane
    xa, xb = (outer - th, outer) if side > 0 else (outer, outer + th)
    runs = [[T[0][0], T[0][1]]]   # track runs joined across gaps narrower than the capsule (0.70 m); the 5.1 m mid gap stays open
    for t in T[1:]:
        if t[0] - runs[-1][1] < 0.70: runs[-1][1] = t[1]
        else: runs.append([t[0], t[1]])
    if var in ("strip", "strip2", "fix"):
        top = {"strip": 0.40, "strip2": 0.20}.get(var, top_y)
        for k, r in enumerate(runs):
            add.append(rec("/root/TrackStrip%+d_%d" % (side, k), [xa, gy - 0.2, r[0]], [xb, top, r[1]]))
    elif var == "plan":   # per track unit: the unit's plan footprint (x-z projection of the unit below 1.55 m, where an upright body has its full
        # radius), clipped to the outer 0.14 m, ground to `top`. Under each end's slanted underside it reaches only as far as the end does higher up,
        # so an upright body is stopped where the drawn end stops it. Units closer than the body (0.47 m gaps) are bridged.
        from scipy.spatial import ConvexHull
        import numpy as np
        top = top_y; YB = float(opt.get("yb", 1.55))
        prisms = []
        for t in T:
            H = np.array(t[3]); hull = ConvexHull(H)
            Q = [q for q in H if q[1] <= YB]
            for tri in hull.simplices:
                for a_, b_ in ((tri[0], tri[1]), (tri[1], tri[2]), (tri[2], tri[0])):
                    pa, pb = H[a_], H[b_]
                    if (pa[1] - YB) * (pb[1] - YB) < 0:
                        f = (YB - pa[1]) / (pb[1] - pa[1]); Q.append(pa + f * (pb - pa))
            Q2 = np.array([[q[0], q[2]] for q in Q]); V2 = Q2[ConvexHull(Q2).vertices]
            xo = V2[:, 0].max() if side > 0 else V2[:, 0].min(); cut = xo - 0.14 if side > 0 else xo + 0.14
            poly = []
            for k in range(len(V2)):
                a2, b2 = V2[k], V2[(k + 1) % len(V2)]
                ina = a2[0] >= cut if side > 0 else a2[0] <= cut
                inb = b2[0] >= cut if side > 0 else b2[0] <= cut
                if ina: poly.append(a2)
                if ina != inb:
                    f = (cut - a2[0]) / (b2[0] - a2[0]); poly.append(a2 + f * (b2 - a2))
            snap = float(opt.get("snap", 0.01))   # outline vertices within `snap` of the outermost plane go ON it: one flat outer face, no shallow
            poly = [[xo if abs(x - xo) < snap else x, z] for x, z in poly]   # upright bends (a 0.2 deg bend at z -7.75 locked bodies); <= 6 mm proud
            pts3 = [[float(x), y, float(z)] for x, z in poly for y in (gy - 0.2, top)]
            prisms.append((t, pts3))
            add.append({"body_rid": 9100, "shape_i": 0, "node": "/root/TrackSkirt%+d_%d" % (side, len(prisms) - 1), "layer": 4, "mask": 0, "mode": 0,
                        "type": "convex", "points": [v for q in pts3 for v in q], "shape_xf": I + [0, 0, 0], "body_xf": I + [0, 0, 0]})
        for k in range(len(prisms) - 1):
            (ta, pa3), (tb, pb3) = prisms[k], prisms[k + 1]
            if tb[0] - ta[1] < 0.70:
                za = max(q[2] for q in pa3); zb = min(q[2] for q in pb3)
                br = [q for q in pa3 if q[2] >= za - 0.3] + [q for q in pb3 if q[2] <= zb + 0.3]
                add.append({"body_rid": 9100, "shape_i": 0, "node": "/root/TrackGapFill%+d_%d" % (side, k), "layer": 4, "mask": 0, "mode": 0,
                            "type": "convex", "points": [v for q in br for v in q], "shape_xf": I + [0, 0, 0], "body_xf": I + [0, 0, 0]})
    elif var == "outline":   # e68 shipped form: per track unit, the unit's own outline below `top` (projected on the ground plane), clipped to its outer
        # 0.14 m, ground to `top`; consecutive units closer than the body (0.47 m gaps) bridged by the hull of their facing ends. Follows the drawn outer
        # face (no flat plane proud of a chamfer); under each unit's rounded end it reaches only as far as the end does at `top` (below the body).
        from scipy.spatial import ConvexHull
        import numpy as np
        top = top_y
        prisms = []
        for t in T:
            H = np.array(t[3])
            hull = ConvexHull(H)
            Q = [q for q in H if q[1] <= top]
            for tri in hull.simplices:
                for a_, b_ in ((tri[0], tri[1]), (tri[1], tri[2]), (tri[2], tri[0])):
                    pa, pb = H[a_], H[b_]
                    if (pa[1] - top) * (pb[1] - top) < 0:
                        f = (top - pa[1]) / (pb[1] - pa[1]); Q.append(pa + f * (pb - pa))
            Q2 = np.array([[q[0], q[2]] for q in Q])
            xo = Q2[:, 0].max() if side > 0 else Q2[:, 0].min()
            cut = xo - 0.14 if side > 0 else xo + 0.14
            Q2 = Q2[(Q2[:, 0] >= cut - 1e-6) if side > 0 else (Q2[:, 0] <= cut + 1e-6)]
            # clip the projected outline at x = cut (add the outline's crossings of that line)
            hp = ConvexHull(np.array([[q[0], q[2]] for q in Q]))
            V2 = np.array([[q[0], q[2]] for q in Q])[hp.vertices]
            poly = []
            for k in range(len(V2)):
                a2, b2 = V2[k], V2[(k + 1) % len(V2)]
                ina = a2[0] >= cut if side > 0 else a2[0] <= cut
                inb = b2[0] >= cut if side > 0 else b2[0] <= cut
                if ina: poly.append(a2)
                if ina != inb:
                    f = (cut - a2[0]) / (b2[0] - a2[0]); poly.append(a2 + f * (b2 - a2))
            poly = np.array(poly)
            pts3 = [[float(x), y, float(z)] for x, z in poly for y in (gy - 0.2, top)]
            prisms.append((t, pts3))
            add.append({"body_rid": 9100, "shape_i": 0, "node": "/root/TrackSkirt%+d_%d" % (side, len(prisms) - 1), "layer": 4, "mask": 0, "mode": 0,
                        "type": "convex", "points": [v for q in pts3 for v in q], "shape_xf": I + [0, 0, 0], "body_xf": I + [0, 0, 0]})
        for k in range(len(prisms) - 1):
            (ta, pa3), (tb, pb3) = prisms[k], prisms[k + 1]
            if tb[0] - ta[1] < 0.70:
                za = max(q[2] for q in pa3); zb = min(q[2] for q in pb3)
                br = [q for q in pa3 if q[2] >= za - 0.25] + [q for q in pb3 if q[2] <= zb + 0.25]
                add.append({"body_rid": 9100, "shape_i": 0, "node": "/root/TrackGapFill%+d_%d" % (side, k), "layer": 4, "mask": 0, "mode": 0,
                            "type": "convex", "points": [v for q in br for v in q], "shape_xf": I + [0, 0, 0], "body_xf": I + [0, 0, 0]})
    elif var == "plate":
        for k, t in enumerate(T):
            add.append(rec("/root/TrackPlate%+d_%d" % (side, k), [xa, gy - 0.2, t[0]], [xb, 1.88, t[1]]))
        for k in range(len(T) - 1):
            if T[k + 1][0] - T[k][1] < 0.70: add.append(rec("/root/TrackGap%+d_%d" % (side, k), [xa, gy - 0.2, T[k][1]], [xb, 0.40, T[k + 1][0]]))
if var in ("fix", "outline", "plan") and foot:   # the slanted strut (piece 39) ends 0.14-0.25 m over the bay floor: fill under its foot, inside its own outline
    for s in sh:
        if s.get("shape_i") == 39 and s["type"] == "convex":
            P = pts(s); low = sorted(P, key=lambda p: p[1])[:4]
            fp = []
            for p in low: fp += [p[0], p[1] + 0.01, p[2], p[0], 1.43, p[2]]
            add.append({"body_rid": 9100, "shape_i": 0, "node": "/root/StrutFoot39", "layer": 4, "mask": 0, "mode": 0, "type": "convex",
                        "points": fp, "shape_xf": I + [0, 0, 0], "body_xf": I + [0, 0, 0]})
            if opt.get("cyl", "1") == "1":   # a true cylinder (r 0.04) on the strut's lower -x upright edge, from under the floor to its kink
                lo = min(P, key=lambda p: p[0] + 10 * abs(p[1] - 1.66))   # (5.473, 1.664, 9.011)
                hi = min(P, key=lambda p: abs(p[1] - 2.655))              # (5.308, 2.655, 9.036)
                d = [hi[k] - lo[k] for k in range(3)]; t = (1.43 - lo[1]) / d[1]
                a0 = [lo[k] + d[k] * t for k in range(3)]
                ax = [hi[k] - a0[k] for k in range(3)]; ln = sum(v * v for v in ax) ** 0.5; u = [v / ln for v in ax]
                e0 = [u[1], -u[0], 0.0]; n0 = sum(v * v for v in e0) ** 0.5; e0 = [v / n0 for v in e0]
                e2 = [e0[1] * u[2] - e0[2] * u[1], e0[2] * u[0] - e0[0] * u[2], e0[0] * u[1] - e0[1] * u[0]]   # x cross y: right-handed
                mid = [(a0[k] + hi[k]) / 2 for k in range(3)]
                add.append({"body_rid": 9100, "shape_i": 0, "node": "/root/StrutEdge39", "layer": 4, "mask": 0, "mode": 0, "type": "cylinder",
                            "radius": 0.04, "height": ln, "shape_xf": e0 + u + e2 + mid, "body_xf": I + [0, 0, 0]})
if var == "plan" and opt.get("p48", "1") == "1":   # the -x hull wall (piece 48, a box from y 0.96) ends at z -11.97 beside the lowered ramp's side:
    # its inner upright rear edge (x -6.25) locked a body on the sand there (walk-in, ride heights -0.15 and +0.03). A true cylinder r 0.04 on that
    # drawn edge, from the wall's bottom (0.96 m) to 2.4 m; nothing below the wall (no post in the open).
    for s in sh:
        if s.get("shape_i") == 48 and s["type"] == "convex":
            P = pts(s); x0 = max(p[0] for p in P); z0 = min(p[2] for p in P); y0 = min(p[1] for p in P)
            add.append({"body_rid": 9100, "shape_i": 0, "node": "/root/WallEdge48", "layer": 4, "mask": 0, "mode": 0, "type": "cylinder",
                        "radius": 0.04, "height": 2.4 - y0, "shape_xf": I + [x0, (y0 + 2.4) / 2, z0], "body_xf": I + [0, 0, 0]})
for s in sh:
    if s["node"] == "/root/GroundBox":
        s["shape_xf"] = I + [0, gy - 1.0, 0]
sh += add
L["tag"] = "ELEPHANT model %s ground %+.2f" % (var, gy)
json.dump(L, open(out, "w"))
print("tracks", {k: [(round(t[0], 2), round(t[1], 2)) for t in v] for k, v in tracks.items()}, "added", len(add), [a.get("node") for a in add])
