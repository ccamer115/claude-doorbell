"""EDGECAPS_V68 E2: a walk-test world with a fix file's walk_add pieces (convex) and walk_caps (true cylinders) on the door-fixed lab
(lab_e2_doorfix.json = the walk_replace already done), all on the walk body (layer 512) as the game's aboard.gd + edgecaps.gd build them.
usage: python3 -I e2_lab_fix.py <lab_e2_doorfix.json> <vulture_v68 json> <out lab json> [tag]. Fiction: a video game."""
import json, copy, sys
D = json.load(open(sys.argv[1]))
V = json.load(open(sys.argv[2]))
tag = sys.argv[4] if len(sys.argv) > 4 else "blocktube"
walk = [s for s in D["shapes"] if s["layer"] == 512 and s["type"] == "convex"][0]
pieces = [P for e in V.get("walk_add", []) for P in e["pieces"]]
for i, P in enumerate(pieces):
    r = copy.deepcopy(walk); r["points"] = [v for q in P for v in q]; r["node"] = walk["node"] + "#E2FIX_%s_%d" % (tag, i); D["shapes"].append(r)
caps = [c for e in V.get("walk_caps", []) for c in e["caps"]]
for i, c in enumerate(caps):
    r = copy.deepcopy(walk); r.pop("points"); r.update(type="cylinder", radius=c["r"], height=c["h"], shape_xf=c["xf"]); r["node"] = walk["node"] + "#E2CAP_%s_%d" % (tag, i)
    D["shapes"].append(r)
D["tag"] += " + block + wedge edge tubes" if tag == "blocktube" else " + " + tag
json.dump(D, open(sys.argv[3], "w"))
print(len(pieces), "pieces,", len(caps), "cylinders; walk shapes", sum(1 for s in D["shapes"] if s["layer"] == 512))
