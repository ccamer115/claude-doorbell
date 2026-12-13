"""RINGVAR_V70 gauge (CRV17C T1 F3): recompute P2's four F3 fields from a ringvar_dump.gd json, exactly as P2's
scripts/ring.py (rocks: meshes, dims_unique, height_classes) and scripts/ring2.py (sector_rock_mix) do, and write copies of
P2's part1/part2 with only those fields replaced. Then run CRV17C/Q1/q1_check.py on the copies.
usage: python3 -I f3_metrics.py <dump.json> <P2_part1.json> <P2_part2.json> <out_dir>"""
import json, math, os, sys
from collections import Counter

dump, p1f, p2f, od = sys.argv[1:5]
d = json.load(open(dump))
rr = d["ring"]
p1 = json.load(open(p1f))
p2 = json.load(open(p2f))
hh = [p["dim"][1] for p in rr]
cls = {'<1.0 (no cover)': (0, 1.0), '1.0-1.6 crouch': (1.0, 1.6), '1.6-2.2 stand': (1.6, 2.2), '2.2-4 boulder': (2.2, 4.0), '>=4 big': (4, 999)}
p1["rocks"]["n_in_ring"] = len(rr)
p1["rocks"]["height_classes"] = {k: sum(1 for h in hh if a <= h < b) for k, (a, b) in cls.items()}
p1["rocks"]["meshes"] = Counter(p["mesh"] for p in rr).most_common()
p1["rocks"]["dims_unique"] = len(set(tuple(p["dim"]) for p in rr))
sec = {}
for p in rr:
    a = (math.degrees(math.atan2(p["z"], p["x"])) + 360) % 360
    k = int(a // 45)
    sec.setdefault(k, Counter())[p["mesh"].replace("dfb_rock_", "").replace("_R1", "")] += 1
p2["sector_rock_mix"] = {str(k * 45): {m: round(c / sum(v.values()), 2) for m, c in v.most_common(3)} for k, v in sorted(sec.items())}
os.makedirs(od, exist_ok=True)
json.dump(p1, open(os.path.join(od, "part1.json"), "w"), indent=1)
json.dump(p2, open(os.path.join(od, "part2.json"), "w"), indent=1)
print("F3METRICS switch_on=%s changed=%d ring=%d top=%s %.3f dims_unique=%d stand=%d" % (d["on"], d["changed"], len(rr), p1["rocks"]["meshes"][0][0], p1["rocks"]["meshes"][0][1] / len(rr), p1["rocks"]["dims_unique"], p1["rocks"]["height_classes"]["1.6-2.2 stand"]))
print("F3METRICS height_classes", json.dumps(p1["rocks"]["height_classes"]))
print("F3METRICS meshes", json.dumps(p1["rocks"]["meshes"]))
print("F3METRICS sector_rock_mix", json.dumps(p2["sector_rock_mix"]))
