"""EDGECAPS_V68 Elephant: NO INVISIBLE WALLS check for the track skirts and the strut-39 caps. Fiction: a video game.
For an upright capsule (r 0.35, standing 1.9 m / crouched 1.15 m, feet on the ground plane y = gy) it finds how close the body can get to the
drawn hulls, with and without the caps, along many approach lines; the difference is the space the caps take away from a body.
Also: how far each cap cylinder stands proud of the drawn hulls (the 4 cm rule), and how far each cap lies outside the drawn plan footprint.
usage: python3 -I eleph_clear.py <lab_model.json (drawn)> <lab_with_caps.json> [gy=0]"""
import json, sys, math
import numpy as np
from scipy.optimize import nnls
R = 0.35
D = json.load(open(sys.argv[1])); C = json.load(open(sys.argv[2])); GY = float(sys.argv[3]) if len(sys.argv) > 3 else 0.0
def xf_apply(xf, P):
    B = np.array(xf[:9], float).reshape(3, 3).T
    return P @ B.T + np.array(xf[9:12], float)
def hull_pts(s):
    t = s["type"]
    if t == "convex": P = np.array(s["points"], float).reshape(-1, 3)
    elif t == "box":
        h = np.array(s["half"], float); P = np.array([[a * h[0], b * h[1], c * h[2]] for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)])
    elif t == "cylinder":
        r, h = s["radius"], s["height"]
        P = np.array([[r * math.cos(a), y, r * math.sin(a)] for y in (-h / 2, h / 2) for a in np.linspace(0, 2 * math.pi, 32, endpoint=False)])
    else: return None
    return xf_apply(s.get("body_xf", [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0]), xf_apply(s["shape_xf"], P))
def shapes(L, caps_only=False):
    out = []
    for s in L["shapes"]:
        if s["node"] == "/root/GroundBox": continue
        is_cap = s["node"].startswith(("/root/Track", "/root/Strut", "/root/WallEdge")) or s.get("layer") == 512   # the caps (walk-only layer)
        if caps_only and not is_cap: continue
        P = hull_pts(s)
        if P is not None: out.append((s["node"], P, P.min(0), P.max(0)))
    return out
DRAWN = shapes(D); CAPS = shapes(C, True)
def nearest0(W):   # distance from the origin to the convex hull of the rows of W
    w = 1e4
    A = np.vstack([W.T, w * np.ones(len(W))]); b = np.array([0.0, 0.0, 0.0, w])
    lam, _ = nnls(A, b); lam = lam / lam.sum()
    return float(np.linalg.norm(W.T @ lam))
def seg_dist(a, b, P):   # segment a-b to hull(P): origin to hull of the Minkowski difference
    return nearest0(np.vstack([P - a, P - b]))
def clear(c, prof, sets):
    a = np.array([c[0], GY + R, c[1]]); b = np.array([c[0], GY + prof - R, c[1]])
    lo = np.minimum(a, b) - R - 0.01; hi = np.maximum(a, b) + R + 0.01
    for _, P, pmin, pmax in sets:
        if (pmax < lo).any() or (pmin > hi).any(): continue
        if seg_dist(a, b, P) < R - 1e-4: return False
    return True
def approach(start, end, prof, sets, steps=16):   # the point nearest `end` on start->end that is clear (start must be clear)
    s, e = np.array(start, float), np.array(end, float)
    if not clear(s, prof, sets): return None
    if clear(e, prof, sets): return e
    lo, hi = 0.0, 1.0
    for _ in range(steps):
        m = (lo + hi) / 2
        if clear(s + (e - s) * m, prof, sets): lo = m
        else: hi = m
    return s + (e - s) * lo
PROF = {"standing": 1.9, "crouched": 1.15}
both = DRAWN + CAPS
print("ELECLEAR drawn %d hulls, caps %d (%s)" % (len(DRAWN), len(CAPS), ", ".join(n.split("/")[-1] for n, *_ in CAPS)))
worst_all = 0.0
# (a) from the side, beside every track run
for side in (1, -1):
    for pn, prof in PROF.items():
        worst = (0.0, None); n = 0
        for z in np.arange(-11.9, 11.9001, 0.05):
            if -2.0 < z < 2.0: continue
            p0 = approach((side * 10.4, z), (side * 8.6, z), prof, DRAWN); p1 = approach((side * 10.4, z), (side * 8.6, z), prof, both)
            if p0 is None or p1 is None: continue
            n += 1; loss = abs(p1[0] - p0[0])
            if loss > worst[0]: worst = (loss, (round(p0[0], 3), round(z, 2)))
        worst_all = max(worst_all, worst[0])
        print("SIDE %+d %-8s: %d lines; most space lost %.3f m at %s" % (side, pn, n, worst[0], worst[1]))
# (b) along z into each run's open ends (the 5.1 m middle gap and the two far ends), across the skirt's width and beyond
ends = [(-11.381, -1), (-2.552, 1), (2.569, -1), (11.398, 1)]   # (end z, direction the end faces)
for side in (1, -1):
    for ez, f in ends:
        for pn, prof in PROF.items():
            worst = (0.0, None)
            for x in np.arange(6.2, 9.42, 0.02):   # x >= 9.093 + 0.35 only grazes the outer face (3 mm rounding), not the end
                X = side * x
                p0 = approach((X, ez + f * 1.2), (X, ez - f * 0.6), prof, DRAWN); p1 = approach((X, ez + f * 1.2), (X, ez - f * 0.6), prof, both)
                if p0 is None or p1 is None: continue
                loss = abs(p1[1] - p0[1])
                if loss > worst[0]: worst = (loss, (round(X, 2), round(p0[1], 3)))
            worst_all = max(worst_all, worst[0])
            print("END %+d z %7.3f %-8s: most space lost %.3f m at %s" % (side, ez, pn, worst[0], worst[1]))
# (c) round the strut-39 foot (bay floor y = top of piece 59 is the floor there; feet at the floor)
sf = [c for c in CAPS if c[0].endswith("StrutFoot39")]
if sf:
    P = sf[0][1]; cx, cz = P[:, 0].mean(), P[:, 2].mean()
    fy = max(H[:, 1].max() for _, H, lo, hi in DRAWN if lo[0] < cx < hi[0] and lo[2] < cz < hi[2] and H[:, 1].max() < P[:, 1].min() + 0.1)   # bay floor top
    global_gy = GY; GY = fy + 0.002   # feet on the bay floor
    for pn, prof in PROF.items():
        worst = (0.0, None); n = 0
        for a in np.arange(0, 360, 5):
            d = np.array([math.cos(math.radians(a)), math.sin(math.radians(a))])
            st = (cx + 2.0 * d[0], cz + 2.0 * d[1]); en = (cx, cz)
            p0 = approach(st, en, prof, DRAWN); p1 = approach(st, en, prof, both)
            if p0 is None or p1 is None: continue
            n += 1; loss = float(np.linalg.norm(p1 - p0))
            if loss > worst[0]: worst = (loss, a)
        worst_all = max(worst_all, worst[0])
        print("STRUT39 %-8s: %d lines round the foot (floor y %.2f); most space lost %.3f m (from %s deg)" % (pn, n, fy, worst[0], worst[1]))
    GY = global_gy
# (e) beside the lowered ramp plate's two sides (the RampSideFill panels): from 1.6 m out, straight at the side, toe to the hull's rear end
for side in (1, -1):
    for pn, prof in PROF.items():
        worst = (0.0, None); n = 0
        for z in np.arange(-14.8, -11.99, 0.05):
            xs = side * (5.771 + 0.0463 * (z + 14.945))
            p0 = approach((xs + side * 1.6, z), (xs - side * 0.3, z), prof, DRAWN); p1 = approach((xs + side * 1.6, z), (xs - side * 0.3, z), prof, both)
            if p0 is None or p1 is None: continue
            n += 1; loss = abs(p1[0] - p0[0])
            if loss > worst[0]: worst = (loss, (round(p0[0], 3), round(z, 2)))
        worst_all = max(worst_all, worst[0])
        print("RAMPSIDE %+d %-8s: %d lines; most space lost %.3f m at %s" % (side, pn, n, worst[0], worst[1]))
# (d) cylinders: proud of the drawn hulls; every cap: how far outside the drawn plan footprint (x-z) and above the ground
def pdist(p, P):
    return nearest0(P - p)
for n, P, pmin, pmax in CAPS:
    if "Edge" in n:
        s = [s for s in C["shapes"] if s["node"] == n][0]; r, h = s["radius"], s["height"]
        Q = xf_apply(s["shape_xf"], np.array([[r * math.cos(a), y, r * math.sin(a)] for y in np.linspace(-h / 2, h / 2, 21) for a in np.linspace(0, 2 * math.pi, 24, endpoint=False)]))
        near = lambda q, sets: min([pdist(q, H) for _, H, lo, hi in sets if not ((hi < q - 0.5).any() or (lo > q + 0.5).any())] + [9.0])
        fills = [c for c in CAPS if "Edge" not in c[0]]
        m = max(near(q, DRAWN) for q in Q); mf = max(near(q, DRAWN + fills) for q in Q)
        print("CYL %s r %.3f h %.3f: proud of drawn %.3f m; of drawn + fills %.3f m -> %s" % (n.split("/")[-1], r, h, m, mf,
              "OK" if m <= 0.042 else ("OK beside fill" if mf <= 0.042 else "PROUD")))
print("ELECLEAR: most space a cap takes from an upright body %.3f m" % worst_all)
