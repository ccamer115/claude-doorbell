"""AA1: free width of the R1 C and D pinches for a props file, with R1's own rule (lane width = 2 x distance to the nearest slope >= 22 deg or
rock cell, 4 m grid, capped 60) measured along each route within 60 m of its named pinch (the narrowest point there). Fiction: a video game.
Usage: python3 -I pinch_width.py <tree> <height r16> <routes.json> <props.json> [<props.json> ...]"""
import json, math, os, sys
import numpy as np
from scipy import ndimage
tree, hp, rp = sys.argv[1:4]
sys.path.insert(0, os.path.join(tree, "tools", "desert"))
os.environ["DESERT_DATA_DIR"] = os.path.join(tree, "data", "v68", "ridgefix")
import bake_nav as B
m = json.load(open(os.path.join(tree, "data", "v68", "ridgefix", "desert_map.json"))); n = m["ground"]["n"]
h = np.fromfile(hp, dtype="<u2").reshape(n, n).astype(np.float64) * m["code_m"] + m["offset_m"]
sl = B.cell_slope(h, 2.0); k = 2; n2 = sl.shape[0] // k
sl4 = sl[:n2 * k, :n2 * k].reshape(n2, k, n2, k).max(axis=(1, 3))
R = [r for r in json.load(open(rp))["routes"] if r["pocket"] in ("C", "D") and r["mode"] == "vehicle"]
half = 6000.0
for pf in sys.argv[4:]:
    props = json.load(open(pf))["props"]
    near = [p for p in props if p.get("nav") and abs(p["x"]) < 2600 and abs(p["z"]) < 2600]
    blocked = (sl4 > 22.0) | B.stamp_props(near, sl4.shape, 4.0, half, 0.0)
    dist = ndimage.distance_transform_edt(~blocked) * 4.0
    out = []
    for r in R:
        px, pz = r["pinch"]["x"], r["pinch"]["z"]
        w = []
        for x, z, _ in r["polyline_xzy"]:
            if math.hypot(x - px, z - pz) <= 60:
                w.append(min(60.0, 2 * dist[int((z + half) / 4), int((x + half) / 4)]))
        out.append("%s %s %.0f" % (r["id"], r["pinch"]["name"].replace(" ", "_"), min(w) if w else -1))
    print("PINCH %s: %s" % (os.path.basename(os.path.dirname(pf)) + "/" + os.path.basename(pf), "; ".join(out)))
