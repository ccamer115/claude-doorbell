"""EDGECAPS_V68 Anvil caps file: stair ramps (anvil_ramps.py output) + rounded upright box edges where a walk confirmed a lock (lockwalk.gd).
Each confirmed lock's edge is found in its art box's own frame (a vertical edge = a corner sx, sz of the box), and gets an upright cylinder of
radius r on that edge, the box's full height, in the PIECE's frame, so the loader puts it on every copy of that piece (fps/v68/edgecaps/edgecaps.gd
piece caps). Fiction (a video game).
   python3 -I anvil_caps.py <art json> <res path of art json> <ramps json> <out json> r=<m> [lock=<dump json>:<edges json>:<lockwalk json>]... [shift=<m>]
shift: RED/CONTROL only, every edge cap moved that far along +x (the cap's shape kept, its place wrong)."""
import json, sys, hashlib
import numpy as np
art, res, rampsp, outp = sys.argv[1:5]
r, shift, locks, THIN, ALLENDS, POLE, PSKIP = 0.03, 0.0, [], 0.10, [], 0.20, set()
for a in sys.argv[5:]:
    k, v = a.split("=", 1)
    if k == "r": r = float(v)
    elif k == "shift": shift = float(v)
    elif k == "lock": locks.append(v.split(":"))
    elif k == "thin": THIN = float(v)
    elif k == "pole": POLE = float(v)
    elif k == "probeskip": PSKIP.update(v.split(","))
    elif k == "allends": ALLENDS.extend(x.split(":") for x in v.split(","))
C = json.load(open(art))["pieces"]
def X(a):
    B = np.array(a[:9], float).reshape(3, 3).T; return B, np.array(a[9:12], float)
caps = [c for c in json.load(open(rampsp))["caps"]]
seen = {}
for dp, ep, wp in locks:
    D = json.load(open(dp))["shapes"]; E = json.load(open(ep))["edges"]; W = json.load(open(wp))["spots"]
    for l in W:
        if not l["confirmed"]: continue
        e = E[int(l["edge"])]; rec = D[e["s"]]
        glb, row = rec["node"].rsplit("/", 1)[1].split("#", 1)
        Bb, ob = X(rec["body_xf"]); Bs, os_ = X(rec["shape_xf"])
        M = Bb @ Bs; o = Bb @ os_ + ob
        mid = (np.array(e["a"]) + np.array(e["b"])) / 2
        loc = np.linalg.solve(M, mid - o); h = np.array(rec["half"])
        if abs(abs(loc[0]) - h[0]) > 0.01 or abs(abs(loc[2]) - h[2]) > 0.01 or abs(M[:, 1] @ [0, 1, 0]) < 0.99:
            print("SKIP not an upright box corner:", glb, row, loc.round(3), h); continue
        sx, sz = int(np.sign(loc[0])), int(np.sign(loc[2]))
        k = (glb, row, sx, sz)
        if k in seen: seen[k] += 1; continue
        seen[k] = 1
        # the lock pose in the piece's frame (for the in-game probe): the body's feet, from the art box's own frame back through the row transform
        feet_loc = np.linalg.solve(M, np.array(l["at"], float) - o)
        rr = [q for q in C[glb] if q.get("n") == row and "x" in q]
        if len(rr) != 1: print("SKIP row not unique:", glb, row, len(rr)); continue
        q = rr[0]; Bq = np.array(q["x"], float).reshape(3, 3).T; cq = np.array(q["c"], float); sq = np.array(q["s"], float)
        # a thin panel (<= THIN across) gets one end post round its whole end (GB3c rail ends: r = t/2 sqrt2 + 1 mm); else the corner is rounded (r)
        rr_, nm, loc_c = r, "edge %s %+d%+d" % (row, sx, sz), np.array([sx * sq[0] / 2, 0.0, sz * sq[2] / 2])
        if max(sq[0], sq[2]) <= POLE:   # a pole (both sides <= POLE): one round post round all of it
            rr_, nm, loc_c = float(np.hypot(sq[0], sq[2])) / 2 + 0.001, "pole %s" % row, np.array([0.0, 0.0, 0.0])
        elif sq[2] <= THIN and sq[2] < sq[0]:
            rr_, nm, loc_c = sq[2] / 2 * 2 ** 0.5 + 0.001, "end %s %+d" % (row, sx), np.array([sx * sq[0] / 2, 0.0, 0.0])
        elif sq[0] <= THIN and sq[0] < sq[2]:
            rr_, nm, loc_c = sq[0] / 2 * 2 ** 0.5 + 0.001, "end %s z%+d" % (row, sz), np.array([0.0, 0.0, sz * sq[2] / 2])
        if any(c.get("piece") == glb and c.get("name") == nm for c in caps): continue
        cen = cq + Bq @ loc_c + np.array([shift, 0, 0])
        xf = [*Bq[:, 0], *Bq[:, 1], *Bq[:, 2], *cen]
        feet = cq + Bq @ feet_loc
        caps.append({"piece": glb, "kind": "cylinder", "r": round(float(rr_), 4), "h": round(float(sq[1]), 4), "name": nm,
                     "probe": {"feet": [round(float(v), 4) for v in feet], "h": float(l["h"])},
                     "xf": [round(float(v), 5) for v in xf]})
# allends=<glb>:<row prefix>,...: an end post on BOTH ends of every thin upright panel of those rows (the GB3c rule: every rail end), not only
# where the sweep confirmed a lock (a lock there depends on contact order, so the ground's height under each copy can make or break it)
for glb, pref in ALLENDS:
    for q in C[glb]:
        if "x" not in q or not q.get("n", "").startswith(pref): continue
        Bq = np.array(q["x"], float).reshape(3, 3).T; cq = np.array(q["c"], float); sq = np.array(q["s"], float)
        if abs(Bq[1, 1]) < 0.99 or min(sq[0], sq[2]) > THIN: continue
        thin_x = sq[0] < sq[2]
        for e in (-1, 1):
            nm = ("end %s z%+d" if thin_x else "end %s %+d") % (q["n"], e)
            if any(c.get("piece") == glb and c.get("name") == nm for c in caps): continue
            loc_c = np.array([0.0, 0.0, e * sq[2] / 2]) if thin_x else np.array([e * sq[0] / 2, 0.0, 0.0])
            rr_ = (sq[0] if thin_x else sq[2]) / 2 * 2 ** 0.5 + 0.001
            cen = cq + Bq @ loc_c + np.array([shift, 0, 0])
            caps.append({"piece": glb, "kind": "cylinder", "r": round(float(rr_), 4), "h": round(float(sq[1]), 4), "name": nm,
                         "xf": [round(float(v), 5) for v in [*Bq[:, 0], *Bq[:, 1], *Bq[:, 2], *cen]]})
# probeskip=<row>,...: the in-game probe does not re-test these lock poses (a pose at the mouth of a pocket narrower than the body, where the only
# free way is back out; the cloud sweeps with the caps on find no lock there in either arm)
for c in caps:
    if "probe" in c and any(c["name"].split(" ")[1] == k for k in PSKIP):
        c["probe"]["skip"] = "pocket mouth: the body stands on the guidon plinth between the pole and the ops sill (0.62 m apart, under the body's 0.70 m); only back out is free, as the walls allow"
sha = hashlib.sha256(open(art, "rb").read()).hexdigest()
json.dump({"key": "anvil_v68", "job": "EDGECAPS_V68 Anvil (Claude2, 8 Dec 2026)" + (" RED shift %.1f m" % shift if shift else ""), "stamp": {res: sha}, "caps": caps}, open(outp, "w"), indent=0)
print(len(caps), "caps:", sum(1 for c in caps if c["kind"] == "convex"), "ramps,", sum(1 for c in caps if c["name"].startswith("edge")), "rounded corners r", r, ",", sum(1 for c in caps if c["name"].startswith("end")), "end posts on panels <=", THIN, ",", sum(1 for c in caps if c["name"].startswith("pole")), "round poles <=", POLE)
for k, v in seen.items(): print("  ", k, "x", v)
