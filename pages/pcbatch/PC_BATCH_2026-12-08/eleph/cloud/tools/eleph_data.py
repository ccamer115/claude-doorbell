"""EDGECAPS_V68 Elephant: the shipped cap file data/v68/edgecaps/vehicles_v68.json from the lab's caps (tools/eleph_caps.py variant `plan`).
Model (glTF) frame, as the dump and toewedge_v66. Each entry: "needs" = boxes (min, max) of the drawn collider pieces it sits on (the loader
finds each exactly once among the vehicle's own collider shapes, 5 mm, else refuses the entry), "caps" = convex points / true cylinders.
The skirts' bottoms go to y -0.35 (lab: ground - 0.2) so they reach below the sand at every ride height tried (ground -0.15..+0.03).
usage: python3 -I eleph_data.py <lab_model.json> <lab_with_caps.json> <out json>. Fiction: a video game."""
import json, sys
D = json.load(open(sys.argv[1])); C = json.load(open(sys.argv[2]))
def pts(s):
    p = s["points"]; o = s["shape_xf"][9:]
    return [(p[i] + o[0], p[i + 1] + o[1], p[i + 2] + o[2]) for i in range(0, len(p), 3)]
def box(P):
    return [[round(min(q[k] for q in P), 4) for k in range(3)], [round(max(q[k] for q in P), 4) for k in range(3)]]
drawn = {}
units = []
for s in D["shapes"]:
    if s["type"] != "convex": continue
    P = pts(s); drawn[s.get("shape_i")] = P
    xs = [q[0] for q in P]; ys = [q[1] for q in P]
    if min(ys) < 0.05 and max(ys) < 2.5 and (min(xs) > 6.5 or max(xs) < -6.5):
        units.append(P)
def unit_of(P):   # the track unit this skirt/fill touches (same side, z overlap), by z
    sx = 1 if sum(q[0] for q in P) > 0 else -1
    zs = [q[2] for q in P]
    out = []
    for U in units:
        ux = 1 if U[0][0] > 0 else -1
        uz = [q[2] for q in U]
        if ux == sx and min(uz) - 0.01 <= max(zs) and max(uz) + 0.01 >= min(zs):
            out.append(box(U))
    return out
ent = []
for s in C["shapes"]:
    n = s["node"].split("/")[-1]
    if n.startswith("TrackSkirt") or n.startswith("TrackGapFill"):
        P = pts(s)
        P = [(x, -0.35 if y < 0.0 else y, z) for x, y, z in P]
        ent.append({"name": n, "needs": unit_of(P), "caps": [{"kind": "convex", "points": [round(v, 5) for q in P for v in q]}]})
    elif n == "StrutFoot39":
        ent.append({"name": n, "needs": [box(drawn[39])], "caps": [{"kind": "convex", "points": [round(v, 5) for q in pts(s) for v in q]}]})
    elif n in ("StrutEdge39", "WallEdge48"):
        pc = 39 if n == "StrutEdge39" else 48
        ent.append({"name": n, "needs": [box(drawn[pc])], "caps": [{"kind": "cylinder", "r": s["radius"], "h": round(s["height"], 5),
                    "xf": [round(v, 6) for v in s["shape_xf"]]}]})
for e in ent:
    assert e["needs"], e["name"]
out = {"_doc": "EDGECAPS_V68 (switch edgecaps_v68) Elephant walk caps, model glTF frame (fps/v68/edgecaps/edgecaps.gd vehicle_caps, one hook line in "
       "fps/v58/vehicle_v58.gd _build_colliders after toewedge_v66's). One walk-only StaticBody3D EdgeCapV68Walk (layer 512, mask 0) under the "
       "vehicle, excepted from it. TrackSkirt*: per track unit, its plan footprint below 1.55 m clipped to the outer 0.14 m, outer face on the "
       "unit's outermost plane (<= 6 mm proud), sand (-0.35) to 0.40 m: bodies on the sand beside each unit's +z end locked on the drawn outer "
       "face's ridge under the end's slanted underside (lab: 100 lock spots, 60 reached by walking; 0 with the skirts at 3 ride heights). "
       "TrackGapFill*: the 0.47 m gaps between units of a run (narrower than the 0.70 m body). StrutFoot39 + StrutEdge39: the bay strut whose "
       "foot ends 0.14-0.25 m over the floor (fill under the foot inside its outline + a true cylinder r 0.04 on its lower -x edge). "
       "WallEdge48: a true cylinder r 0.04 on the -x hull wall's inner rear upright edge beside the lowered ramp. Built by tools/eleph_caps.py "
       "(plan) + tools/eleph_data.py. Fiction: a video game.",
       "vehicles": {"elephant": ent}}
json.dump(out, open(sys.argv[3], "w"), indent=1)
print(len(ent), "entries,", sum(len(e["caps"]) for e in ent), "caps;", [e["name"] for e in ent])
