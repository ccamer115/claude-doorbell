"""EDGECAPS_V68 Elephant: walk-test worlds from the laptop's model-only dump (EDGECAPS_DUMP_Elephant_model_only.json: the 64 hulls of
M313_Elephant_R5d_COLLISION.glb, model frame) + a box ground whose top is y 0 (the tracks stand at y 0.03, the ramp toe at 0.04).
  model  dump + ground                                   (what the game always builds)
  full   model + elephantsolid_v66 crates (7 boxes) and lower-stair outer walls (2 convex per side) + elephantdeck_v66 slab
         + toewedge_v66 (walk-only layer 512), built exactly as fps/v66/c1/elephantsolid.gd and fps/v66/elephantfix/toewedge.gd do
         from data/v66/c1/elephantsolid.json and data/v66/elephantfix/elephantfix.json (laptop master, EDGECAPS_IN_4_ELEPHANT)
usage: python3 -I eleph_world.py <dump json> <elephantsolid json> <elephantfix json> <out dir>. Fiction: a video game."""
import json, sys, copy
dump_p, sol_p, fix_p, out = sys.argv[1:5]
D = json.load(open(dump_p)); S = json.load(open(sol_p)); F = json.load(open(fix_p))
I = [1, 0, 0, 0, 1, 0, 0, 0, 1]
def rec(node, typ, layer, **kw):
    r = {"body_rid": 9000 + hash(node) % 1000, "shape_i": 0, "node": node, "layer": layer, "mask": 0, "mode": 0, "type": typ,
         "body_xf": I + [0, 0, 0]}
    r.update(kw); return r
ground = rec("/root/GroundBox", "box", 1, half=[400.0, 1.0, 400.0], shape_xf=I + [0, -1.0, 0])
model = copy.deepcopy(D); model["shapes"].append(ground); model["ground_note"] = "box ground, top y 0"; model["tag"] = "ELEPHANT model + ground"
json.dump(model, open(out + "/lab_model.json", "w"))
full = copy.deepcopy(model); full["tag"] = "ELEPHANT full (elephantsolid + deck + toewedge) + ground"
sh = full["shapes"]
for i, c in enumerate(S["crates"]):
    lo, hi = c
    sh.append(rec("/root/C1Crate%d" % i, "box", 4, half=[(hi[k] - lo[k]) / 2 for k in range(3)], shape_xf=I + [(hi[k] + lo[k]) / 2 for k in range(3)]))
w = S["stair_wall"]; prof = w["profile_zy"]; h = float(w.get("height", 1.35))
for side in (1.0, -1.0):
    for k in range(len(prof) - 1):
        pts = []
        for x in w["x"]:
            for e in (prof[k], prof[k + 1]):
                pts += [side * x, e[1], e[0], side * x, e[1] + h, e[0]]
        sh.append(rec("/root/C1StairWall%s%d" % ("P" if side > 0 else "S", k), "convex", 4, points=pts, shape_xf=I + [0, 0, 0]))
for j, c in enumerate(S["deck_slabs"]):
    lo, hi = c
    sh.append(rec("/root/C1DeckSlab%d" % j, "box", 4, half=[(hi[k] - lo[k]) / 2 for k in range(3)], shape_xf=I + [(hi[k] + lo[k]) / 2 for k in range(3)]))
for n, wd in enumerate(F["toe_wedges"]["elephant"]):
    x0, x1 = wd["x"]; tz = wd["toe_z"]; into = 1.0 if wd.get("hull_dir", 1.0) >= 0 else -1.0
    top = wd["top_y"]; below = wd.get("below", 0.5); run = wd.get("len", 1.4); lap = wd.get("overlap", 0.4)
    pts = []
    for x in (x0, x1):
        pts += [x, -below, tz - into * run, x, top, tz, x, top, tz + into * lap, x, -below, tz + into * lap]
    sh.append(rec("/root/ToeWedgeV66/Wedge%d" % n, "convex", 512, points=pts, shape_xf=I + [0, 0, 0]))
json.dump(full, open(out + "/lab_full.json", "w"))
print("model", len(model["shapes"]), "full", len(full["shapes"]))
