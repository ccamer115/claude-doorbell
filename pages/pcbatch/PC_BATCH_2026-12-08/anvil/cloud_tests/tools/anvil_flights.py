"""EDGECAPS_V68 Anvil: find stair flights in the Anvil art collision (rows of one name stem whose tops climb by a steady rise and step
along a steady run) and place them in the world (anvil_layout.json buildings, flat ground y 0). Fiction (a video game).
   python3 -I anvil_flights.py <anvil_collision_art.json> <anvil_layout.json> <out.json>"""
import json, sys, re, math
import numpy as np
C = json.load(open(sys.argv[1]))["pieces"]; L = json.load(open(sys.argv[2]))
def basis(r): return np.array(r["x"], float).reshape(3, 3).T
def top(r):
    B = basis(r); h = np.array(r["s"], float) / 2
    return float(np.array(r["c"])[1] + abs(B[1]) @ h)
out = []
for b in L["buildings"]:
    g = b["source_glb"].split("/")[-1]; rows = [r for r in C.get(g, []) if "x" in r]
    stems = {}
    for r in rows:
        stem = re.sub(r"[_]?-?\d+(\.\d+)?$", "", r.get("n", ""))
        stems.setdefault(stem, []).append(r)
    yaw = math.radians(float(b["godot_rotation_y_deg"]))
    Ry = np.array([[math.cos(yaw), 0, math.sin(yaw)], [0, 1, 0], [-math.sin(yaw), 0, math.cos(yaw)]])
    org = np.array([b["pos"]["x"], 0.0, b["pos"]["z"]])
    # split a stem into chains: sort by top; consecutive tops rise 0.05-0.35 and centres step 0.15-0.8 m level
    for stem, rs in stems.items():
        if len(rs) < 2: continue
        # group by the flight's line: keys the parts of the name before the last index (COL_STAIR_0_07 -> COL_STAIR_0)
        groups = {}
        for r in rs:
            key = re.sub(r"_\d+$", "", r.get("n", ""))
            groups.setdefault(key, []).append(r)
        for key, gs in groups.items():
            if len(gs) < 2: continue
            gs = sorted(gs, key=top)
            tops = [top(r) for r in gs]; cs = [np.array(r["c"], float) for r in gs]
            rises = np.diff(tops); runs = [float(np.hypot(*(cs[i + 1] - cs[i])[[0, 2]])) for i in range(len(gs) - 1)]
            if not all(0.04 <= x <= 0.36 for x in rises) or not all(0.15 <= x <= 0.9 for x in runs): continue
            d = (cs[-1] - cs[0]); d[1] = 0; d /= np.linalg.norm(d)
            a = cs[0] - d * (np.mean(runs) / 2 + 0.9); a[1] = tops[0] - float(np.mean(rises)) + 0.05
            e = cs[-1] + d * 0.1; e[1] = tops[-1]   # on the top tread (a flight may end at a landing edge)
            W = lambda p: (Ry @ p + org).round(3).tolist()
            out.append({"building": b["id"], "glb": g, "flight": key, "n": len(gs), "rise": round(float(np.mean(rises)), 3),
                        "run": round(float(np.mean(runs)), 3), "slope_deg": round(math.degrees(math.atan2(np.mean(rises), np.mean(runs))), 1),
                        "bottom": W(a), "top": W(e), "top_y": round(tops[-1], 3), "low_y": round(tops[0] - float(np.mean(rises)), 3)})
json.dump({"flights": out}, open(sys.argv[3], "w"), indent=1)
for f in out: print(f["building"], f["flight"], f["n"], "rise", f["rise"], "run", f["run"], f["slope_deg"], "deg", f["low_y"], "->", f["top_y"])
print(len(out), "flights")
