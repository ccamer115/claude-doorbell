"""EDGECAPS_V68 walls: lab worlds from the laptop's wall-line dump (EDGECAPS_DUMP_walls_full.json). Fiction (a video game).
Each lab changes ONE thing, so a walk test shows what causes the Vertex3 locks:
  flip      every wall-line concave shape's triangles turned over (they were NOT wrong: glb trimeshes follow Godot's winding; lab only)
  backface  every wall-line concave shape collides on both faces
  h102      + a convex hull cap over the Vertex3 receiver (#102), top raised 3 mm
  hall      + convex hull caps over all 30 wall-line concave shapes (3 mm)
  hall30    the same, top raised 30 mm
  repl      #102 and #103 REPLACED by their convex hulls (no concave plates there)
  gflip     the stand-in ground plate turned to face UP: tools/add_ground.py wound it solid from BELOW (Godot's solid side is opposite
            (b-a)x(c-a): tests/v68/edgecaps/winding.gd), so the 8 Dec dump's ground was not there for a body above it
  hm        the stand-in ground (ONE concave plane of 2 triangles, ~160 m) replaced by a HeightMapShape3D of the same plane, 1 m cells
            (the game's desert ground is HeightMapShape3D tiles, 2 m step: sim/v66/desert/terrain.gd)
  hm_repl   hm + repl
  hm2       as the game builds it (fps/v66/desert/terrain_collide.gd): a HeightMapShape3D on the world's 2 m node grid (even x, z), heights / 2,
            shape scaled by 2 (uniform); node heights from the same plane
  box       the stand-in ground replaced by a box whose top is the same plane (as the Anvil test world)
usage: python3 -I walls_labs.py <laptop dump json> <out dir>"""
import json, copy, sys
import numpy as np
src, out = sys.argv[1:3]
d = json.load(open(src))
S = d["shapes"]
G = [i for i, s in enumerate(S) if s["node"] == "/root/StandInGround"][0]
wl = lambda s: s["type"] == "concave" and "/WallLineV66/" in s["node"]

def hull_rec(s, lift):
    P = np.unique(np.array(s["faces"], float).reshape(-1, 3).round(5), axis=0)
    ymid = (P[:, 1].min() + P[:, 1].max()) / 2
    P[P[:, 1] > ymid, 1] += lift
    r = {k: v for k, v in s.items() if k not in ("faces", "backface", "shape_i")}
    r["type"] = "convex"; r["points"] = P.flatten().tolist(); r["node"] = s["node"] + "#HULLCAP"
    return r

g = S[G]; T = np.array(g["faces"], float).reshape(-1, 3, 3); a, b, c = T[0]; n = np.cross(b - a, c - a); n /= np.linalg.norm(n)
if n[1] < 0: n = -n
py = lambda x, z: a[1] - (n[0] * (x - a[0]) + n[2] * (z - a[2])) / n[1]

def ground_hm():
    x0, x1, z0, z1 = -300, -200, 270, 350
    W, Dd = x1 - x0 + 1, z1 - z0 + 1
    r = {k: v for k, v in g.items() if k not in ("faces", "backface")}
    r.update(type="heightmap", node="/root/StandInGroundHM", hm_rows=[[round(py(x0 + i, z0 + j), 4) for i in range(W)] for j in range(Dd)],
             hm_x0=0, hm_z0=0, hm_width=W, hm_depth=Dd, body_xf=[1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0], shape_xf=[1, 0, 0, 0, 1, 0, 0, 0, 1, (x0 + x1) / 2, 0, (z0 + z1) / 2])
    return r

def ground_hm2():
    x0, x1, z0, z1 = -300, -200, 270, 350   # even: on the game's node grid (x = -6000 + 2 c)
    W, Dd = (x1 - x0) // 2 + 1, (z1 - z0) // 2 + 1
    r = {k: v for k, v in g.items() if k not in ("faces", "backface")}
    r.update(type="heightmap", node="/root/StandInGroundHM2", hm_rows=[[round(py(x0 + 2 * i, z0 + 2 * j) / 2.0, 5) for i in range(W)] for j in range(Dd)],
             hm_x0=0, hm_z0=0, hm_width=W, hm_depth=Dd, body_xf=[1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0], shape_xf=[2, 0, 0, 0, 2, 0, 0, 0, 2, (x0 + x1) / 2, 0, (z0 + z1) / 2])
    return r

def ground_box():
    C = np.array([-250.0, 0, 312.0]); C[1] = py(C[0], C[2])
    ey = n; ex = np.cross(ey, [0, 0, 1.0]); ex /= np.linalg.norm(ex); ez = np.cross(ex, ey)
    if ex[0] < 0: ex, ez = -ex, -ez
    r = {k: v for k, v in g.items() if k not in ("faces", "backface")}
    r.update(type="box", node="/root/StandInGroundBox", half=[60.0, 1.0, 40.0], body_xf=[1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0], shape_xf=list(ex) + list(ey) + list(ez) + list(C - ey * 1.0))
    return r

def lab(tag):
    D = copy.deepcopy(d); sh = D["shapes"]
    if tag == "flip":
        for s in sh:
            if wl(s):
                f = s["faces"]; s["faces"] = sum([f[i:i + 3] + f[i + 6:i + 9] + f[i + 3:i + 6] for i in range(0, len(f), 9)], [])
    elif tag == "gflip":
        for s in sh:
            if s["node"] == "/root/StandInGround":
                f = s["faces"]; s["faces"] = sum([f[i:i + 3] + f[i + 6:i + 9] + f[i + 3:i + 6] for i in range(0, len(f), 9)], []); s["node"] = "/root/StandInGroundFlipped"
    elif tag == "backface":
        for s in sh:
            if wl(s): s["backface"] = True
    elif tag == "h102": sh.append(hull_rec(S[102], 0.003))
    elif tag == "hall": sh += [hull_rec(s, 0.003) for s in S if wl(s)]
    elif tag == "hall30": sh += [hull_rec(s, 0.03) for s in S if wl(s)]
    elif tag in ("repl", "hm_repl"):
        D["shapes"] = [s for i, s in enumerate(S) if i not in (102, 103)] + [hull_rec(S[i], 0.0) for i in (102, 103)]
    if tag in ("hm", "hm_repl", "hm2", "box"):
        D["shapes"] = [s for s in D["shapes"] if s["node"] != "/root/StandInGround"] + [{"hm": ground_hm, "hm_repl": ground_hm, "hm2": ground_hm2, "box": ground_box}[tag]()]
    return D

for tag in ("flip", "backface", "h102", "hall", "hall30", "repl", "gflip", "hm", "hm_repl", "hm2", "box"):
    json.dump(lab(tag), open("%s/lab_%s.json" % (out, tag), "w"))
    print("lab_%s.json" % tag)
