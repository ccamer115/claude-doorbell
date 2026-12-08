"""EDGECAPS_V68 E2: the cockpit door's cap plates as convex pieces that keep the door open. Fiction (a video game).
trebuchet_e2-collision.json walk pieces ceiling_pit_cap_0 / _L_0 are each ONE convex hull of a notched plate (z -11.62): the hull's lower edge runs
from (x 0, y 7.25) to (x +-0.7, y 6.02) across the door, so a standing body (top 7.10 m on the 5.20 m floor) hits it. Each is replaced by two
convex pieces: the header over the door (x 0..0.7, y 7.25..7.575) and the side cap (x 0.7..3.57, its own outline), both from the plate's own points.
usage: python3 -I e2_doorfix.py <trebuchet_e2-collision.json> <dump json> <out caps json> <out lab json>"""
import json, sys, copy
import numpy as np
col, dump, out_caps, out_lab = sys.argv[1:5]
C = json.load(open(col)); N = C["walk_names"]
rep = {}
for nm, sx in (("ceiling_pit_cap_0", 1.0), ("ceiling_pit_cap_L_0", -1.0)):
    P = np.array(C["walk"][N.index(nm)], float).reshape(-1, 3)
    z = float(P[0, 2]); assert np.allclose(P[:, 2], z)
    X = P[:, 0] * sx   # +x side frame
    hdr = [[0.0, 7.25, z], [0.0, 7.575, z], [0.7, 7.25, z], [0.7, 7.575, z]]
    side = [[float(x), float(y), z] for x, y in zip(X, P[:, 1]) if x >= 0.7 - 1e-6 and not (abs(x - 0.7) < 1e-6 and y > 7.0)] + [[0.7, 7.575, z]]
    for q in hdr + side: q[0] *= sx
    # every old point is inside one of the two (the notch corners are the only change)
    rep[nm] = [hdr, side]
caps = {"_doc": "EDGECAPS_V68 E2 (Trebuchet E2, craftw1 walk floor): walk pieces replaced when edgecaps_v68 is on, by name, each by the listed convex pieces "
        "(craft frame). Read by fps/v68/edgecaps/edgecaps.gd walk_replace() from fps/v66/craftw1/aboard.gd setup(). Fiction: a video game.",
        "walk_replace": rep}
json.dump(caps, open(out_caps, "w"), indent=1)
D = json.load(open(dump))
def which(s):   # the dump keeps the HULL's points (Godot), not the json's: match the plate by its plane and side
    if s["type"] != "convex" or s["layer"] != 512: return None
    Q = np.array(s["points"], float).reshape(-1, 3)
    if not (np.allclose(Q[:, 2], -11.62, atol=0.005) and Q[:, 1].max() > 7.5 and Q[:, 1].min() < 6.1): return None
    return "ceiling_pit_cap_0" if Q[:, 0].mean() > 0 else "ceiling_pit_cap_L_0"
out = []; n = 0
for s in D["shapes"]:
    nm = which(s)
    if nm is None: out.append(s); continue
    n += 1
    for k, pts in enumerate(rep[nm]):
        r = copy.deepcopy(s); r["points"] = [v for q in pts for v in q]; r["node"] = s["node"] + "#" + nm + "_%d" % k; out.append(r)
assert n == 2, n
D["shapes"] = out; D["tag"] += " + E2 door fix"
json.dump(D, open(out_lab, "w"))
for nm in rep: print(nm, "->", [len(p) for p in rep[nm]], "points;", "side x %.3f..%.3f" % (min(abs(q[0]) for q in rep[nm][1]), max(abs(q[0]) for q in rep[nm][1])))
