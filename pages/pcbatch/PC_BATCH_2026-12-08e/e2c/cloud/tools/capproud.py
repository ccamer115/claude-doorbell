"""EDGECAPS_V68 e2b: how far each walk cap (true cylinder) stands proud of the drawn surfaces (NO INVISIBLE WALLS, Claude1 09:42Z: a cylinder
proud of a visible surface by more than 4 cm gets pulled in). Drawn = the walk-floor shapes (layer 512) of the model-only dump.
Also reports protrusion beyond drawn + the file's fills (walk_add pieces). Fiction: a video game.
usage: python3 -I capproud.py <vulture_v68.json> <dump_e2.json> [lim=0.04]"""
import json, sys, math
import numpy as np
from scipy.optimize import nnls
V = json.load(open(sys.argv[1])); D = json.load(open(sys.argv[2])); LIM = float(sys.argv[3]) if len(sys.argv) > 3 else 0.04
def xf_apply(xf, P):
    B = np.array(xf[:9]).reshape(3, 3).T  # columns
    return P @ B.T + np.array(xf[9:12])
def hull_pts(s):
    if s["type"] == "convex":
        P = np.array(s["points"], float).reshape(-1, 3)
    elif s["type"] == "box":
        h = np.array(s["half"], float) if "half" in s else np.array(s["size"], float) / 2
        P = np.array([[sx * h[0], sy * h[1], sz * h[2]] for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)])
    else:
        return None
    P = xf_apply(s.get("shape_xf", [1,0,0,0,1,0,0,0,1,0,0,0]), P)
    return xf_apply(s.get("body_xf", [1,0,0,0,1,0,0,0,1,0,0,0]), P)
drawn = [p for p in (hull_pts(s) for s in D["shapes"] if s.get("layer") == 512) if p is not None]   # the walk floor (interior); layer 4 = the outer hull, whose convex pieces enclose the cabin
for e in V.get("walk_replace", []):
    for pc in e.get("pieces", []): drawn.append(np.array(pc, float))
fills = [np.array(pc, float) for e in V.get("walk_add", []) for pc in e["pieces"]]
def dist(p, H):
    lo = H.min(0) - 0.3; hi = H.max(0) + 0.3
    if (p < lo).any() or (p > hi).any(): return 9.0
    Hc = H - p                      # centred on the point, so the soft sum-to-one row cannot drag the answer
    w = 1e4
    A = np.vstack([Hc.T, w * np.ones(len(H))]); b = np.array([0.0, 0.0, 0.0, w])
    lam, r = nnls(A, b)
    lam = lam / lam.sum()
    return float(np.linalg.norm(Hc.T @ lam))
def proud(P, sets):
    m = 0.0; at = None
    for p in P:
        d = min(dist(p, H) for H in sets)
        if d > m: m, at = d, p
    return m, at
bad = 0
for e in V["walk_caps"]:
    for i, c in enumerate(e["caps"]):
        r, h, xf = c["r"], c["h"], c["xf"]
        P = [[r * math.cos(t), y, r * math.sin(t)] for y in np.linspace(-h / 2, h / 2, 21) for t in np.linspace(0, 2 * math.pi, 24, endpoint=False)]
        P = xf_apply(xf, np.array(P))
        md, at = proud(P, drawn); mf, atf = proud(P, drawn + fills)
        flag = "OK" if md <= LIM + 0.002 else ("OK beside fill" if mf <= LIM + 0.002 else "PROUD")
        if flag == "PROUD": bad += 1
        o = xf[9:]
        print("%-22s %d at (%.3f, %.3f, %.3f) h %.3f: proud of drawn %.3f m%s; of drawn+fills %.3f m -> %s" % (e["name"], i, o[0], o[1], o[2], h, md,
              (" (worst at %s)" % [round(v, 3) for v in at]) if md > LIM + 0.002 else "", mf, flag))
print("CAPPROUD: %d caps over %.2f m beyond drawn + fills" % (bad, LIM))
