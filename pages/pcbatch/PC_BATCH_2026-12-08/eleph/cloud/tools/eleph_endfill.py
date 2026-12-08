"""EDGECAPS_V68 Elephant: fills under the track rows' open ends (the slanted end undersides). Model glTF frame. Fiction: a video game.
Each open end of a track run (the row's front and rear, and the 2 ends facing the 5 m middle recess) has a slanted underside: from the
track's bottom (y 0.03-0.18) it rises to the end face (y 1.06) over 0.6 m. A body pushed into it from the end is pressed down into the sand
(probe: (-9.21, -0.3, 11.69), 8 of 8 dead, ride height +0.03). The space under it is lower than a crouched body (1.06 m < 1.15 m), so a
fill there removes a trap, not a space. Fill = convex hull of the drawn hull's own underside vertices near the end (y <= 1.1) and the same
vertices dropped to the sand (-0.35): its top lies inside the drawn track, its end face stands under the drawn end face.
usage: python3 -I eleph_endfill.py <vehicles_v68.json> <lab_model.json> <front|all> <out json>"""
import json, sys
import numpy as np
src, lab, which, out = sys.argv[1:5]
V = json.load(open(src)); E = V["vehicles"]["elephant"]
D = json.load(open(lab))
def M(x):
    return np.array(x[:9]).reshape(3, 3).T, np.array(x[9:12])
units = []
for i, s in enumerate(D["shapes"]):
    if "points" not in s:
        continue
    P = np.array(s["points"]).reshape(-1, 3)
    Bb, ob = M(s["body_xf"]); Bs, os_ = M(s["shape_xf"])
    W = (Bb @ (Bs @ P.T + os_[:, None])).T + ob
    lo, hi = W.min(0), W.max(0)
    if lo[1] < 0.05 and hi[1] > 2.3 and abs(hi[0] - lo[0] - 2.392) < 0.01:   # the 16 track units (2.392 m wide)
        units.append((i, W, lo, hi))
ends = []
for i, W, lo, hi in units:
    side = "-" if hi[0] < 0 else "+"
    for sgn, zend in ((1, hi[2]), (-1, lo[2])):
        # open end = no other unit within 1 m beyond it
        if any(u[0] != i and (u[2][0] < 0) == (lo[0] < 0) and ((sgn > 0 and 0 < u[2][2] - zend < 1.0) or (sgn < 0 and 0 < zend - u[3][2] < 1.0)) for u in units):
            continue
        front = abs(zend) > 11
        if which == "front" and not (front and sgn > 0):
            continue
        sel = W[((W[:, 2] - zend) * sgn >= -0.65) & (W[:, 1] <= 1.1)]
        down = sel.copy(); down[:, 1] = -0.35
        pts = np.round(np.vstack([sel, down]), 4)
        name = "TrackEndFill%s%s%.1f" % (side, "z" if sgn > 0 else "-z", abs(zend))
        ends.append(name)
        E.append({"name": name, "needs": [[[round(float(v), 4) for v in lo], [round(float(v), 4) for v in hi]]],
                  "caps": [{"kind": "convex", "points": [float(v) for v in pts.reshape(-1)]}],
                  "why": "under the track run's open %s end's slanted underside (rises from the track bottom to y 1.06 over 0.6 m, lower than a crouched body): "
                         "a body pushed in from the end was pressed into the sand and locked; fill = the drawn underside vertices + the same dropped to the sand" % ("+z" if sgn > 0 else "-z")})
        print(name, "unit", i, "end z %.3f" % zend, "pts", len(pts), "z %.3f..%.3f y %.3f..%.3f" % (pts[:, 2].min(), pts[:, 2].max(), sel[:, 1].min(), sel[:, 1].max()))
json.dump(V, open(out, "w"), indent=1)
print("units", len(units), "fills", len(ends), "caps total", sum(len(e["caps"]) for e in E))
