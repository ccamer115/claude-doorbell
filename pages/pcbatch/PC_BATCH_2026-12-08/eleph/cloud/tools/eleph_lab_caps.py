"""EDGECAPS_V68 Elephant: the drawn lab (lab_model.json, model frame) + a vehicles_v68.json's caps as walk shapes (layer 512), for eleph_clear.py.
usage: python3 -I eleph_lab_caps.py <lab_model.json> <vehicles_v68.json> <out lab json>. Fiction: a video game."""
import json, sys, copy
D = json.load(open(sys.argv[1])); V = json.load(open(sys.argv[2]))
I = [1.0, 0, 0, 0, 1.0, 0, 0, 0, 1.0, 0, 0, 0]
n = 0
for e in V["vehicles"]["elephant"]:
    for k, c in enumerate(e["caps"]):
        s = {"node": "/root/%s_%d" % (e["name"], k), "layer": 512, "mask": 0, "body_xf": I, "shape_i": k, "mode": 0}
        if c["kind"] == "convex":
            s.update(type="convex", points=c["points"], shape_xf=I)
        else:
            s.update(type="cylinder", radius=c["r"], height=c["h"], shape_xf=c["xf"])
        D["shapes"].append(s); n += 1
D["tag"] = D.get("tag", "") + " + caps " + sys.argv[2].split("/")[-1]
json.dump(D, open(sys.argv[3], "w"))
print(n, "caps added")
