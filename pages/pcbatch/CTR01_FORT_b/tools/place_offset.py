# CTR01-FORT placement: for each vertex, the outward offset d (along the corner's outward bisector) at which the CTR-01 pedestal hulls clear every
# Firebase Command kit collision box by >= GAP (no clipping into walls, sockets, the corner post, walkways or landings). Plan-view distance per
# overlapping height band (kit boxes and pedestal slabs are near-vertical prisms). Also prints the d = 0 (Astra's vertex-centred) overlaps.
import sys, json, math, numpy as np
sys.path.insert(0, sys.argv[1] + "/tools")
from kitboxes import load, boxes, corners, rot_y
from shapely.geometry import MultiPoint
src, hulls_path = sys.argv[2], sys.argv[3]
GAP = float(sys.argv[4]) if len(sys.argv) > 4 else 0.05
L, C = load(src)
H = json.load(open(hulls_path))
SLABS = [np.array(h).reshape(-1, 3) for h in H["intact_pedestal"]]
def vtx(vid):
    return [v for v in L["vertices"] if v["ring"] == "firebase_command" and v["id"] == vid][0]
def outward(v):
    s = np.zeros(2)
    for b in v["incident"].keys():
        a = math.radians(float(b)); s += [math.cos(a), math.sin(a)]
    o = -s / np.linalg.norm(s)
    return o, math.degrees(math.atan2(o[0], o[1]))   # godot yaw: local +Z -> (sin, cos) = outward
def ped_world(v, d, yaw):
    o, _ = outward(v); R = rot_y(yaw)
    org = np.array([v["x"] + o[0] * d, 0.0, v["z"] + o[1] * d])
    out = []
    for P in SLABS:
        W = (R @ P.T).T + org
        out.append((MultiPoint([tuple(p) for p in W[:, [0, 2]]]).convex_hull, W[:, 1].min(), W[:, 1].max()))
    return out
def kit(v):
    out = []
    for b in boxes(L, C, near=(v["x"], v["z"]), r=16):
        c = corners(b)
        out.append((b["part"], b["box"], MultiPoint([tuple(p) for p in c[:, [0, 2]]]).convex_hull, c[:, 1].min(), c[:, 1].max()))
    return out
def gap(v, d, yaw, K):
    worst = (1e9, None)
    for poly, y0, y1 in ped_world(v, d, yaw):
        for part, bn, kp, ky0, ky1 in K:
            if ky1 <= y0 + 1e-3 or ky0 >= y1 - 1e-3:
                continue
            g = poly.distance(kp) if not poly.intersects(kp) else -poly.intersection(kp).area
            if g < worst[0]:
                worst = (g, part + ":" + bn)
    return worst
res = {}
for vid in sys.argv[5].split(",") if len(sys.argv) > 5 else ["v0", "v16"]:
    v = vtx(vid); o, yaw = outward(v); K = kit(v)
    hits0 = sorted({k[0] for k in K for poly, y0, y1 in ped_world(v, 0.0, yaw) if poly.intersects(k[2]) and not (k[4] <= y0 or k[3] >= y1)})
    lo, hi = 0.0, 8.0
    for _ in range(40):
        mid = (lo + hi) / 2
        if gap(v, mid, yaw, K)[0] >= GAP: hi = mid
        else: lo = mid
    d = math.ceil(hi * 20) / 20.0
    g = gap(v, d, yaw, K)
    res[vid] = {"vertex_xz": [v["x"], v["z"]], "outward": [round(o[0], 4), round(o[1], 4)], "yaw_deg": round(yaw, 3), "parts_hit_at_d0": hits0,
                "offset_m": d, "gap_at_offset_m": round(g[0], 3), "nearest": g[1], "origin_xz": [round(v["x"] + o[0] * d, 3), round(v["z"] + o[1] * d, 3)]}
print(json.dumps(res, indent=1))
