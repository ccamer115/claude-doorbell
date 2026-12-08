"""EDGECAPS_V68 Elephant: top-view slices of the DRAWN mesh vs the collision pieces vs the caps near the -x ramp side. Fiction: a video game.
usage: python3 -I slice_alcove.py vis.json col.json caps.json out.png side(-1|1)"""
import json, sys
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
vis = json.load(open(sys.argv[1])); col = json.load(open(sys.argv[2])); caps = json.load(open(sys.argv[3]))["vehicles"]["elephant"]
out = sys.argv[4]; sg = float(sys.argv[5])
H = [0.3, 0.7, 1.1, 1.5, 1.75, 2.0]
X0, X1, Z0, Z1 = 4.9, 9.4, -15.3, -10.6
def cut(tri, y):
    pts = []
    for i in range(3):
        a, b = tri[i], tri[(i + 1) % 3]
        if (a[1] - y) * (b[1] - y) < 0:
            t = (y - a[1]) / (b[1] - a[1]); pts.append((a[0] + t * (b[0] - a[0]), a[2] + t * (b[2] - a[2])))
    return pts if len(pts) == 2 else None
def hull_cut(points, y):   # a convex cap's points -> its cross-section at y (convex hull of edge crossings, brute force)
    P = [points[i:i + 3] for i in range(0, len(points), 3)]
    xs = []
    for i in range(len(P)):
        for j in range(i + 1, len(P)):
            a, b = P[i], P[j]
            if (a[1] - y) * (b[1] - y) <= 0 and a[1] != b[1]:
                t = (y - a[1]) / (b[1] - a[1]); xs.append((a[0] + t * (b[0] - a[0]), a[2] + t * (b[2] - a[2])))
    if len(xs) < 3: return None
    xs = sorted(set(xs)); 
    def cr(o, a, b): return (a[0]-o[0])*(b[1]-o[1]) - (a[1]-o[1])*(b[0]-o[0])
    lo, hi = [], []
    for p in xs:
        while len(lo) >= 2 and cr(lo[-2], lo[-1], p) <= 0: lo.pop()
        lo.append(p)
    for p in reversed(xs):
        while len(hi) >= 2 and cr(hi[-2], hi[-1], p) <= 0: hi.pop()
        hi.append(p)
    return lo[:-1] + hi[:-1]
fig, axs = plt.subplots(2, 3, figsize=(15, 10))
for ax, y in zip(axs.flat, H):
    for T, c, lw in ((vis, "0.25", 0.6), (col, "tab:blue", 1.2)):
        for t in T:
            tri = t["t"]
            if sg * min(p[0] for p in tri) < 0 and sg * max(p[0] for p in tri) < 0: continue
            s = cut(tri, y)
            if s: ax.plot([sg * s[0][0], sg * s[1][0]], [s[0][1], s[1][1]], color=c, lw=lw)
    for e in caps:
        for cp in e["caps"]:
            if cp["kind"] == "convex":
                h = hull_cut(cp["points"], y)
                if h and any(X0 <= sg * p[0] <= X1 and Z0 <= p[1] <= Z1 for p in h):
                    ax.fill([sg * p[0] for p in h], [p[1] for p in h], color="tab:red", alpha=0.35, lw=0)
            else:
                xf = cp["xf"]; o = xf[9:12]; ax_y = xf[3:6]; hh = cp["h"] / 2
                lo = o[1] - abs(ax_y[1]) * hh; hi = o[1] + abs(ax_y[1]) * hh
                if lo - cp["r"] <= y <= hi + cp["r"] and X0 <= sg * o[0] <= X1 and Z0 <= o[2] <= Z1:
                    ax.add_patch(plt.Circle((sg * o[0], o[2]), max(cp["r"], 0.03), color="tab:red"))
    if y >= 1.0:
        ax.annotate("drawn rear pillar\n(no collision)", (6.45, -13.15), (7.3, -14.4), fontsize=8, arrowprops=dict(arrowstyle="->", lw=0.6))
        if y >= 1.5: ax.annotate("drawn post\n(no collision)", (6.2, -12.2), (5.0, -12.9), fontsize=8, arrowprops=dict(arrowstyle="->", lw=0.6))
        if y >= 1.7: ax.annotate("collision hull piece:\nunderside 1.67 m here,\ndrawn underside 2.30 m", (7.1, -12.5), (7.6, -13.6), fontsize=8, color="tab:blue", arrowprops=dict(arrowstyle="->", lw=0.6, color="tab:blue"))
    if y < 1.0:
        ax.annotate("ramp side panel\n(TEMP, 2.5 cm)", (5.85, -13.0) if y > 0.5 else (5.75, -13.3), (6.6, -14.4), fontsize=8, arrowprops=dict(arrowstyle="->", lw=0.6))
    ax.set_xlim(X0, X1); ax.set_ylim(Z0, Z1); ax.set_aspect("equal"); ax.grid(lw=0.3)
    ax.set_title("y %.2f m: drawn mesh (grey), collision (blue), caps (red)" % y, fontsize=9)
    ax.set_xlabel("%s x (m, outward)" % ("-" if sg < 0 else "+")); ax.set_ylabel("z (m, stern down)")
fig.suptitle("Elephant %s side, behind the hull's rear end beside the lowered ramp (model frame). Fiction: a video game." % ("-x" if sg < 0 else "+x"))
fig.tight_layout(); fig.savefig(out, dpi=80)
print("wrote", out)
