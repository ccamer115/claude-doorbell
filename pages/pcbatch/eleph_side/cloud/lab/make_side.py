# EDGECAPS_V68 ELEPHANT SIDE addendum (Claude2, 9 Dec 2026). Fiction: a video game.
# vehicles_v68.json = the RISER file (8940447e) + one entry, PlatformStepWedges (Claude1 02:44Z 9 Dec: "Any leg that stops gets the same walk-only
# wedge now in V68, with its red"): the same 0.35 m / 17.3 deg wedge along the platform's two sides and its bow-end face, + 4 corner pieces.
# usage: make_side.py <8940447e json> <out>
import json, sys, hashlib, math
src, out = sys.argv[1:3]
raw = open(src).read()
assert hashlib.sha256(raw.encode()).hexdigest().startswith("8940447e"), "base must be 8940447e"
d = json.loads(raw)
E = d["vehicles"]["elephant"]
assert len(E) == 38 and E[-1]["name"] == "PlatformRiserWedge" and not any(e["name"] == "PlatformStepWedges" for e in E)
X, ZR, ZF = 4.465, -1.765, 9.115   # the platform piece: x -4.465..4.465, rear face z -1.765, bow-end face z 9.115 (model frame, bow +z)
YF, YT, YB, D = 1.481, 1.59, 1.475, 0.35
def r(p): return [round(float(c), 5) for c in p]
caps = []
for sx in (-1, 1):   # the sides: x +-4.465 -> +-4.815, the whole platform length
    pts = []
    for z in (ZR, ZF):
        pts += [[sx * X, YT, z], [sx * X, YB, z], [sx * (X + D), YF, z], [sx * (X + D), YB, z]]
    caps.append({"kind": "convex", "points": [c for p in pts for c in r(p)]})
pts = []   # the bow-end face: z 9.115 -> 9.465, the platform's width
for x in (-X, X):
    pts += [[x, YT, ZF], [x, YB, ZF], [x, YF, ZF + D], [x, YB, ZF + D]]
caps.append({"kind": "convex", "points": [c for p in pts for c in r(p)]})
for sx in (-1, 1):   # 4 corners: apex on the platform's corner, both slopes continued (fills only the square between two wedges)
    for zc, sz in ((ZR, -1), (ZF, 1)):
        pts = [[sx * X, YT, zc], [sx * (X + D), YF, zc], [sx * X, YF, zc + sz * D], [sx * (X + D), YF, zc + sz * D],
               [sx * X, YB, zc], [sx * (X + D), YB, zc], [sx * X, YB, zc + sz * D], [sx * (X + D), YB, zc + sz * D]]
        caps.append({"kind": "convex", "points": [c for p in pts for c in r(p)]})
ang = math.degrees(math.atan2(YT - YF, D))
E.append({"name": "PlatformStepWedges", "needs": [[[-4.465, 1.49, -1.765], [4.465, 1.59, 9.115]]], "caps": caps,
          "why": "the platform piece (x -4.465..4.465, y 1.49..1.59, z -1.765..9.115) stands %.3f m above the bay floor (y %.3f) on its two sides "
                 "(the 1.73 m floor strips x 4.465..6.195) and at its bow end (the 0.9 m strip z 9.115..10.0) too; no step-up, so every straight leg "
                 "up those faces stopped (cloud SIDE addendum, 16 legs: 9 of 16 standing stopped). The same wedge as PlatformRiserWedge, %.2f m deep, "
                 "%.1f deg, toe flush with the floor (base 6 mm inside it), top at the platform's edge: x +-4.465..+-4.815 along z -1.765..9.115, "
                 "z 9.115..9.465 across the width, and 4 corner pieces (apex on the platform's corner, both slopes continued) where two wedges meet. "
                 "Walk-only (layer 512)" % (YT - YF, YF, D, ang)})
d["_doc"] = d["_doc"] + " PlatformStepWedges (side addendum, 9 Dec, Claude1 02:44Z): the same walk-only wedge along the platform's sides and bow end + 4 corners."
s = json.dumps(d, indent=1)
open(out, "w").write(s)
print("wrote %s: %d entries, %d shapes, sha %s" % (out, len(E), sum(len(e["caps"]) for e in E), hashlib.sha256(s.encode()).hexdigest()))
