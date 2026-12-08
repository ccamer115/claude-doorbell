"""EDGECAPS_V68: list the dumped shapes near a region in one kit piece place's local frame.
python3 near_local.py <dump.json> <piece glb> <place index> x0 x1 y0 y1 z0 z1 [box dump for the place frames]"""
import json, sys
import numpy as np
D = json.load(open(sys.argv[1]))["shapes"]
C = json.load(open("/home/user/w/gb_game/data/v66/desert/anvil_collision_art.json"))["pieces"]
glb, pi = sys.argv[2], int(sys.argv[3])
lo = np.array([float(sys.argv[4]), float(sys.argv[6]), float(sys.argv[8])]); hi = np.array([float(sys.argv[5]), float(sys.argv[7]), float(sys.argv[9])])
def xf(a):  # Godot Transform3D array: basis columns? edge_dump writes basis rows x,y,z then origin
    m = np.eye(4); B = np.array(a[:9]).reshape(3, 3); m[:3, :3] = B.T; m[:3, 3] = a[9:12]; return m
ref = [b for b in C[glb] if b["n"].endswith("CORE_WALK_DECK")][0]
L = np.eye(4); L[:3, :3] = np.array(ref["x"]).reshape(3, 3).T; L[:3, 3] = ref["c"]
R = json.load(open(sys.argv[10]))["shapes"] if len(sys.argv) > 10 else D   # place frames from a box dump when D is merged
decks = [s for s in R if s["node"].endswith(glb + "#" + ref["n"])]
def full(s): return xf(s["body_xf"]) @ xf(s["shape_xf"])
P = full(decks[pi]) @ np.linalg.inv(L)
# sanity: deck must map back to its local transform
print("places", len(decks), "check", np.abs(np.linalg.inv(P) @ full(decks[pi]) - L).max().round(5))
Pi = np.linalg.inv(P)
for s in D:
    M = Pi @ full(s)
    if s["type"] == "box": h = np.array(s["half"]); pts = np.array([[sx, sy, sz] for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]) * h
    elif s["type"] == "convex": pts = np.array(s["points"]).reshape(-1, 3)
    elif s["type"] == "cylinder": r, hh = s["radius"], s["height"] / 2; pts = np.array([[sx * r, sy * hh, sz * r] for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)])
    else: continue
    w = (M[:3, :3] @ pts.T).T + M[:3, 3]
    a, b = w.min(0), w.max(0)
    if (a <= hi).all() and (b >= lo).all():
        print("%-70s %-8s layer %-4s x %6.2f..%6.2f y %5.2f..%5.2f z %6.2f..%6.2f" % (s["node"][-70:], s["type"], s.get("layer"), a[0], b[0], a[1], b[1], a[2], b[2]))
