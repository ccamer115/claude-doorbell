"""EDGECAPS_V68: top view of the dumped shapes near one kit piece place, in that piece's frame, coloured by top height. Fiction (a video game).
python3 topview.py <dump.json> <piece glb> <place index> x0 x1 z0 z1 <out.png> [ymax=2.5]"""
import json, sys
import numpy as np
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon
from scipy.spatial import ConvexHull
D = json.load(open(sys.argv[1]))["shapes"]
C = json.load(open("/home/user/w/gb_game/data/v66/desert/anvil_collision_art.json"))["pieces"]
glb, pi = sys.argv[2], int(sys.argv[3]); x0, x1, z0, z1 = map(float, sys.argv[4:8]); out = sys.argv[8]
ymax = float(sys.argv[9].split("=")[1]) if len(sys.argv) > 9 else 2.5
def xf(a):
    m = np.eye(4); m[:3, :3] = np.array(a[:9]).reshape(3, 3).T; m[:3, 3] = a[9:12]; return m
ref = [b for b in C[glb] if b["n"] == "BOX_CORE_WALK_DECK"][0]
L = np.eye(4); L[:3, :3] = np.array(ref["x"]).reshape(3, 3).T; L[:3, 3] = ref["c"]
decks = [s for s in D if s["node"].endswith(glb + "#" + ref["n"])]
full = lambda s: xf(s["body_xf"]) @ xf(s["shape_xf"])
P = full(decks[pi]) @ np.linalg.inv(L); Pi = np.linalg.inv(P)
fig, ax = plt.subplots(figsize=(10, 10 * (z1 - z0) / (x1 - x0)))
cm = plt.get_cmap("viridis")
items = []
for s in D:
    if "Ground" in s["node"]: continue
    M = Pi @ full(s)
    if s["type"] == "box": pts = np.array([[a, b, c] for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)]) * np.array(s["half"])
    elif s["type"] == "convex": pts = np.array(s["points"]).reshape(-1, 3)
    elif s["type"] == "cylinder":
        r, h = s["radius"], s["height"] / 2; t = np.linspace(0, 2 * np.pi, 12)
        pts = np.array([[r * np.cos(a), y, r * np.sin(a)] for a in t for y in (-h, h)])
    else: continue
    w = (M[:3, :3] @ pts.T).T + M[:3, 3]
    if w[:, 0].max() < x0 or w[:, 0].min() > x1 or w[:, 2].max() < z0 or w[:, 2].min() > z1 or w[:, 1].min() > ymax: continue
    try: hull = ConvexHull(w[:, [0, 2]])
    except Exception: continue
    items.append((w[:, 1].max(), w[hull.vertices][:, [0, 2]], s))
for top, poly, s in sorted(items, key=lambda t: t[0]):
    cap = "EdgeCapV68" in s["node"]
    ax.add_patch(Polygon(poly, closed=True, fc=cm(min(top, ymax) / ymax), ec="red" if cap else "k", lw=1.2 if cap else 0.4, alpha=0.5 if cap else 0.9))
    c = poly.mean(0)
    if (poly[:, 0].max() - poly[:, 0].min()) * (poly[:, 1].max() - poly[:, 1].min()) > 0.02:
        ax.text(c[0], c[1], "%.2f" % top, fontsize=6, ha="center", va="center", color="w" if top < ymax * 0.6 else "k", clip_on=True)
ax.set_xlim(x0, x1); ax.set_ylim(z1, z0); ax.set_aspect("equal"); ax.grid(lw=0.3)
ax.set_xlabel("x (piece frame)"); ax.set_ylabel("z (piece frame; open edge at z -1.125)")
ax.set_title("%s place %d: top heights (m above the piece base); red = caps" % (glb, pi), fontsize=9)
plt.savefig(out, dpi=110, bbox_inches="tight"); print("wrote", out, len(items), "shapes")
