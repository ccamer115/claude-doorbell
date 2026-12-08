# Interior-corner (3 buildings meet) ground arc at CTR-01 muzzle height: every ordered triple of the six 1-hex building models,
# each at its locked yaw and centred in its own hex around a test vertex at the origin (nothing else in the world). GUESS-free
# geometry, but the layout itself has no shared corners yet, so this is a what-if.  Usage: python3 -I interior_arc.py <src> <out.json>
import sys, json, math, itertools, numpy as np
sys.argv += []
from shapely.geometry import LineString, Point
from shapely.strtree import STRtree
import importlib.util
spec = importlib.util.spec_from_file_location("ca", __file__.replace("interior_arc.py", "corner_audit_lib.py"))
SRC, OUT = sys.argv[1], sys.argv[2]
L = json.load(open(SRC + "/data/v66/desert/anvil_layout.json"))
C = json.load(open(SRC + "/data/v66/desert/anvil_collision_art.json"))["pieces"]
def rot_y(deg):
    a = math.radians(deg); c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
from shapely.geometry import MultiPoint
def boxes(glb, origin, rotdeg):
    B = rot_y(rotdeg); out = []
    for row in C[glb]:
        if "p" in row:
            W = (B @ np.array(row["p"], float).reshape(-1, 3).T).T + origin
        else:
            x = row["x"]; lb = np.array([[x[0], x[3], x[6]], [x[1], x[4], x[7]], [x[2], x[5], x[8]]])
            c = np.array(row["c"], float); h = np.array(row["s"], float) / 2; R = B @ lb; cc = origin + B @ c
            W = np.array([cc + R @ (h * np.array([a, b, d])) for a in (-1, 1) for b in (-1, 1) for d in (-1, 1)])
        out.append((MultiPoint([tuple(p) for p in W[:, [0, 2]]]).convex_hull, W[:, 1].min(), W[:, 1].max()))
    return out
ONE = [b for b in L["buildings"] if b["footprint_hexes"] == 1]
MY = 3.94
res = []
for trip in itertools.product(range(len(ONE)), repeat=3):
    obst = []; dmin = 1e9
    for k, ang in zip(trip, (0, 120, 240)):
        bd = ONE[k]
        cx, cz = 18 * math.cos(math.radians(ang)), 18 * math.sin(math.radians(ang))
        # model offset inside its hex (ring pose) is 0 for every 1-hex model
        for poly, y0, y1 in boxes(bd["source_glb"].split("/")[-1], np.array([cx, 0, cz]), bd["godot_rotation_y_deg"]):
            if y0 <= MY <= y1: obst.append(poly)
            if y0 < 6.0 and y1 > 0.05: dmin = min(dmin, poly.distance(Point(0, 0)))
    tree = STRtree(obst); clear = 0
    for a in range(0, 360, 2):
        d = (math.cos(math.radians(a)), math.sin(math.radians(a)))
        ray = LineString([(d[0] * 2, d[1] * 2), (d[0] * 150, d[1] * 150)])
        clear += 0 if any(obst[i].intersects(ray) for i in tree.query(ray)) else 2
    res.append(dict(models=[ONE[k]["id"] for k in trip], arc_deg=clear, bld_min_m=round(dmin, 3)))
arcs = sorted(r["arc_deg"] for r in res)
print("triples", len(res), "arc min", arcs[0], "median", arcs[len(arcs)//2], "max", arcs[-1], "bld_min", min(r["bld_min_m"] for r in res))
print("worst", min(res, key=lambda r: r["arc_deg"]), "best", max(res, key=lambda r: r["arc_deg"]))
json.dump(res, open(OUT, "w"), indent=0)
