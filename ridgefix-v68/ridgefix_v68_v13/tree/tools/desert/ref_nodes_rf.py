"""DESERTMAP: reference values the Godot decoder must reproduce (DTERR-DECODE). python -I tools/desert/ref_nodes.py"""
import json, os
import numpy as np
D = os.environ["RF_D"]
m = json.load(open(os.path.join(D, "desert_map.json")))
n = m["ground"]["n"]
c = np.fromfile(os.path.join(D, "height_2m.r16"), dtype="<u2").reshape(n, n)
pts = [(0, 0), (n - 1, 0), (0, n - 1), (n - 1, n - 1), (3000, 3000), (1500, 2000), (1234, 4321), (4100, 900)]
rows = [{"c": a, "r": b, "code": int(c[b, a]), "y": m["offset_m"] + m["code_m"] * int(c[b, a])} for a, b in pts]
M = (1 << 64) - 1
h = 1469598103934665603
flat = c.ravel()
for v in flat[::97]:
    h = ((h ^ int(v)) * 1099511628211) & M
cnt = flat.size
h ^= cnt
if h >= 1 << 63:
    h -= 1 << 64
ext = int(np.argmax(c)); mn = int(np.argmin(c))
out = {"nodes": rows, "hash": str(h), "max": {"c": ext % n, "r": ext // n, "code": int(flat[ext])}, "min": {"c": mn % n, "r": mn // n, "code": int(flat[mn])}}
json.dump(out, open(os.environ["RF_OUT"], "w"), indent=1)
print("ref written, hash", h)
