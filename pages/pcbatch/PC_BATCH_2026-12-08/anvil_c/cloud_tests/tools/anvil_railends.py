"""ANVIL_c: put back ONLY the walkway's OUTER rail end posts (x = +-5.62, the ends that border the railless end stretch).
These ends face no other rail, so a post there narrows no rail gap (the ANVIL problem was the posts at the 3 inner gaps).
The corner walk-ups made these ends a walking route (walkway -> corner -> firing step); a capsule tangent to the sharp end edge locks there.
usage: python3 -I anvil_railends.py <caps json in> <ANVIL caps json (has the posts)> <out json>"""
import json, sys
src, anv, out = sys.argv[1:4]
C = json.load(open(src))
A = json.load(open(anv))
want = {"end BOX_CORE_WALK_RAIL_3 z-1", "end BOX_CORE_WALK_RAIL_0 z+1", "end BOX_CORE_RAIL_HIGH_0 z+1"}
got = []
for c in A["caps"]:
    if c["piece"] == "unsc_walkway_R4.glb" and c["name"] in want and c["name"] not in [g["name"].split(": ")[-1] for g in got]:
        assert abs(abs(c["xf"][9]) - 5.62) < 1e-6, c
        d = {k: v for k, v in c.items() if k != "probe"}
        d["name"] = "outer rail end post: " + c["name"]
        if "WALK_RAIL" in c["name"]:   # the pose a walk-in checks (PC probe LOCKS): feet tangent to the rail's inner face at its end
            d["probe"] = {"feet": [5.6203 if c["xf"][9] > 0 else -5.6203, 0.76, -0.6926], "h": 1.9}
        got.append(d)
assert len(got) == 3, got
C["caps"] = [c for c in C["caps"] if not c["name"].startswith("outer rail end post")] + got
# that end has its post back: it is no longer a RAILEND (no cap) pose
C["railend_probes"] = [r for r in C.get("railend_probes", []) if not (r["piece"] == "unsc_walkway_R4.glb" and r["name"] in want)]
C["job"] = "EDGECAPS_V68 ANVIL_c"
json.dump(C, open(out, "w"), indent=1)
print("caps", len(C["caps"]), "added", [g["name"] for g in got], "railend_probes", len(C["railend_probes"]))
