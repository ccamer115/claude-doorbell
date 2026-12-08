# CORNER-SOCKET audit (Claude2, 8 Dec 2026). Reads the V68 fold copy's anvil_layout.json + anvil_collision_art.json (the approved art's own
# collision boxes, one per art box) and the CTR-01 hulls (CTR01_FORT_b). For every wall-ring vertex (102) it measures, in the layout frame
# (x east, z south, y up from grade):
#   kit_in_R      : kit pieces (the "corner set") with any box inside the socket disc R_SOCKET of the vertex
#   bld_min_m     : horizontal distance from the vertex to the nearest building-model box overlapping y 0..H_KEEP (all 10 buildings)
#   ctr_gap_m     : CTR-01 centred on the vertex, rest yaw = outward bisector, corner set + wall/walk RETURN and TIP boxes removed:
#                   least plan gap from the pedestal slabs to any remaining box in an overlapping height band (<0 = overlap, area)
#   gate          : the vertex ends a gate edge -> intrusion of the pedestal into the gate's clear opening (m along the edge)
#   arc_deg       : clear firing arc at CTR-01 muzzle height (3.94 m): rays every 2 deg, 150 m, against every other box at that height
# Usage: python3 -I corner_audit.py <src_root> <hulls.json> <out.json> [--red-rot]
import sys, json, math
import numpy as np
from shapely.geometry import MultiPoint, Point, LineString, Polygon
from shapely.strtree import STRtree

SRC, HULLS, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
RED_ROT = "--red-rot" in sys.argv          # red control: every building turned 15 deg off its pose -> the setback check must FAIL
R_SOCKET = 3.25                            # proposed socket disc radius (CTR-01 envelope 2.97 + 0.25, rounded)
H_KEEP = 6.0
MUZZLE_Y = 3.94
ARC_STEP = 2
ARC_RANGE = 150.0
EDGE = 18.0

L = json.load(open(SRC + "/data/v66/desert/anvil_layout.json"))
C = json.load(open(SRC + "/data/v66/desert/anvil_collision_art.json"))["pieces"]
H = json.load(open(HULLS))
SLABS = [np.array(h).reshape(-1, 3) for h in H["intact_pedestal"]]


def rot_y(deg):
    a = math.radians(deg); c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def piece_boxes(glb, origin, rotdeg, hs=1.0):
    B = rot_y(rotdeg) @ np.diag([1, hs, 1])
    out = []
    for row in C.get(glb, []):
        if "p" in row:
            P = np.array(row["p"], float).reshape(-1, 3)
            W = (B @ P.T).T + origin
        else:
            x = row["x"]; lb = np.array([[x[0], x[3], x[6]], [x[1], x[4], x[7]], [x[2], x[5], x[8]]])
            c = np.array(row["c"], float); h = np.array(row["s"], float) / 2
            R = B @ lb; cc = origin + B @ c
            W = np.array([cc + R @ (h * np.array([sx, sy, sz])) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)])
        out.append(dict(name=row.get("n", "?"), poly=MultiPoint([tuple(p) for p in W[:, [0, 2]]]).convex_hull,
                        y0=float(W[:, 1].min()), y1=float(W[:, 1].max())))
    return out


# ---- world boxes ----
BOX = []
for w in L["walls"]:
    o = np.array([w["pos"]["x"], 0.0, w["pos"]["z"]])
    for b in piece_boxes(w["glb"].split("/")[-1], o, w["godot_rotation_y_deg"], float(w.get("height_scale", 1) or 1)):
        b.update(src="kit", ring=w["ring"], part=w["part_id"], kind=w["kind"]); BOX.append(b)
for bd in L["buildings"]:
    o = np.array([bd["pos"]["x"], 0.0, bd["pos"]["z"]])
    rot = bd["godot_rotation_y_deg"] + (15.0 if RED_ROT else 0.0)
    for b in piece_boxes(bd["source_glb"].split("/")[-1], o, rot):
        b.update(src="bld", ring=bd["id"], part=bd["id"], kind="building"); BOX.append(b)


def hex_centre(q, r):
    return np.array([27.0 * q, 31.177 * (r + q / 2.0)])


def hex_poly(c):
    return Polygon([(c[0] + 18 * math.cos(math.radians(a)), c[1] + 18 * math.sin(math.radians(a))) for a in range(0, 360, 60)])


# ---- self-check 1: building setback reproduces the layout's measured setback_collision_m ----
setback = {}
for bd in L["buildings"]:
    fp = None
    for q, r in bd["cells_axial"]:
        p = hex_poly(hex_centre(q, r)).buffer(0.002, join_style=2); fp = p if fp is None else fp.union(p)
    bnd = fp.exterior
    bb = [b for b in BOX if b["src"] == "bld" and b["ring"] == bd["id"] and b["y1"] > 0.05]
    outside = sum(1 for b in bb if not fp.buffer(1e-6).contains(b["poly"]))
    d = min(bnd.distance(b["poly"]) if fp.contains(b["poly"]) else 0.0 for b in bb)
    setback[bd["id"]] = dict(measured=round(d, 3), layout=bd["setback_collision_m"], outside=outside, fp=fp)

# ---- vertices ----
gates = {}
for g in L["gates"]:
    gates.setdefault(g["ring"], []).append(g)


def sectors_inside(v, bd):
    cells = [tuple(c) for c in bd["cells_axial"]]
    centres = {tuple(np.round(hex_centre(q, r), 2)): (q, r) for q, r in cells}
    inside = []
    for a in range(0, 360, 60):
        c = np.array([v["x"] + 18 * math.cos(math.radians(a)), v["z"] + 18 * math.sin(math.radians(a))])
        for k in centres:
            if abs(k[0] - c[0]) < 0.05 and abs(k[1] - c[1]) < 0.05:
                inside.append(a)
    return sorted(set(inside))


def ctr_world(vx, vz, yaw):
    R = rot_y(yaw); org = np.array([vx, 0.0, vz]); out = []
    for P in SLABS:
        W = (R @ P.T).T + org
        out.append((MultiPoint([tuple(p) for p in W[:, [0, 2]]]).convex_hull, float(W[:, 1].min()), float(W[:, 1].max())))
    return out


BLD = {b["id"]: b for b in L["buildings"]}
res = []
for v in L["vertices"]:
    vx, vz = v["x"], v["z"]; P0 = Point(vx, vz)
    ring = v["ring"]; bd = BLD[ring]
    ins = sectors_inside(v, bd)
    # outward = away from the inside hex centres
    s = np.zeros(2)
    for a in ins:
        s += [math.cos(math.radians(a)), math.sin(math.radians(a))]
    o = -s / (np.linalg.norm(s) or 1)
    yaw = math.degrees(math.atan2(o[0], o[1]))
    near = [b for b in BOX if b["poly"].distance(P0) < 12]
    # corner set = kit pieces of this ring whose box comes within R_SOCKET (any height) + RETURN/TIP sub-boxes of the incident edges
    kit_in = sorted({b["kind"] for b in near if b["src"] == "kit" and b["poly"].distance(P0) < R_SOCKET})
    removed = lambda b: b["src"] == "kit" and (b["part"].startswith(v["id"] + "_") or
                                               (b["poly"].distance(P0) < R_SOCKET and ("RETURN" in b["name"] or "TIP" in b["name"] or "landing" in b["kind"])))
    keep = [b for b in near if not removed(b)]
    still_in = sorted({b["part"] + ":" + b["name"] for b in keep if b["src"] == "kit" and b["poly"].distance(P0) < R_SOCKET and b["y0"] < H_KEEP})
    bld = [b for b in BOX if b["src"] == "bld" and b["y0"] < H_KEEP and b["y1"] > 0.05]
    bld_min = min(b["poly"].distance(P0) for b in bld)
    bld_own = min(b["poly"].distance(P0) for b in bld if b["ring"] == ring)
    # CTR-01 gap vs what stays
    gap = (1e9, "")
    for poly, y0, y1 in ctr_world(vx, vz, yaw):
        for b in keep:
            if b["y1"] <= y0 + 1e-3 or b["y0"] >= y1 - 1e-3:
                continue
            g = -poly.intersection(b["poly"]).area if poly.intersects(b["poly"]) else poly.distance(b["poly"])
            if g < gap[0]:
                gap = (g, b["part"] + ":" + b["name"])
    # gate intrusion: the clear opening is the edge segment between the guides; pedestal reach along that edge beyond the guide
    gate_info = None
    for g in gates.get(ring, []):
        gx, gz = g["pos"]["x"], g["pos"]["z"]
        if abs(math.hypot(gx - vx, gz - vz) - 9.0) < 0.05:
            half = g["clear_opening_m"] / 2
            d = np.array([gx - vx, gz - vz]) / 9.0
            n = np.array([-d[1], d[0]])
            lane = Polygon([tuple(np.array([gx, gz]) + d * sa * half + n * sb * 6.0) for sa, sb in [(-1, -1), (1, -1), (1, 1), (-1, 1)]])
            reach = 0.0
            for poly, y0, y1 in ctr_world(vx, vz, yaw):
                if poly.intersects(lane):
                    pts = np.array(poly.intersection(lane).exterior.coords) if poly.intersection(lane).geom_type == "Polygon" else np.zeros((1, 2))
                    reach = max(reach, float(((pts - [vx, vz]) @ d).max() - (9.0 - half)))
            gate_info = dict(opening=g["clear_opening_m"], ctr_intrusion_m=round(reach, 3), elephant_margin_m=round((g["clear_opening_m"] - 14.27) / 2, 3))
    # clear arc at muzzle height (rays from the vertex; own pedestal ignored; removed corner set ignored)
    obst = [b["poly"] for b in BOX if b["y0"] <= MUZZLE_Y <= b["y1"] and not removed(b)]
    tree = STRtree(obst)
    clear = []
    for a in range(0, 360, ARC_STEP):
        d = (math.cos(math.radians(a)), math.sin(math.radians(a)))
        st = (vx + d[0] * 2.0, vz + d[1] * 2.0)       # start past the barrel pivot circle
        ray = LineString([st, (vx + d[0] * ARC_RANGE, vz + d[1] * ARC_RANGE)])
        hit = any(obst[i].intersects(ray) for i in tree.query(ray))
        clear.append(0 if hit else 1)
    res.append(dict(ring=ring, vid=v["id"], x=vx, z=vz, object=v["object"], inside_sectors=len(ins) // 1, corner="convex" if len(ins) == 1 else ("reflex" if len(ins) == 2 else "?"),
                    rest_yaw=round(yaw, 1), kit_in_R=kit_in, still_in_R_after_cut=still_in, bld_min_m=round(bld_min, 3), bld_own_m=round(bld_own, 3),
                    ctr_gap_m=round(gap[0], 3), ctr_nearest=gap[1], gate=gate_info, arc_deg=sum(clear) * ARC_STEP, arc_bits="".join(map(str, clear))))

json.dump(dict(R_SOCKET=R_SOCKET, H_KEEP=H_KEEP, MUZZLE_Y=MUZZLE_Y, red_rot=RED_ROT,
               setback={k: {kk: vv for kk, vv in d.items() if kk != "fp"} for k, d in setback.items()}, vertices=res), open(OUT, "w"), indent=1)
bad = [k for k, d in setback.items() if abs(d["measured"] - d["layout"]) > 0.06 or d["outside"]]
print("SETBACK CHECK", "FAIL" if bad else "PASS", bad)
for k, d in setback.items():
    print(f"  {k:16s} measured {d['measured']:.3f} layout {d['layout']:.3f} outside {d['outside']}")
print("vertices", len(res))
