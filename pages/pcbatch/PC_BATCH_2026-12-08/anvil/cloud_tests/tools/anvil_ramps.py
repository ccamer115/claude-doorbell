"""EDGECAPS_V68 Anvil stair ramps: the Anvil's art collision builds each stair as one box per tread (Command 0.20 m risers, the crew treads
0.116, the reactor steps 0.14) and the player has no step-up (climbs 0.10 m at most), so no flight can be walked up. Each flight gets one
walk-only ramp (layer 512, as r7's step ramps: bodies stand on it, shots pass) on the nosing line + 5 mm: it starts on the floor in front of the
first tread and ends on the top tread, no wider than the narrowest tread, 0.12 m thick, inside the treads' own boxes. In the building body's frame,
for fps/v68/edgecaps/edgecaps.gd. Fiction (a video game).
   python3 -I anvil_ramps.py <anvil_collision_art.json> <anvil_layout.json> <res path of the art json> <out caps json> [skip=<flight,...>]"""
import json, sys, re, math, hashlib
import numpy as np
art, lay, res, outp = sys.argv[1:5]
skip = set()
for a in sys.argv[5:]:
    if a.startswith("skip="): skip = set(a[5:].split(","))
C = json.load(open(art))["pieces"]; L = json.load(open(lay))
EPS, THICK = 0.005, 0.12
def basis(r): return np.array(r["x"], float).reshape(3, 3).T
def top(r): return float(np.array(r["c"])[1] + abs(basis(r)[1]) @ (np.array(r["s"], float) / 2))
def ext(r, u): return float(abs(u @ basis(r)) @ (np.array(r["s"], float) / 2))
caps, report = [], []
for b in L["buildings"]:
    g = b["source_glb"].split("/")[-1]
    groups = {}
    for r in C.get(g, []):
        if "x" not in r: continue
        groups.setdefault(re.sub(r"_\d+$", "", r.get("n", "")), []).append(r)
    for key, gs in groups.items():
        if len(gs) < 2 or key in skip: continue
        gs = sorted(gs, key=top); tops = np.array([top(r) for r in gs]); cs = np.array([r["c"] for r in gs], float)
        rises = np.diff(tops); runs = np.hypot(*(np.diff(cs, axis=0)[:, [0, 2]].T))
        if not (np.all((rises >= 0.04) & (rises <= 0.36)) and np.all((runs >= 0.15) & (runs <= 0.9))): continue
        d = cs[-1] - cs[0]; d[1] = 0; d /= np.linalg.norm(d)
        p = np.array([d[2], 0, -d[0]])
        m = float(rises.mean() / runs.mean())
        sf = np.array([c @ d - ext(r, d) for c, r in zip(cs, gs)])           # front (nosing) of each tread along d
        bline = float(np.max(tops - m * sf)) + EPS                            # line y = m s + bline, on or above every nosing
        floor_y = float(tops[0] - rises.mean())
        s0 = (floor_y - bline) / m; s1 = (tops[-1] - bline) / m
        lo = max(c @ p - ext(r, p) for c, r in zip(cs, gs)); hi = min(c @ p + ext(r, p) for c, r in zip(cs, gs))
        # a ramp only where a floor (a box top within 3 cm of floor_y) lies under its foot: no ramp may start in the air (NO INVISIBLE WALLS)
        foot = d * (s0 + sf[0]) / 2 + p * (lo + hi) / 2
        def under(q):
            B = basis(q); hh = np.array(q["s"], float) / 2; loc = B.T @ (foot - np.array(q["c"], float))
            return abs(loc[0]) <= hh[0] and abs(loc[2]) <= hh[2] and abs(top(q) - floor_y) < 0.03 and q not in gs
        if not any(under(q) for q in C.get(g, []) if "x" in q) and abs(floor_y) > 0.03:
            report.append("%s %s: NO RAMP, no floor under the foot of the flight at %.2f m (it is reached from the top only)" % (b["id"], key, floor_y)); continue
        pts = []
        for s in (s0, s1):
            y = m * s + bline
            for q in (lo, hi):
                base = d * s + p * q
                pts.append([base[0], y, base[2]]); pts.append([base[0], (floor_y if s == s0 else y) - THICK, base[2]])
        if any(c.get("name") == "ramp " + key and c.get("piece") == g for c in caps): continue
        caps.append({"piece": g, "kind": "convex", "layer": 512, "name": "ramp " + key,
                     "points": [round(float(v), 4) for pt in pts for v in pt]})
        report.append("%s %s: %d treads, rise %.3f run %.3f (%.1f deg), %.2f -> %.2f m, ramp %.2f m long %.2f m wide, max hover over a tread %.3f m"
                      % (b["id"], key, len(gs), rises.mean(), runs.mean(), math.degrees(math.atan(m)), floor_y, tops[-1], (s1 - s0) * math.sqrt(1 + m * m), hi - lo,
                         float(np.max(m * (sf + runs.mean()) + bline - tops))))
sha = hashlib.sha256(open(art, "rb").read()).hexdigest()
json.dump({"key": "anvil_v68", "job": "EDGECAPS_V68 Anvil (Claude2, 8 Dec 2026)", "stamp": {res: sha}, "caps": caps}, open(outp, "w"), indent=0)
print("\n".join(report)); print(len(caps), "ramps; stamp", res, sha[:12])
