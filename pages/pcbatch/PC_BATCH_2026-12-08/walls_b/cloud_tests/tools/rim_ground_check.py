"""EDGECAPS_V68: is the Rim v4 ground (data/v67/desertrim/height_2m.r16, sha 57fd7601...) flat under the Anvil layout, and where is the #95 site?
Fiction (a video game). usage: python3 -I rim_ground_check.py <rim height_2m.r16> <anvil_layout.json> <PELSITE_a_trench_layout.json>"""
import json, sys, numpy as np
h16, lay, pel = sys.argv[1:4]
n, step, half = 6001, 2.0, 6000.0
H = np.memmap(h16, dtype="<u2", mode="r", shape=(n, n))
L = json.load(open(lay))
P = np.array([(float(w["pos"]["x"]), float(w["pos"]["z"])) for k in ("buildings", "walls", "vertices", "gates") for w in L.get(k, []) if w.get("pos")])
x0, x1, z0, z1 = P[:, 0].min() - 20, P[:, 0].max() + 20, P[:, 1].min() - 20, P[:, 1].max() + 20   # the Anvil sits at the firebase_anvil POI (0, 0)
c0, c1, r0, r1 = int((x0 + half) / step), int((x1 + half) / step) + 1, int((z0 + half) / step), int((z1 + half) / step) + 1
G = -50 + 0.005 * H[r0:r1 + 1, c0:c1 + 1].astype(float)
print("ANVIL on Rim: %d pieces, x %.0f..%.0f z %.0f..%.0f; ground nodes over the layout + 20 m: %d, height %.3f..%.3f (spread %.3f m)" % (len(P), P[:, 0].min(), P[:, 0].max(), P[:, 1].min(), P[:, 1].max(), G.size, G.min(), G.max(), G.max() - G.min()))
o = json.load(open(pel))["world_origin_xyz"]
c, r = int(round((o[0] + half) / step)), int(round((o[2] + half) / step))
S = -50 + 0.005 * H[r - 15:r + 16, c - 15:c + 16].astype(float)
print("#95 site: layout origin y %.2f (laid on V67S3 ground); Rim ground within 30 m of it %.2f..%.2f. Under the Rim the game moves the site and re-stamps its furrow (fps/v67/crashobj/crashobj.gd, Rim branch; desertrim.json crashobj target_xz), so the site frame keeps its ground (crashobj's own 5 mm check, not measured here)." % (o[1], S.min(), S.max()))
