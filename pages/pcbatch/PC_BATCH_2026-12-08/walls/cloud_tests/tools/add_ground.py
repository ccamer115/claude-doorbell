"""EDGECAPS_V68: a laptop dump with no terrain (walls) gets a stand-in ground: the least-squares plane through its bodies' origins (each piece
stands on Terrain.height_at at its origin), as two big triangles (concave, layer 1) in a body of its own, solid from above.
(A flat 2-triangle plate still gave 1 borderline walk-in of 18; the game builds ground as 2 m HeightMapShape3D tiles: use walls_labs.py hm2 or the laptop dump with --ground=tiles.) Fiction (a video game).
   python3 -I add_ground.py <dump in> <dump out> [half=80]"""
import json, sys
import numpy as np
D = json.load(open(sys.argv[1])); half = 80.0
for a in sys.argv[3:]:
    if a.startswith("half="): half = float(a[5:])
O = np.array(sorted({tuple(s["body_xf"][9:12]) for s in D["shapes"]}))
A = np.c_[O[:, 0], O[:, 2], np.ones(len(O))]
k, *_ = np.linalg.lstsq(A, O[:, 1], rcond=None)
res = O[:, 1] - A @ k
cx, cz = O[:, 0].mean(), O[:, 2].mean()
y = lambda x, z: float(k[0] * x + k[1] * z + k[2])
P = [(cx - half, cz - half), (cx + half, cz - half), (cx + half, cz + half), (cx - half, cz + half)]
V = [[x, y(x, z), z] for x, z in P]
# Godot's solid side is OPPOSITE (b-a)x(c-a) (tests/v68/edgecaps/winding.gd). Until 8 Dec ~08:25Z this was wound V0,V2,V1 = solid from BELOW:
# bodies above had no ground (the walls' 11/18 false "locks"). Now solid from above. Prefer walls_labs.py hm2 (the game's 2 m height map).
faces = [*V[0], *V[1], *V[2], *V[0], *V[2], *V[3]]
D["shapes"].append({"body_rid": 1, "shape_i": 0, "node": "/root/StandInGround", "layer": 1, "mask": 0, "mode": 0, "type": "concave", "backface": False,
                    "body_xf": [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0], "shape_xf": [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0], "faces": faces})
D["ground_note"] = "stand-in plane through %d body origins: slope x %.4f z %.4f, residuals %.3f..%.3f m" % (len(O), k[0], k[1], res.min(), res.max())
json.dump(D, open(sys.argv[2], "w"))
print(D["ground_note"])
