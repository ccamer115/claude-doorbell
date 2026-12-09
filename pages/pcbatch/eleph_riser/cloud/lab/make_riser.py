# EDGECAPS_V68 ELEPHANT RISER addendum (Claude2, 9 Dec 2026). Fiction: a video game.
# vehicles_v68.json = the ADD1_POST / ELEPH_SYNC file (c76a8078) + one entry, PlatformRiserWedge (Claude1 6252677284: a walk-only wedge along the
# 0.11 m bay -> platform riser, layer 512, ~0.35 m deep, ~17 deg, same pattern as toewedge_v66).
# usage: make_riser.py <c76a8078 json> <out> [depth=0.35]
import json, sys, hashlib
src, out = sys.argv[1:3]
depth = float(sys.argv[3].split("=", 1)[1]) if len(sys.argv) > 3 else 0.35
raw = open(src).read()
assert hashlib.sha256(raw.encode()).hexdigest().startswith("c76a8078"), "base must be c76a8078"
d = json.loads(raw)
E = d["vehicles"]["elephant"]
assert len(E) == 37 and not any(e["name"] == "PlatformRiserWedge" for e in E)
X = 4.465          # the platform piece's half width (COLLISION piece box x -4.465..4.465)
ZR = -1.765        # the riser face (the platform piece's rear face, normal -z, model frame: rear = -z)
YF = 1.481         # bay floor top (the floor piece's top)
YT = 1.59          # platform top
YB = 1.475         # the wedge's base, 6 mm inside the floor
zt = round(ZR - depth, 4)
pts = []
for x in (-X, X):
    pts += [[x, YF, zt], [x, YB, zt], [x, YT, ZR], [x, YB, ZR]]
flat = [round(float(c), 5) for p in pts for c in p]
import math
ang = math.degrees(math.atan2(YT - YF, depth))
E.append({"name": "PlatformRiserWedge", "needs": [[[-4.465, 1.49, -1.765], [4.465, 1.59, 9.115]]], "caps": [{"kind": "convex", "points": flat}],
          "why": "the bay floor (y %.3f) meets the platform's rear face (the platform piece x -4.465..4.465, y 1.49..1.59, z -1.765..9.115) in a %.3f m riser; "
                 "the walking body has no step-up (floor_snap 0.5, 45 deg floor limit), so a walker from the bay stopped dead at it (ROUTES 13/14, route 14). "
                 "A wedge %.2f m deep (z %.3f..%.3f) from the floor (toe flush at y %.3f, base 6 mm inside the floor) up to the platform's top edge (y %.2f), "
                 "%.1f deg, across the platform's width; flush with the floor at its toe and with the platform at its top, the platform's sides (x +-4.465) "
                 "untouched, walk-only (as toewedge_v66 at the ramp toe)" % (YF, YT - YF, depth, zt, ZR, YF, YT, ang)})
d["_doc"] = d["_doc"] + " PlatformRiserWedge (riser addendum, 9 Dec, Claude1 6252677284): a walk-only wedge up the 0.11 m bay -> platform riser (no step-up)."
s = json.dumps(d, indent=1)
open(out, "w").write(s)
print("wrote %s: %d entries, %d shapes, wedge %.2f m deep %.1f deg, sha %s" % (out, len(E), sum(len(e["caps"]) for e in E), depth, ang, hashlib.sha256(s.encode()).hexdigest()))
