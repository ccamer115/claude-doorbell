"""EDGECAPS_V68 ANVIL_c (Claude1 ACK of ANVIL_b, review 6235924248): walk-ups at the corners where a firing step (deck top 0.38 m) meets a
walkway (0.76 m), so every walkway deck has a walking route from the ground. Fiction (a video game).
Reads the ANVIL_b caps json and a box-arm collider dump (anvil_dump.gd), writes the c caps json:
  - finds, for every firing-step place (the order of places["unsc_firing_step_R4.glb"], = the dump order of its deck box), which end (+x / -x)
    meets a walkway landing: a walkway-landing tread under the point (+-8.75, 0.72, -0.9) of the firing step's frame. The other ends meet a gate;
  - adds 2 piece caps on the firing step (one per end), each with "only": the place indices whose end meets a walkway (the loader skips the rest);
  - each is a convex wedge, layer 512 (walk-only, shots pass), INSIDE the firing step's drawn deck + landing (z -1.125 .. -0.255): its top edge
    lies on the corner's bisector line where the walkway landing begins (3 mm above 0.76, 2 cm in over the walkway landing), its foot on the
    deck (3 mm above 0.38) back along x, so the steepest slope (across the bisector) is `slope` deg; flat upright ends on the deck's open edge
    and at the wall line (no face out in open space);
  - adds res://data/v66/desert/anvil_layout.json to the stamp (the place indices come from it).
   python3 -I anvil_corners.py <b caps json> <box dump json> <layout json> <out json> [slope=26] [only=all (red: every end, gates too)]"""
import sys, json, math, hashlib
import numpy as np
src, dump, layout, outp = sys.argv[1:5]
opt = dict(a.split("=", 1) for a in sys.argv[5:])
C = json.load(open(src)); D = json.load(open(dump))["shapes"]
FS = "unsc_firing_step_R4.glb"
def xf(a):
    m = np.eye(4); m[:3, :3] = np.array(a[:9]).reshape(3, 3).T; m[:3, 3] = a[9:12]; return m
full = lambda s: xf(s["body_xf"]) @ xf(s["shape_xf"])
art = json.load(open("/home/user/w/gb_game/data/v66/desert/anvil_collision_art.json"))["pieces"]
ref = [b for b in art[FS] if b["n"] == "BOX_CORE_WALK_DECK"][0]
L = np.eye(4); L[:3, :3] = np.array(ref["x"]).reshape(3, 3).T; L[:3, 3] = ref["c"]
places = [full(s) @ np.linalg.inv(L) for s in D if s["node"].endswith(FS + "#BOX_CORE_WALK_DECK")]
treads = [(np.linalg.inv(full(s)), np.array(s["half"])) for s in D if "landing_walkway" in s["node"] and "TREAD" in s["node"] and s["type"] == "box"]
def has_w(P, sx):
    q = P @ np.array([sx * 8.75, 0.72, -0.9, 1.0])
    return any((np.abs((Mi @ q)[:3]) <= h + 1e-3).all() for Mi, h in treads)
only = {+1: [], -1: []}
for i, P in enumerate(places):
    for sx in (+1, -1):
        if has_w(P, sx) or opt.get("only") == "all": only[sx].append(i)
TOP, DECK, EDGE, WALL = 0.763, 0.383, -1.125, -0.255
t30 = math.tan(math.radians(30))
bis = lambda z: 9.0 - (0.147 + (-z - 0.255) * t30)   # +x end: the bisector (firing-step landing meets walkway landing), from the landing art boxes
sl = math.radians(float(opt.get("slope", "26")))
run = (TOP - DECK) / math.tan(sl) / math.cos(math.radians(30))   # along x; the steepest direction is across the bisector (30 deg off x)
caps = list(C["caps"])
for sx in (+1, -1):
    pts = []
    for z in (EDGE, WALL):
        xt = bis(z) + 0.02                       # 2 cm in over the walkway landing
        xb = bis(z) - 0.005                      # the bisector itself, under the top edge
        xf_ = bis(z) - run                       # the foot on the deck
        for x, y in ((xt, TOP), (xb, TOP), (xt, 0.30), (xf_, DECK), (xf_, 0.30)):
            pts += [sx * x, y, z]
    caps.append({"piece": FS, "kind": "convex", "layer": 512, "name": "corner walk-up %s end" % ("+x" if sx > 0 else "-x"),
                 "only": only[sx], "points": [round(v, 4) for v in pts],
                 "corner": {"end": sx, "top": 0.76, "deck": 0.38, "run_x": round(run, 3), "bisector_x_at_edge": round(sx * bis(EDGE), 3)}})
C["caps"] = caps
C["stamp"]["res://data/v66/desert/anvil_layout.json"] = hashlib.sha256(open(layout, "rb").read()).hexdigest()
C["job"] = "EDGECAPS_V68 Anvil c (Claude2, 8 Dec 2026): ANVIL_b + corner walk-ups (firing step 0.38 -> walkway landing 0.76) at %d + %d ends%s" % (len(only[1]), len(only[-1]), " (RED: every end)" if opt.get("only") == "all" else "")
json.dump(C, open(outp, "w"), indent=1)
print("firing steps %d; ends meeting a walkway: +x %d, -x %d (total %d); run along x %.3f m; caps %d" % (len(places), len(only[1]), len(only[-1]), len(only[1]) + len(only[-1]), run, len(caps)))
print("+x only", only[1]); print("-x only", only[-1])
