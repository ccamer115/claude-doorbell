# CORNER-SOCKET review sheets (phone portrait, 1080 px wide). Plan views use the real kit collision boxes from the V68 fold copy.
import sys, json, math
import numpy as np
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, Polygon as MPoly, Wedge
from shapely.geometry import MultiPoint, Point

SRC, HULLS, AUDIT, OUT = sys.argv[1:5]
L = json.load(open(SRC + "/data/v66/desert/anvil_layout.json"))
C = json.load(open(SRC + "/data/v66/desert/anvil_collision_art.json"))["pieces"]
H = json.load(open(HULLS)); SLABS = [np.array(h).reshape(-1, 3) for h in H["intact_pedestal"]]
A = json.load(open(AUDIT))["vertices"]
plt.rcParams.update({"font.size": 15, "font.family": "DejaVu Sans"})
UNSC = "#2f6b3a"


def rot_y(deg):
    a = math.radians(deg); c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def kit_near(vx, vz, r=11):
    out = []
    for w in L["walls"]:
        o = np.array([w["pos"]["x"], 0.0, w["pos"]["z"]])
        if math.hypot(o[0] - vx, o[2] - vz) > 14: continue
        B = rot_y(w["godot_rotation_y_deg"])
        for row in C.get(w["glb"].split("/")[-1], []):
            if "p" in row: continue
            x = row["x"]; lb = np.array([[x[0], x[3], x[6]], [x[1], x[4], x[7]], [x[2], x[5], x[8]]])
            c = np.array(row["c"], float); h = np.array(row["s"], float) / 2; R = B @ lb; cc = o + B @ c
            W = np.array([cc + R @ (h * np.array([a, b, d])) for a in (-1, 1) for b in (-1, 1) for d in (-1, 1)])
            p = MultiPoint([tuple(q) for q in W[:, [0, 2]]]).convex_hull
            if p.distance(Point(vx, vz)) > r: continue
            out.append(dict(w=w, n=row["n"], p=p))
    return out


def ctr_poly(vx, vz, yaw):
    R = rot_y(yaw); polys = []
    for P in SLABS:
        W = (R @ P.T).T + [vx, 0, vz]
        polys.append(MultiPoint([tuple(q) for q in W[:, [0, 2]]]).convex_hull)
    from shapely.ops import unary_union
    return unary_union(polys)


def colour(kind):
    if kind in ("titanium", "gate_titanium"): return "#6d6d6d"
    if "walk" in kind or "firing" in kind: return "#5fbf7f"
    return "#b8483e"


def plan(ax, ring, vid, title, cut=True, gate_lane=False):
    v = [x for x in A if x["ring"] == ring and x["vid"] == vid][0]
    vx, vz = v["x"], v["z"]
    for b in kit_near(vx, vz):
        P0 = Point(vx, vz)
        corner_set = b["w"]["part_id"].startswith(vid + "_") or (b["p"].distance(P0) < 3.25 and ("RETURN" in b["n"] or "TIP" in b["n"] or "landing" in b["w"]["kind"]))
        xs, ys = b["p"].exterior.xy
        if corner_set and cut:
            ax.fill(xs, ys, facecolor="none", edgecolor="#c0392b", lw=0.8, ls=(0, (2, 2)))
        else:
            ax.fill(xs, ys, color=colour(b["w"]["kind"]), alpha=0.75 if b["w"]["kind"] in ("titanium", "gate_titanium") else 0.45, lw=0)
    for r, col, ls, lab in [(2.75, "#1f4e9c", "-", "base 2.75"), (3.0, "#1f4e9c", "--", "head swing 3.0"), (3.6, "#8e44ad", ":", "collar walk ring 3.6")]:
        ax.add_patch(Circle((vx, vz), r, fill=False, ec=col, ls=ls, lw=2))
    cp = ctr_poly(vx, vz, v["rest_yaw"])
    xs, ys = cp.exterior.xy
    ax.fill(xs, ys, color="#1f4e9c", alpha=0.18); ax.plot(xs, ys, color="#1f4e9c", lw=2.5)
    ax.plot([vx], [vz], "k+", ms=16, mew=2.5)
    if gate_lane:
        g = [g for g in L["gates"] if g["ring"] == ring and abs(math.hypot(g["pos"]["x"] - vx, g["pos"]["z"] - vz) - 9) < 0.05][0]
        d = np.array([g["pos"]["x"] - vx, g["pos"]["z"] - vz]) / 9; n = np.array([-d[1], d[0]])
        st = np.array([vx, vz]) + d * (9 - g["clear_opening_m"] / 2)
        lane = [st + n * 6, st + d * 9 + n * 6, st + d * 9 - n * 6, st - n * 6]
        ax.add_patch(MPoly(lane, closed=True, fc="#f1c40f", alpha=0.25, ec="#b7950b", lw=1.5))
        el = st + d * (0.87)
        ax.plot([el[0] + n[0] * 6, el[0] - n[0] * 6], [el[1] + n[1] * 6, el[1] - n[1] * 6], color="#b7950b", lw=2, ls="--")
    ax.set_aspect("equal"); ax.set_xlim(vx - 6.5, vx + 6.5); ax.set_ylim(vz + 6.5, vz - 6.5)
    ax.set_xticks([]); ax.set_yticks([])
    ax.set_title(title, fontsize=17, fontweight="bold", loc="left")
    return v


# ---------------- sheet 1: the standard ----------------
fig = plt.figure(figsize=(10.8, 22.0), dpi=100)
fig.text(0.04, 0.975, "Hex-corner turret socket (proposal CS-1)", fontsize=27, fontweight="bold", color=UNSC)
fig.text(0.04, 0.957, "Every hex corner is one shared socket. The turret sits ON the corner;\nthe wall ends there get shorter. Measured on the real kit (V68 fold copy).", fontsize=16, va="top")

ax = fig.add_axes([0.04, 0.595, 0.92, 0.315])
v = plan(ax, "firebase_command", "v0", "1. Fortress corner v0 with the CTR-01 on the corner")
ax.text(0.02, 0.03, "blue = CTR-01 base (real hulls)    grey = wall    green = walkway\n"
        "red dashes = the corner set that comes out (corner post, 2 sockets,\n2 landings, the wall + walkway end pieces, 2.75 m each side)\n"
        f"gap CTR-01 to the wall that stays: {v['ctr_gap_m']:.2f} m (all 80 non-gate corners)", transform=ax.transAxes, fontsize=13,
        va="bottom", bbox=dict(fc="white", ec="#999", alpha=0.92))

# zones
ax2 = fig.add_axes([0.04, 0.33, 0.92, 0.25]); ax2.axis("off")
ax2.set_title("2. The socket in numbers", fontsize=19, fontweight="bold", loc="left")
rows = [("Socket centre", "the hex corner itself, at ground level"),
        ("Base disc", "radius 2.75 m, 0-3.0 m high: turret base only"),
        ("Head swing", "radius 3.0 m, 3.0-5.0 m high: nothing else"),
        ("Collar ring", "2.75-3.6 m, 0-2.4 m: walk-round deck"),
        ("Buildings", "stay 3.85 m from every corner below 6 m"),
        ("Wall ends", "stop 2.75 m from the corner (end piece out)"),
        ("Rest facing", "outward, away from the built hexes"),
        ("Firing arc", "auto: rays at muzzle height, shown when placing"),
        ("Line of fire", "never through own walls/buildings (as now)")]
for i, (a, b) in enumerate(rows):
    y = 0.90 - i * 0.105
    ax2.text(0.0, y, a, fontsize=16, fontweight="bold", color=UNSC, transform=ax2.transAxes)
    ax2.text(0.30, y, b, fontsize=16, transform=ax2.transAxes)

# sharing schematic
ax3 = fig.add_axes([0.02, 0.02, 0.96, 0.29]); ax3.set_aspect("equal"); ax3.axis("off")
ax3.set_title("3. One socket, shared by 1, 2 or 3 buildings", fontsize=19, fontweight="bold", loc="left")


def hexp(cx, cz, r=1.0):
    return [(cx + r * math.cos(math.radians(a)), cz + r * math.sin(math.radians(a))) for a in range(0, 360, 60)]


cases = [("1 building\n(outer corner)", [0]), ("2 buildings\n(inner corner)", [0, 1]), ("3 buildings\n(inside the base)", [0, 1, 2])]
for k, (lab, built) in enumerate(cases):
    ox = k * 3.6
    angs = [180, 60, 300]   # hex centres around the corner at (ox,0)
    for j, a in enumerate(angs):
        cx, cz = ox + math.cos(math.radians(a)), math.sin(math.radians(a))
        ax3.add_patch(MPoly(hexp(cx, cz), closed=True, fc="#cfe3d3" if j in built else "#f4f1ea", ec="#999", lw=1))
        if j in built:
            ax3.text(cx, cz, "built", ha="center", va="center", fontsize=12, color=UNSC)
    # walls = edges between a built and an unbuilt hex at this corner (edges at 0,120,240 from the corner)
    for e in (0, 120, 240):
        # the two hexes either side of edge e are at e-60 and e+60
        side = [j for j, a in enumerate(angs) if min(abs((a - e + 180) % 360 - 180), 999) == 60]
        if len([j for j in side if j in built]) == 1:
            ax3.plot([ox, ox + math.cos(math.radians(e))], [0, math.sin(math.radians(e))], color="#555", lw=5, solid_capstyle="butt")
    ax3.add_patch(Circle((ox, 0), 0.153, fc="#1f4e9c", ec="#1f4e9c", alpha=0.85))   # 2.75 m / 18 m
    ax3.add_patch(Circle((ox, 0), 0.2, fill=False, ec="#8e44ad", ls=":", lw=2))
    ax3.text(ox, -1.25, lab, ha="center", va="top", fontsize=14)
ax3.text(-1.2, 1.35, "blue = the one turret socket   dark line = outer wall   purple = collar", fontsize=13)
ax3.text(-1.2, -2.05, "No wall between two built hexes (★ Q2). One turret per corner.\nEach built hex adds its own collar piece; the turret is the same.", fontsize=14, va="top")
ax3.set_xlim(-1.3, 8.4); ax3.set_ylim(-2.6, 1.6)
fig.savefig(OUT + "/CORNER_SOCKET_sheet1_standard.png", dpi=100); plt.close(fig)

# ---------------- sheet 2: audit + gate + turrets + questions ----------------
fig = plt.figure(figsize=(10.8, 22.0), dpi=100)
fig.text(0.04, 0.977, "Corner audit: 102 corners, 10 buildings", fontsize=26, fontweight="bold", color=UNSC)
fig.text(0.04, 0.962, "CTR-01 ON the corner after the end pieces come out. Real collision boxes.", fontsize=15, va="top")
import collections
R = collections.OrderedDict()
for x in A:
    r = R.setdefault(x["ring"], dict(n=0, ok=0, gate=0, b=99, a0=999, a1=0))
    r["n"] += 1; r["b"] = min(r["b"], x["bld_min_m"]); r["a0"] = min(r["a0"], x["arc_deg"]); r["a1"] = max(r["a1"], x["arc_deg"])
    if x["gate"]: r["gate"] += 1
    elif x["ctr_gap_m"] >= 0.05: r["ok"] += 1
NAMES = {"firebase_command": "Firebase Command", "vehicle_depot": "Vehicle Depot", "air_pad": "Air Pad", "supply_depot": "Supply Depot",
         "barracks": "Barracks", "armory": "Armory", "research": "Research", "reactor": "Reactor", "shield_tower": "Shield Tower", "sensor_tower": "Sensor Tower"}
ax = fig.add_axes([0.03, 0.62, 0.94, 0.33]); ax.axis("off")
hdr = ["Building", "Corners", "CTR-01\nfits", "Gate\ncorner", "Nearest\nbuilding", "Clear arc"]
cells = [[NAMES[k], str(r["n"]), str(r["ok"]), str(r["gate"]), f"{r['b']:.1f} m", f"{r['a0']}-{r['a1']}°"] for k, r in R.items()]
cells.append(["All", str(sum(r["n"] for r in R.values())), str(sum(r["ok"] for r in R.values())), str(sum(r["gate"] for r in R.values())),
              f"{min(r['b'] for r in R.values()):.1f} m", f"{min(r['a0'] for r in R.values())}-{max(r['a1'] for r in R.values())}°"])
t = ax.table(cellText=cells, colLabels=hdr, loc="upper center", cellLoc="center", colWidths=[0.30, 0.12, 0.12, 0.12, 0.16, 0.18])
t.auto_set_font_size(False); t.set_fontsize(15); t.scale(1, 2.35)
for (i, j), c in t.get_celld().items():
    if i == 0: c.set_facecolor("#d8e8dc"); c.set_text_props(fontweight="bold")
    if i == len(cells): c.set_text_props(fontweight="bold")
    if j == 3 and i > 0: c.set_facecolor("#fdebd0")
    if j == 2 and i > 0: c.set_facecolor("#e3f1e6")
ax.text(0.0, 0.29, "Fits = 0.29 m clear of the wall that stays (needs the split wall-end\npieces, sheet 1). Today, uncut: 0 of 102 fit (red control).\n"
        "Nearest building is 3.9 m or more at every corner: no building moves.\nArc = clear ground-fire directions at muzzle height out to 150 m.",
        fontsize=14, va="top", transform=ax.transAxes)

ax = fig.add_axes([0.04, 0.285, 0.92, 0.34])
v = plan(ax, "barracks", "v4", "Gate corners (22): CTR-01 blocks the gate", cut=True, gate_lane=True)
ax.text(0.02, 0.03, f"yellow = gate opening; dashed = Elephant's 0.87 m side margin\nCTR-01 base reaches {v['gate']['ctr_intrusion_m']:.2f} m into the opening.\n"
        "Today these corners hold the small kit turret: it fits.", transform=ax.transAxes, fontsize=13, va="bottom", bbox=dict(fc="white", ec="#999", alpha=0.92))

ax = fig.add_axes([0.04, 0.02, 0.92, 0.24]); ax.axis("off")
ax.set_title("Small turrets that must fit (measured from the models)", fontsize=17, fontweight="bold", loc="left")
tt = [("CTR-01 auto turret (Astra R2)", "base 2.71 m, swing 2.97 m, 4.48 m tall", "fits 80 / gate: no"),
      ("Kit corner turret R4", "0.82 m radius, 3.19 m tall", "fits all 102"),
      ("MG nest R4", "0.93 m radius, 2.28 m tall", "fits all 102"),
      ("Point-defence gun (base guns)", "35 m long, 8 m tall", "not small: full hex")]
for i, (a, b, c) in enumerate(tt):
    y = 0.80 - i * 0.16
    ax.text(0.0, y, a, fontsize=15, fontweight="bold", transform=ax.transAxes)
    ax.text(0.0, y - 0.07, b, fontsize=14, transform=ax.transAxes)
    ax.text(1.0, y - 0.035, c, fontsize=14, ha="right", transform=ax.transAxes, color=UNSC if "all" in c else "#a04000")
ax.text(0.0, 0.08, "Questions for Costa: gate corners and walls between neighbours (in the .md).", fontsize=14, transform=ax.transAxes, color="#555")
fig.savefig(OUT + "/CORNER_SOCKET_sheet2_audit.png", dpi=100); plt.close(fig)
print("ok")
