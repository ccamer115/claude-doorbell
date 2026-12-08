"""EDGECAPS_V68 FULL ADD5: FULL's vulture_v68.json (e2c v8b, sha 28a4a2c7) + walk_caps "e2_deck_shelf_edge" (true cylinders along the cockpit deck
shelves' inner edges). usage: python3 -I add5_variant.py <FULL vulture_v68.json> <out json> [r=0.04] [sides=both|neg]
Craft frame (front -Z), metres. The shelf plates (collision walk pieces, 5.97-6.02 m): -x inner edge (-0.70, -11.74) -> (-0.992, -14.6), +x mirrored.
Each cylinder is centred on the edge at the plate's mid-thickness (5.995 m) and runs the edge's length (it starts on the cockpit-side jamb
cylinder's axis at (+-0.70, -11.74)). Fiction: a video game."""
import sys, json
import numpy as np
src, out = sys.argv[1], sys.argv[2]
kw = dict(a.split("=") for a in sys.argv[3:])
r = float(kw.get("r", 0.04)); sides = (-1, 1) if kw.get("sides", "both") == "both" else (-1,)
V = json.load(open(src))
assert not any(c["name"] == "e2_deck_shelf_edge" for c in V["walk_caps"]), "already has the shelf caps"
def cyl(a, b):
    a = np.array(a, float); b = np.array(b, float); L = float(np.linalg.norm(b - a)); y = (b - a) / L
    x = np.cross(y, [0.0, 1.0, 0.0]); x /= np.linalg.norm(x); z = np.cross(x, y)
    c = (a + b) / 2
    return {"kind": "cylinder", "r": r, "h": round(L, 6), "xf": [round(float(v), 6) + 0.0 for v in list(x) + list(y) + list(z) + list(c)]}
caps, needs = [], []
for s in sides:
    caps.append(cyl((0.70 * s, 5.995, -11.74), (0.992 * s, 5.995, -14.6)))
    needs.append([[-3.57, 5.97, -14.6], [-0.7, 6.02, -11.62]] if s < 0 else [[0.7, 5.97, -14.6], [3.57, 6.02, -11.62]])
V["walk_caps"].append({"name": "e2_deck_shelf_edge", "needs": needs, "caps": caps,
    "why": "ADD5 (Claude1 review 6250802676, PC row 34c, real desert, switch on): the cockpit deck shelves' thin inner edges (5 cm plates at 5.97-6.02 m: a crouched body's shoulder line, where its top sphere starts) meet the cockpit-side door jamb cylinders; a crouched body walking from the aisle (0, 5.2, -12.6) at 120 deg stopped in that corner at (-0.37, 5.2, -11.95), 8 of 8 dead on the PC (the cloud stops in the same corner and steps out). True cylinders r %.2f (as the jamb caps) round each edge, so the edge meets the jamb cylinder with no step and no body rests in the corner (cloud: corner stops 215 of 1,190 walks -> 0); %.1f cm past the edge, %.1f cm over each face of the plate" % (r, r * 100, (r - 0.025) * 100)})
V["_doc"] = V.get("_doc", "") + " ADD5 (8 Dec, Claude1 review 6250802676): deck shelf edge cylinders e2_deck_shelf_edge (tools/add5_variant.py)."
json.dump(V, open(out, "w"), indent=1)
print("wrote", out, "caps", len(caps), "r", r)
