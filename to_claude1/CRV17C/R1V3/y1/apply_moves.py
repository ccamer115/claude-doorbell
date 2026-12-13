# apply an F2 moves.json (index i into ridgefix props.json, "from" xz check) -> a full props.json for ring_gates --props
import json, sys
props_p, moves_p, out_p = sys.argv[1:4]
doc = json.load(open(props_p))
lst = doc["props"] if isinstance(doc, dict) and "props" in doc else doc
mv = json.load(open(moves_p))["moves"]
bad = 0
for m in mv:
    p = lst[m["i"]]
    if abs(p["x"] - m["from"][0]) > 0.11 or abs(p["z"] - m["from"][1]) > 0.11:
        bad += 1; continue
    p["x"], p["z"] = m["x"], m["z"]
    if "y" in m and "y" in p: p["y"] = m["y"]
json.dump(doc, open(out_p, "w"))
print("moved %d of %d, index/from mismatches %d" % (len(mv) - bad, len(mv), bad))
sys.exit(1 if bad else 0)
