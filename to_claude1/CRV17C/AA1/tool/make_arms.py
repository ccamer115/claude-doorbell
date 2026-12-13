"""AA1: how the 9 props files were made (run once per draft). Fiction: a video game.
1. The T1 arms are the props list the GAME builds (X1 helper tests/v70t1all/t1_dump.gd in T1_ALL.diff), in a tree = v3 + T1_ALL.diff:
     REACH_DESERTRIM_V67=on REACH_RIDGEFIX_V68=on REACH_RINGTOR_V70=on REACH_RINGVAR_V70=on REACH_RINGSTRIP_V70=on REACH_RINGCOVER_V70=on \
     T1_ARM=F2,F3,F5 T1_OUT=ALL_noF4.json godot --headless --path . --script res://tests/v70t1all/t1_dump.gd      (F2 | F3 | F4 | F5 | F2,F3,F5 | F2,F3,F4,F5)
2. base.json = data/v68/ridgefix/props.json as it is (sha 1cd99625).
3. This script: MONDAY_RS.json = ALL_noF4.json + CRV17C/RINGSHAPE/files/data/v70/ringshape/pieces.json (dim = drawn size, as ringshape.gd serves it);
   RED_wall.json = base + 180 boxes closing the 1,000 m circle (the red: every ring-edge walker must be refused).
Usage: python3 -I make_arms.py <dir with ALL_noF4.json and base.json> <ringshape pieces.json>"""
import json, math, os, sys
D, RS = sys.argv[1], sys.argv[2]
d = json.load(open(os.path.join(D, "ALL_noF4.json")))
for p in json.load(open(RS))["pieces"]:
    d["props"].append({k: p[k] for k in ["mesh", "x", "z", "yaw", "dim", "nav", "kind", "rv"]} | {"y": 0.0})
json.dump(d, open(os.path.join(D, "MONDAY_RS.json"), "w"))
b = json.load(open(os.path.join(D, "base.json")))
N = 180
for k in range(N):
    a = 2 * math.pi * k / N; L = 2 * math.pi * 1000 / N + 6
    b["props"].append({"mesh": "", "x": 1000 * math.sin(a), "z": -1000 * math.cos(a), "y": 0.0, "yaw": -a, "dim": [L, 20.0, 12.0], "nav": True, "kind": "red_wall"})
json.dump(b, open(os.path.join(D, "RED_wall.json"), "w"))
