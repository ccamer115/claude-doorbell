# CTR01-FORT before/after top-down still (phone portrait): Astra's vertex-centred spot (d = 0) vs the package's 2.75 m outward spot, v0 corner.
# Kit boxes from the Anvil layout's own collision art; the pedestal outline = the union of the 4 game hulls (data/v68/fortturret_hulls.json).
import sys, json, math, numpy as np
sys.path.insert(0, sys.argv[1] + "/tools")
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from shapely.ops import unary_union, nearest_points
src, hulls_path, out = sys.argv[2], sys.argv[3], sys.argv[4]
sys.argv = ["x", sys.argv[1], src, hulls_path, "0.05", "none"]
code = open(sys.argv[1] + "/tools/place_offset.py").read()
exec(code[:code.index("for vid in sys.argv[5]")])
v = vtx("v0"); K = kit(v)
def ped(d): return unary_union([p for p, a, b in ped_world(v, d, 90.0)])
fig, axs = plt.subplots(2, 1, figsize=(5.4, 10.2))
for ax, d, title in [(axs[0], 0.0, "BEFORE: Astra's spot (on the corner)"), (axs[1], 2.75, "AFTER: 2.75 m outward (package default)")]:
    P = ped(d); hits = []; nb = 0; slabs = ped_world(v, d, 90.0)
    def hov(ky0, ky1, y0, y1): return not (ky1 <= y0 + 1e-3 or ky0 >= y1 - 1e-3)
    for part, bn, kp, ky0, ky1 in K:
        col = "#c0392b" if "body" in part or "socket" in part else ("#27ae60" if "walk" in part or "landing" in part else "#666")
        xs, ys = kp.exterior.xy; ax.fill(xs, ys, color=col, alpha=0.35, lw=0)
        hit = False
        for sp, y0, y1 in slabs:   # a clash only where the heights overlap too (as the placement gauge)
            if hov(ky0, ky1, y0, y1):
                inter = kp.intersection(sp)
                if not inter.is_empty and inter.area > 1e-4: hits.append(inter); hit = True
        nb += 1 if hit else 0
    xs, ys = P.exterior.xy; ax.plot(xs, ys, color="#1f4e9c", lw=2.5)
    ax.fill(xs, ys, color="#1f4e9c", alpha=0.12)
    if hits:
        U = unary_union(hits)
        for g in getattr(U, "geoms", [U]):
            if g.geom_type == "Polygon":
                gx, gy = g.exterior.xy; ax.fill(gx, gy, color="#ff0000", alpha=0.9)
        ax.text(v["x"] - 8.6, v["z"] - 6.9, f"CLIPS {nb} kit boxes:\ncorner post, sockets,\nwall ends, walkways", color="#b00000", fontsize=11, weight="bold", va="top")
    else:
        g, n, ns = 1e9, None, None
        for part, bn, kp, ky0, ky1 in K:
            for sp, y0, y1 in slabs:
                if hov(ky0, ky1, y0, y1):
                    dd = sp.distance(kp)
                    if dd < g: g, n, ns = dd, kp, sp
        a, b = nearest_points(ns, n)
        ax.annotate(f"{g:.3f} m", xy=((a.x + b.x) / 2, (a.y + b.y) / 2), xytext=(v["x"] + 1.0, v["z"] + 4.5), fontsize=11, weight="bold", arrowprops=dict(arrowstyle="->", color="k", lw=1.2))
        ax.annotate("", xy=(a.x, a.y), xytext=(b.x, b.y), arrowprops=dict(arrowstyle="<->", color="k", lw=1.5))
        ax.text(v["x"] - 8.6, v["z"] - 6.9, f"Clear of every kit box\nnearest: corner post\ngap {g:.3f} m (plan view)", color="#0a5d1e", fontsize=11, weight="bold", va="top")
    ax.plot([v["x"]], [v["z"]], "k+", ms=14, mew=2)
    ax.set_aspect("equal"); ax.set_xlim(v["x"] - 9, v["x"] + 7); ax.set_ylim(v["z"] + 7.5, v["z"] - 7.5)
    ax.set_title(title, fontsize=13, weight="bold"); ax.tick_params(labelsize=8)
    ax.set_xlabel("east (m) - outside the fortress", fontsize=9)
fig.suptitle("CTR-01 fortress turret, corner v0 (v16 is the mirror)\nblue = turret base   red = corner post   green = walkway   grey = wall", fontsize=10)
fig.tight_layout(); fig.savefig(out, dpi=200)
