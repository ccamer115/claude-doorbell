"""EDGECAPS_V68 E2: the walk-test world = the laptop's model-only dump of the parked E2 + a flat box ground whose top is y 0 (the craft's ground line).
usage: python3 -I e2_ground.py <dump json> <out json>   (rebuilds e2/lab_e2_ground.json). Fiction: a video game."""
import json, sys
D = json.load(open(sys.argv[1]))
D["shapes"].append({"body_rid": 9, "shape_i": 0, "node": "/root/GroundBox", "layer": 1, "mask": 0, "mode": 0, "type": "box", "half": [400.0, 1.0, 400.0],
                    "body_xf": [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0], "shape_xf": [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -1.0, 0]})
D["ground_note"] = "box ground, top at y 0 (the gear boxes stand at y 0..0.4), as the Anvil tests"
json.dump(D, open(sys.argv[2], "w"))
