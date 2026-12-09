# CS1_GATE_ALTS sheet: the gate corner seen THROUGH the gate (horizontal = metres along the gate edge from the gate centre,
# vertical = height). Real silhouettes: Tortoise_R5a.glb (J-108 r5), CTR_01_intact/wreck.glb (Astra R2, CTR01_FORT_b copy),
# unsc_turret_R4.glb (kit corner turret). Gate numbers from anvil_layout.json (opening 16.01 m, corner at 9.0 m).
import sys, json, math
import numpy as np, trimesh
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MPoly, Rectangle

TORT, CTR, CTRW, KIT, OUT = sys.argv[1:6]
plt.rcParams.update({"font.size": 14, "font.family": "DejaVu Sans"})
UNSC = "#2f6b3a"; RED = "#c0392b"
HALF_OPEN = 16.01 / 2; S_CORNER = 9.0; DRIFT = (16.01 - 14.27) / 2


def verts(path):
    s = trimesh.load(path); V = []
    for node in s.graph.nodes_geometry:
        T, g = s.graph.get(node); m = s.geometry[g].copy(); m.apply_transform(T); V.append(m.vertices)
    return np.vstack(V)


def profile(V, step=0.1, radial=False, centre=(0.0, 0.0)):
    ys = np.arange(0, V[:, 1].max() + step, step); out = []
    for y in ys:
        v = V[(V[:, 1] >= y) & (V[:, 1] < y + step)]
        if len(v) == 0: continue
        w = np.hypot(v[:, 0] - centre[0], v[:, 2] - centre[1]).max() if radial else np.abs(v[:, 0]).max()
        out.append((y, y + step, w))
    return out


TP = profile(verts(TORT), 0.25)
CV = verts(CTR); CP = profile(CV, 0.1, radial=True)                   # rotation-safe envelope about the base centre
CWP = profile(verts(CTRW), 0.1, radial=True)
KP = profile(verts(KIT), 0.1, radial=True)


def shape(prof, sc, yb=0.0, scale=1.0):
    # symmetric silhouette polygon centred at s = sc
    right = [(sc + w * scale, yb + y0 * scale) for y0, y1, w in prof] + [(sc + prof[-1][2] * scale, yb + prof[-1][1] * scale)]
    left = [(sc - w * scale, yb + y) for (y, w) in [(p[1] * 1.0, p[2]) for p in prof][::-1]]
    left = [(sc - w * scale, yb + y1 * scale) for y0, y1, w in prof[::-1]] + [(sc - prof[0][2] * scale, yb + prof[0][0] * scale)]
    return right + left


def clash(prof, sc, yb, scale=1.0):
    # least horizontal gap (m) between this shape and the Tortoise pushed DRIFT towards the corner, over shared heights
    g = 1e9
    for y0, y1, w in prof:
        Y0, Y1 = yb + y0 * scale, yb + y1 * scale
        tw = max([t[2] for t in TP if t[1] > Y0 and t[0] < Y1] or [0])
        if tw == 0: continue
        g = min(g, (sc - w * scale) - (tw + DRIFT))
    return g


def base_axes(ax, title, ok=None):
    ax.add_patch(Rectangle((-HALF_OPEN, -0.4), 2 * HALF_OPEN, 0.4, fc="#e9d9a6", ec="none"))
    ax.axvline(HALF_OPEN, color="#b7950b", lw=2, ls="--")
    # Tortoise centred (solid) and pushed 0.87 m to this side (dashed)
    ax.add_patch(MPoly(shape(TP, 0.0), closed=True, fc="#9aa5ad", ec="#5d6d7e", lw=1, alpha=0.75))
    ax.add_patch(MPoly(shape(TP, DRIFT), closed=True, fill=False, ec="#5d6d7e", lw=1, ls=":"))
    ax.text(1.0, 5.5, "Tortoise", fontsize=12, color="#2c3e50")
    # far wall receding from the corner at 120 deg (projected), 2.25 m
    ax.add_patch(Rectangle((S_CORNER, 0), 3.6, 2.25, fc="#7f8c8d", ec="none", alpha=0.6))
    ax.plot([S_CORNER], [-0.2], "k^", ms=9)
    ax.set_xlim(0.5, 12.6); ax.set_ylim(-0.4, 15.0); ax.set_aspect("equal")
    ax.set_xticks([0, 4, 8, 12]); ax.set_yticks([0, 5, 10, 15]); ax.tick_params(labelsize=10)
    col = "#222" if ok is None else (UNSC if ok else RED)
    ax.set_title(title, fontsize=14, fontweight="bold", loc="left", color=col)


def draw(ax, prof, sc, yb=0.0, fc="#1f4e9c", alpha=0.85):
    ax.add_patch(MPoly(shape(prof, sc, yb), closed=True, fc=fc, ec="#0b2545", lw=0.8, alpha=alpha))


def corner_set(ax):
    draw(ax, KP, S_CORNER, 0, fc="#6e7b5a")


def note(ax, txt, col="#222"):
    ax.text(0.03, 0.97, txt, transform=ax.transAxes, va="top", fontsize=11, color=col, bbox=dict(fc="white", ec="#bbb", alpha=0.9))


res = {}
fig = plt.figure(figsize=(10.8, 27.0), dpi=100)
fig.text(0.04, 0.985, "Gate corner: what it is, and 3 other ways", fontsize=25, fontweight="bold", color=UNSC, va="top")
fig.text(0.04, 0.968, "Looking through the gate. Grey = Tortoise (dotted: 0.87 m to this side, its full play).\n"
         "Dashed gold = edge of the 16.01 m opening. Triangle = the hex corner. Real models.", fontsize=13, va="top")
rows = [0.770, 0.580, 0.390, 0.200]; H = 0.135; W = 0.43


def row(i, lab, sub, star=False):
    y = rows[i] + H + 0.012
    fig.text(0.04, y + 0.02, ("★ " if star else "") + lab, fontsize=18, fontweight="bold", color=UNSC if star else "#222")
    fig.text(0.04, y + 0.004, sub, fontsize=12, va="bottom", color="#333")


# row 0: the approved column (stand-in numbers) and its other state
row(0, "Today's pick 1B: the other state", "No turret built = today's corner (small kit turret, wall end), no column. Column only once built.")
ax = fig.add_axes([0.05, rows[0], W, H]); base_axes(ax, "Empty (no turret built)", True); corner_set(ax)
note(ax, "today's corner set stays:\nkit turret 0.82 m, 3.2 m tall")
ax = fig.add_axes([0.53, rows[0], W, H]); base_axes(ax, "Built: 7 m column (stand-in)", False)
ax.add_patch(Rectangle((S_CORNER - 0.9, 0), 1.8, 7.0, fc="#6e7b5a", ec="#0b2545", lw=0.8)); draw(ax, CP, S_CORNER, 7.0)
g7 = clash(CP, S_CORNER, 7.0); res["column_7m_gap_m"] = round(g7, 3)
g7c = min([(S_CORNER - w) - tw for (y0, y1, w) in CP for tw in [max([t[2] for t in TP if t[1] > 7 + y0 and t[0] < 7 + y1] or [-99])] if tw > -99])
res["column_7m_gap_centred_m"] = round(g7c, 3)
note(ax, f"CTR-01 base hits the Tortoise:\n{-g7:.2f} m overlap (centred {-g7c:.2f} m)", RED)

# A: gate tower, turret on top above the Tortoise
yA = 9.5
row(1, "A. Gate tower, turret on top", "A boxy tower beside the opening; CTR-01 on top at 9.5 m, just above the Tortoise (9.3 m min).")
ax = fig.add_axes([0.05, rows[1], W, H]); base_axes(ax, "Empty", True); corner_set(ax)
note(ax, "same as today\n(tower comes with the turret)")
ax = fig.add_axes([0.53, rows[1], W, H]); base_axes(ax, "Built", True)
ax.add_patch(Rectangle((S_CORNER - 0.9, 0), 0.9 + 2.2, yA, fc="#6e7b5a", ec="#0b2545", lw=1))
for k in range(4): ax.add_patch(Rectangle((S_CORNER - 0.9, 1.6 + k * 2.0), 3.1, 0.12, fc="#4b5640", ec="none"))
draw(ax, CP, S_CORNER, yA)
gA = clash(CP, S_CORNER, yA); res["tower_9p5_gap_m"] = round(gA, 3)
yMin = None
for yb in np.arange(7.0, 12.0, 0.05):
    if clash(CP, S_CORNER, yb) >= 0.25: yMin = round(float(yb), 2); break
res["lowest_turret_base_for_0p25_clear_m"] = yMin
note(ax, f"tower face 0.9 m from corner\nturret sits above the Tortoise's\nwide deck; top of gun ~14 m", UNSC)

# B: retracting
row(2, "B. Retracting turret", "Stows in a pit under a flush hatch; rises to fire. Raised, it sits in the gate lane.")
ax = fig.add_axes([0.05, rows[2], W, H]); base_axes(ax, "Empty / stowed", True)
ax.add_patch(Rectangle((S_CORNER - 2.75, -0.05), 5.5, 0.12, fc="#4b5640", ec="#0b2545"))
note(ax, "flush hatch, r 2.75 m\nneeds a ~5 m pit in the ground")
ax = fig.add_axes([0.53, rows[2], W, H]); base_axes(ax, "Built, raised to fire", False); draw(ax, CP, S_CORNER, 0.0)
gB = clash(CP, S_CORNER, 0.0); res["retract_raised_gap_m"] = round(gB, 3)
note(ax, f"blocks the gate: {-gB:.2f} m into the\nTortoise's path; a wreck stuck up\nwould close the gate", RED)

# C: compact only
row(3, "C. Small turrets only at gates", "Gate corners take the kit turret or MG nest on the ground. CTR-01s go on the corners 18 m either side.", star=True)
ax = fig.add_axes([0.05, rows[3], W, H]); base_axes(ax, "Empty", True); corner_set(ax)
note(ax, "same as today")
ax = fig.add_axes([0.53, rows[3], W, H]); base_axes(ax, "Built (live kit turret)", True); draw(ax, KP, S_CORNER, 0.0)
gC = (S_CORNER - max(w for _, _, w in KP)) - HALF_OPEN; res["kit_turret_to_opening_m"] = round(gC, 3)
note(ax, f"{gC:.2f} m outside the opening\nlow, no Tortoise contact", UNSC)

# rules table
ax = fig.add_axes([0.04, 0.02, 0.92, 0.15]); ax.axis("off")
hdr = ["", "Opening\nclear", "Socket\nenvelope", "Collision\n= drawn", "Wreck\nstate", "New art"]
cells = [["1B column 7 m", "no", "yes", "yes", "yes", "column"],
         ["A tower 9.5 m", "yes", "yes", "yes", "yes", "tower"],
         ["B retracting", "no", "yes", "yes", "no*", "pit+lift"],
         ["★ C small only", "yes", "yes", "yes", "yes**", "wreck only"]]
t = ax.table(cellText=cells, colLabels=hdr, loc="upper center", cellLoc="center", colWidths=[0.26, 0.14, 0.15, 0.15, 0.13, 0.17])
t.auto_set_font_size(False); t.set_fontsize(13); t.scale(1, 2.2)
for (i, j), c in t.get_celld().items():
    if i == 0: c.set_facecolor("#d8e8dc"); c.set_text_props(fontweight="bold")
    txt = c.get_text().get_text()
    if txt.startswith("no"): c.set_facecolor("#f5d5d0")
    if i == 4: c.set_text_props(fontweight="bold")
fig.text(0.05, 0.085, "* a raised wreck would sit in the gate.  ** kit turret and MG nest need a small wreck model.\n"
        "★ C: no gate turret can sit low without hitting the Tortoise; C keeps gates low and clean,\nand the CTR-01s 18 m away still cover every gate.",
        fontsize=12, va="top")
fig.savefig(OUT + "/CS1_GATE_ALTS_sheet.png", dpi=100, bbox_inches=matplotlib.transforms.Bbox([[0, 1.9], [10.8, 27.0]])); plt.close(fig)
json.dump(res, open(OUT + "/CS1_GATE_ALTS_numbers.json", "w"), indent=1)
print(json.dumps(res, indent=1))
