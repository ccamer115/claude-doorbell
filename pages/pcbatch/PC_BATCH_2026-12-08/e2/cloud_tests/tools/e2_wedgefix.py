"""EDGECAPS_V68 E2: lab worlds for the lock beside the cockpit stair wedge (t1_9, x +-0.7, floor 4.0 at z -9.143 up to 5.2 at z -11.4) on its +x side,
where the console (t1_28 x 1.30.., z <= -11.03; t1_29 x 1.25.., y 5.02.., z <= -10.92) leaves a 0.55 m gap. Fiction (a video game).
  posts   upright cylinders r 0.04 on the console's two front-left corners (t1_28 y 4.0..5.1 at (1.30, -11.03); t1_29 y 5.02..5.88 at (1.25, -10.92))
  widen   the wedge widened on +x to the console (x 0.7..1.25) over its whole length (a walk-only convex piece, the wedge's own slope)
  block   the same, only beside the console (z -10.85 .. -11.6), its +x face flush with the console
usage: python3 -I e2_wedgefix.py <lab json> <out dir>   (writes lab_e2_<tag>.json + e2_<tag>_pieces.json)"""
import json, sys, copy, math
src, out = sys.argv[1:3]
D = json.load(open(src))
walk = [s for s in D["shapes"] if s["layer"] == 512 and s["type"] == "convex"][0]
def wy(z): return 4.0 + (min(max(-z, 9.143), 11.4) - 9.143) / (11.4 - 9.143) * 1.2   # the wedge top
def slab(x0, x1, z0, z1):   # z0 > z1 (towards the cockpit): the wedge's top between them, floor 4.0
    zs = sorted({z0, z1} | ({-11.4} if z1 < -11.4 < z0 else set()) | ({-9.143} if z1 < -9.143 < z0 else set()), reverse=True)
    P = []
    for x in (x0, x1):
        for z in zs: P += [[x, 4.0, z], [x, round(wy(z), 4), z]]
    return P
def cyl(x, z, y0, y1, r=0.04, n=12):
    return [[x + r * math.cos(2 * math.pi * k / n), y, z + r * math.sin(2 * math.pi * k / n)] for k in range(n) for y in (y0, y1)]
labs = {"posts": [cyl(1.30, -11.03, 4.0, 5.1), cyl(1.25, -10.92, 5.02, 5.88)],
        "widen": [slab(0.7, 1.25, -9.143, -11.6)],
        "block": [slab(0.7, 1.25, -10.85, -11.6)]}
for tag, pieces in labs.items():
    L = copy.deepcopy(D)
    for i, P in enumerate(pieces):
        r = copy.deepcopy(walk); r["points"] = [v for q in P for v in q]; r["node"] = walk["node"] + "#E2FIX_%s_%d" % (tag, i); L["shapes"].append(r)
    L["tag"] += " + " + tag
    json.dump(L, open("%s/lab_e2_%s.json" % (out, tag), "w"))
    json.dump(pieces, open("%s/e2_%s_pieces.json" % (out, tag), "w"))
    print(tag, len(pieces), "pieces")
