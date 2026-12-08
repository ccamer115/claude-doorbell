"""EDGECAPS_V68 Elephant: fills for (a) the notch at every open track end, where the upper track cover overhangs the lower piece's end face, and
(b) the space under the rear ramp plate's two side edges. Model glTF frame. Fiction: a video game.
(a) TrackEndNotch: at each open end of a track run the upper cover (bottom edge y 1.75-1.87) juts 0.25-0.27 m past the lower piece's end face
    (z +-0.25, vertical from y 1.06 to 1.47, then rounding back). A standing body (1.9 m) walking into the end gets its head under the cover's
    edge and is pressed down into the sand (probe end test: 8 of 8 dead at every open end, caps on or off). The notch (0.28 m tall, 0.25 m deep)
    is smaller than any body: fill = the convex hull of the two drawn pieces' own vertices that face the notch (lower piece: end face top and
    the rounding above it; upper piece: the bottom edge and its rounded corners), plus the lower end face's top edge carried forward to the
    cover's front, so the end reads as one face from y 1.47 to the cover. Crouched bodies (top 1.15 m) never reach it.
(b) RampSideFill: the lowered ramp plate is 0.1-0.22 m thick with a bare side edge at a crouched body's mid height; the space under it is at
    most 0.78 m tall (lower than any body) up to the hull. A crouched body pressed against the plate's side froze (probe: 7 of 8 dead at
    (-6.24, 0.03, -12.42); 3 cm further out it walks). Fill = the plate's outer 0.14 m, from the sand (-0.35) to 5 cm into the plate's
    underside, outer face on the plate's own side plane (0 proud), toe to the hull's rear end (z -14.945..-11.97).
usage: python3 -I eleph_notch.py <vehicles_v68.json> <lab_model.json> <flags: notch,ramp> <out json>"""
import json, sys
import numpy as np
src, lab, flags, out = sys.argv[1:5]
F = set(flags.split(","))
V = json.load(open(src)); E = V["vehicles"]["elephant"]
D = json.load(open(lab))
def M(x):
    return np.array(x[:9]).reshape(3, 3).T, np.array(x[9:12])
W = {}
for i, s in enumerate(D["shapes"]):
    if "points" not in s:
        continue
    P = np.array(s["points"]).reshape(-1, 3)
    Bb, ob = M(s["body_xf"]); Bs, os_ = M(s["shape_xf"])
    W[i] = (Bb @ (Bs @ P.T + os_[:, None])).T + ob
def box(w):
    return [[round(float(v), 4) for v in w.min(0)], [round(float(v), 4) for v in w.max(0)]]
lowers = [i for i, w in W.items() if w.min(0)[1] < 0.05 and w.max(0)[1] > 2.3 and abs(np.ptp(w[:, 0]) - 2.392) < 0.01]
def upper_of(i):
    lo, hi = W[i].min(0), W[i].max(0)
    for j, w in W.items():
        a, b = w.min(0), w.max(0)
        if j != i and abs(a[1] - 1.746) < 0.01 and a[0] < hi[0] and b[0] > lo[0] and a[2] < hi[2] and b[2] > lo[2]:
            return j
names = []
if "notch" in F or "block" in F:
    for i in lowers:
        j = upper_of(i)
        lo, hi = W[i].min(0), W[i].max(0)
        side = "-" if hi[0] < 0 else "+"
        for sg, zend in ((1, hi[2]), (-1, lo[2])):
            if any(k != i and (W[k].max(0)[0] < 0) == (hi[0] < 0) and ((sg > 0 and 0 < W[k].min(0)[2] - zend < 1.0) or (sg < 0 and 0 < zend - W[k].max(0)[2] < 1.0)) for k in lowers):
                continue   # a closed end (bridged gap)
            wl, wu = W[i], W[j]
            L = wl[((wl[:, 2] - zend) * sg >= -0.65) & (wl[:, 1] <= 1.9)]      # the lower piece's end: slanted underside, end face, rounded top
            U = wu[((wu[:, 2] - zend) * sg >= -0.15) & (wu[:, 1] <= 2.05)]     # the cover's overhanging bottom edge + corners
            both = np.vstack([L, U])
            down = both.copy(); down[:, 1] = -0.35
            pts = np.round(np.vstack([both, down]), 4)
            zf = U[:, 2].max() if sg > 0 else U[:, 2].min()
            tag = ("Front" if sg > 0 else "Rear") if abs(zend) > 11 else ("Mid+z" if sg > 0 else "Mid-z")
            name = "TrackEndBlock%s%s" % (side, tag)
            names.append(name)
            E.append({"name": name, "needs": [box(wl), box(wu)], "caps": [{"kind": "convex", "points": [float(v) for v in pts.reshape(-1)]}],
                      "why": "the open track end: the upper cover overhangs the lower piece's end face by %.2f m (bottom edge y %.2f, under a standing head) and the "
                             "lower end's underside slants back 0.6 m from y 1.06: bodies walking into the end were pressed into the sand (8 of 8 dead, caps off too). "
                             "The recess (%.2f m deep) is narrower than a body: fill = the two drawn pieces' vertices at the end + the same dropped to the sand, "
                             "so the end is one face from the sand to the cover, following the cover's own chamfered corners" % (abs(zf - zend), U[:, 1].min(), abs(zf - zend))})
            print(name, "lower", i, "upper", j, "end z %.3f cover front z %.3f" % (zend, zf), "pts", len(pts))
if "bridge" in F:   # the middle recess: a hull piece hangs down to head height 0.12-0.58 m in front of the -z track run's cover front
    for hp, cv in ((40, 24), (38, 32)):
        h, c = W[hp], W[cv]
        x0, x1 = h.min(0)[0], h.max(0)[0]
        y0 = h.min(0)[1]
        z0, z1 = c.max(0)[2], h.min(0)[2]
        pts = [[round(float(x), 4), round(float(y), 4), round(float(z), 4)] for x in (x0, x1) for y in (y0, 2.0) for z in (z0, z1)]
        name = "MidRecessBridge%s" % ("-" if x1 < 0 else "+")
        names.append(name)
        E.append({"name": name, "needs": [box(h), box(c)], "caps": [{"kind": "convex", "points": [v for q in pts for v in q]}],
                  "why": "the middle recess between the track runs: hull piece Col%d hangs down to y %.2f, %.2f m in front of the -z run's cover front; that "
                         "slot at head height is narrower than a standing head (0.58 m), so a standing body walking in was wedged between them (probe end test, "
                         "ride height -0.15); filled from the piece's bottom to y 2.0, between the two drawn faces (crouched bodies still pass under)" % (hp, y0, z1 - z0)})
        print(name, pts)
if "ramp" in F or any(f.startswith("rampp") for f in F):
    R = W[56]   # Col56 the lowered rear ramp plate
    # side plane: x = s * (5.771 + k (z + 14.945)); plate bottom y_b(z) linear toe -> z -10
    k = (6.0 - 5.771) / (14.945 - 10.0); yb = lambda z: 0.044 + (1.271 - 0.044) * (z + 14.945) / 4.945
    yt = lambda z: 0.144 + (1.491 - 0.144) * (z + 14.945) / 4.945   # the plate's top at its side
    PROUD = float([f for f in F if f.startswith("rampp")][0][5:]) / 1000.0 if any(f.startswith("rampp") for f in F) else 0.0
    for s in (-1, 1):
        pts = []
        for z in (-14.945, -11.97):
            xo = s * (5.771 + k * (z + 14.945) + PROUD)
            for x in (xo, xo - s * (0.14 + PROUD)):
                for y in (-0.35, (yt(z) if PROUD > 0 else yb(z) + 0.05)):
                    pts.append([round(x, 4), round(y, 4), z])
        name = "RampSideFill%s" % ("-" if s < 0 else "+")
        names.append(name)
        E.append({"name": name, "needs": [box(R)], "caps": [{"kind": "convex", "points": [v for p in pts for v in p]}],
                  "why": "under the lowered ramp plate's %s side edge (plate 0.1-0.22 m thick at a crouched body's mid height; the space under it is at most "
                         "0.78 m tall up to the hull): a crouched body pressed against the bare plate edge froze (7 of 8 dead); fill = the plate's outer "
                         "0.14 m from the sand to 5 cm into the plate, outer face on the plate's own side plane" % ("-x" if s < 0 else "+x")})
        print(name, pts)
json.dump(V, open(out, "w"), indent=1)
print("added", names, "caps total", sum(len(e["caps"]) for e in E))
