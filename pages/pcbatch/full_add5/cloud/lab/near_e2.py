"""list lab dump shapes whose AABB meets a box (craft frame). near_e2.py dump x0 x1 y0 y1 z0 z1"""
import json, sys
import numpy as np
D = json.load(open(sys.argv[1]))["shapes"]
lo = np.array([float(sys.argv[2]), float(sys.argv[4]), float(sys.argv[6])]); hi = np.array([float(sys.argv[3]), float(sys.argv[5]), float(sys.argv[7])])
def xf(a):
    m = np.eye(4); B = np.array(a[:9]).reshape(3, 3); m[:3, :3] = B.T; m[:3, 3] = a[9:12]; return m
for i, s in enumerate(D):
    M = xf(s["body_xf"]) @ xf(s["shape_xf"])
    if s["type"] == "box": h = np.array(s["half"]); pts = np.array([[sx, sy, sz] for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]) * h
    elif s["type"] in ("convex", "concave"): pts = np.array(s["points"]).reshape(-1, 3)
    elif s["type"] == "cylinder": r, hh = s["radius"], s["height"] / 2; pts = np.array([[sx * r, sy * hh, sz * r] for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)])
    else: print("skip", s["type"]); continue
    w = (M[:3, :3] @ pts.T).T + M[:3, 3]
    a, b = w.min(0), w.max(0)
    if (a <= hi).all() and (b >= lo).all():
        print("%3d %-34s %-8s L%-4s n%-3d x %6.2f..%6.2f y %5.2f..%5.2f z %6.2f..%6.2f" % (i, s["node"][-34:], s["type"], s.get("layer"), len(pts), a[0], b[0], a[1], b[1], a[2], b[2]))
