"""EDGECAPS_V68 walls: the laptop's wall-set dump (built on the BASE desert, desertrim_v67 off) re-posed onto the RIM v4 ground the way the game
places it with desertrim_v67 on, plus the Rim ground itself as the game builds it. Fiction (a video game).
  walline.gd: a vertex node stands at (x, ground(x, z), z); an edge's owner = Transform3D(RimParkV67.wall_tilt(...)) at its middle:
  Rim off  [Basis(UP, -deg), (ga + gb + gm) / 3]     (what the dump has)
  Rim on   [Basis(axis, atan2(gb - ga, len)) * Basis(UP, -deg), (ga + gb) / 2], axis = run x UP   (fps/v67/desertrim/rimpark.gd wall_tilt)
  Every body under an owner moves with it: new = T_rim * T_base^-1 * body_xf. Ground = HeightMapShape3D on the 2 m node grid (scale 2, heights / 2),
  terrain_collide.gd's way, from the Rim bake data/v67/desertrim/height_2m.r16 (sha 57fd7601...). ground(x, z) = terrain.gd height_at (same triangles).
usage: python3 -I walls_rim.py <laptop dump json> <rim height_2m.r16> <out json>"""
import json, sys, math
import numpy as np
src, h16, out = sys.argv[1:4]
D = json.load(open(src))
n, step, half = 6001, 2.0, 6000.0
H = np.memmap(h16, dtype="<u2", mode="r", shape=(n, n))
node = lambda c, r: -50.0 + 0.005 * float(H[r, c])
def height_at(x, z):
    gx, gz = (x + half) / step, (z + half) / step
    c, r = min(int(math.floor(gx)), n - 2), min(int(math.floor(gz)), n - 2)
    u, v = gx - c, gz - r
    h00, h10, h01, h11 = node(c, r), node(c + 1, r), node(c, r + 1), node(c + 1, r + 1)
    if u + v <= 1.0: return h00 + u * (h10 - h00) + v * (h01 - h00)
    return h11 + (1.0 - u) * (h01 - h11) + (1.0 - v) * (h10 - h11)
def M(a):
    m = np.eye(4); m[:3, :3] = np.array(a[:9], float).reshape(3, 3).T; m[:3, 3] = a[9:12]; return m
def A(m): return list(m[:3, :3].T.flatten()) + list(m[:3, 3])
def rot(axis, ang):   # Godot Basis(axis, angle)
    x, y, z = axis / np.linalg.norm(axis); c, s = math.cos(ang), math.sin(ang); C = 1 - c
    return np.array([[c + x*x*C, x*y*C - z*s, x*z*C + y*s], [y*x*C + z*s, c + y*y*C, y*z*C - x*s], [z*x*C - y*s, z*y*C + x*s, c + z*z*C]])
cfg_start = (-284.0, 304.0); degs = [0, 60, 0, 300]
V = [np.array(cfg_start)]
for d in degs: V.append(V[-1] + 18.0 * np.array([math.cos(math.radians(d)), math.sin(math.radians(d))]))
owner_T = {}
for s in D["shapes"]:
    p = s["node"].split("/")
    if len(p) > 3 and p[2] == "WallLineV66": owner_T.setdefault(p[3], M(s["body_xf"]))
delta = {}; report = []
for k, Tb in owner_T.items():
    i = int(k[-1])
    if k.startswith("Vertex"):
        v = V[i]; assert abs(Tb[0, 3] - v[0]) < 1e-3 and abs(Tb[2, 3] - v[1]) < 1e-3
        Tr = Tb.copy(); Tr[1, 3] = height_at(v[0], v[1])
        report.append("%s base y %.3f -> rim y %.3f" % (k, Tb[1, 3], Tr[1, 3]))
    else:
        a, b = V[i], V[i + 1]; mid = (a + b) / 2; run = b - a; L = np.linalg.norm(run)
        deg = math.degrees(math.atan2(run[1], run[0])); base = rot(np.array([0, 1.0, 0]), -math.radians(deg))
        assert np.allclose(base, Tb[:3, :3], atol=1e-4), (k, base, Tb[:3, :3])
        ga, gb = height_at(*a), height_at(*b)
        flat = np.array([run[0], 0, run[1]]) / L; axis = np.cross(flat, [0, 1.0, 0])
        ang = math.atan2(gb - ga, L)
        Tr = np.eye(4); Tr[:3, :3] = rot(axis, ang) @ base; Tr[:3, 3] = [mid[0], (ga + gb) / 2, mid[1]]
        report.append("%s base y %.3f (flat) -> rim y %.3f, pitched %.2f deg (ends %.3f .. %.3f)" % (k, Tb[1, 3], Tr[1, 3], math.degrees(ang), ga, gb))
    delta[k] = Tr @ np.linalg.inv(Tb)
for s in D["shapes"]:
    p = s["node"].split("/")
    s["body_xf"] = A(delta[p[3]] @ M(s["body_xf"]))
x0, x1, z0, z1 = -300, -200, 280, 340
W, Dd = (x1 - x0) // 2 + 1, (z1 - z0) // 2 + 1
rows = [[round(node((x0 + 2 * i + 6000) // 2, (z0 + 2 * j + 6000) // 2) / 2.0, 5) for i in range(W)] for j in range(Dd)]
D["shapes"].append({"body_rid": 1, "shape_i": 0, "node": "/root/RimGroundHM2", "layer": 1, "mask": 0, "mode": 0, "type": "heightmap", "hm_rows": rows,
    "hm_x0": 0, "hm_z0": 0, "hm_width": W, "hm_depth": Dd, "body_xf": [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0], "shape_xf": [2, 0, 0, 0, 2, 0, 0, 0, 2, (x0 + x1) / 2, 0, (z0 + z1) / 2]})
D["ground_note"] = "RIM v4 re-pose (walls_rim.py): " + "; ".join(report)
D["tag"] = D["tag"] + " RIM v4 re-posed"
json.dump(D, open(out, "w"))
print("\n".join(report))
