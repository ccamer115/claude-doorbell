"""EDGECAPS_V68 E2: builds data/v68/edgecaps/vulture_v68.json (read by edgecaps.gd walk_fix from fps/v66/craftw1/aboard.gd setup(); key = actor id
"vulture" + "_v68"; the Vulture is the Trebuchet E2). Boxes are taken from the REAL collision file (the laptop's fold copy) by piece name, so the loader
finds each piece by its box (1 mm) and refuses an entry whose box is not found exactly once. Fiction: a video game.
  walk_replace  ceiling_pit_cap_0 / _L_0 (the cockpit door's cap plates: one convex wrap each that filled the door's top corners) -> a header over
                the door (x 0..+-0.7, y 7.25..7.575) + the plate beside the door (x >= 0.7), both in the plate's own plane z -11.62 (tools/e2_doorfix.py)
  walk_add      posts: two upright posts r 0.04 on the +x console's front-left corners (t1_28 y 4.0..5.1 at (1.30, -11.03); t1_29 y 5.02..5.88 at (1.25, -10.92));
                block: the slot between the wedge (x 0.7) and the console (x 1.25) filled to the wedge's slope, z -10.85..-11.6 (tools/e2_wedgefix.py);
                both need t1_9 (the stair wedge), t1_28, t1_29;
                final (default, the delivered file): block + "walk_caps" (edgecaps.gd walk_caps, true CylinderShape3D r 0.04 centred on the edge):
                the wedge's top side edges (-x to the door, +x to the slot fill; needs t1_9), the console's 2 front-left corners (needs t1_28,
                t1_29), the cockpit door jamb's 4 inner upright edges (needs t1_19, t1_20)
usage: python3 -I e2_capfile.py <collision json> <doorfix caps json> <add pieces json> <out json> [posts|block|final]   (default final)"""
import json, sys, hashlib
col_p, door_p, posts_p, out_p = sys.argv[1:5]
kind = sys.argv[5] if len(sys.argv) > 5 else "final"
ADD = {"posts": ("e2_console_post", "beside the cockpit stair wedge (+x): the console's sharp corners locked a player dead at (1.05, 4.46, -10.67); two upright posts r 0.04 round them"),
       "final": ("e2_console_slot_fill", "beside the cockpit stair wedge (+x): a player locked dead at (1.05, 4.46, -10.67) between the wedge's side edge and the console; "
                 "the 0.55 m slot between them (narrower than the 0.70 m body: nobody can stand in it) is filled up to the wedge's own slope, z -10.85 to -11.6, flush with the console"),
       "block": ("e2_console_slot_fill", "beside the cockpit stair wedge (+x): a player locked dead at (1.05, 4.46, -10.67) between the wedge's side edge and the console; "
                 "the 0.55 m slot between them (narrower than the 0.70 m body: nobody can stand in it) is filled up to the wedge's own slope, z -10.85 to -11.6, flush with the console")}[kind]
raw = open(col_p, "rb").read()
C = json.loads(raw)
W, N = C["walk"], C["walk_names"]
def box(P): return [[round(min(p[k] for p in P), 6) for k in range(3)], [round(max(p[k] for p in P), 6) for k in range(3)]]
def by_name(n):
    assert N.count(n) == 1, n
    b = box(W[N.index(n)])
    hits = [i for i, P in enumerate(W) if all(abs(a - c) < 0.001 for u, v in zip(box(P), b) for a, c in zip(u, v))]
    assert len(hits) == 1, (n, hits)   # the loader's own rule: found exactly once by its box
    return b
door = json.load(open(door_p))["walk_replace"]
posts = json.load(open(posts_p))
r6 = lambda P: [[round(float(c), 6) for c in p] for p in P]
out = {
    "_doc": "EDGECAPS_V68 E2 (Trebuchet E2 = actor vulture): walk-floor fixes for fps/v66/craftw1/aboard.gd, applied by fps/v68/edgecaps/edgecaps.gd "
            "walk_fix('vulture_v68', col) when edgecaps_v68 is on. Craft frame (front -Z, ramp +Z), metres. Walk-only layer 512 like every walk piece: "
            "shots pass, nothing drawn changes. Built by tools/e2_capfile.py. Fiction: a video game.",
    "source": {"res://assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json": hashlib.sha256(raw).hexdigest()},
    "walk_replace": [{"name": n, "box": by_name(n), "pieces": [r6(P) for P in door[n]],
                      "why": "the cockpit door: its one convex wrap filled the door's top corners (a standing player could not pass; crouched could)"}
                     for n in ("ceiling_pit_cap_0", "ceiling_pit_cap_L_0")],
    "walk_add": [{"name": ADD[0], "needs": [by_name(n) for n in ("t1_9", "t1_28", "t1_29")], "pieces": [r6(P) for P in posts], "why": ADD[1]}],
}
if kind == "final":   # true cylinders on the sharp edges, through edgecaps.gd walk_caps (the 2nd hook line): CylinderShape3D r 0.04, centred on the edge
    import math
    def cyl(A, B, r=0.04):   # a cylinder cap from A to B: {"kind": "cylinder", "r", "h", "xf": basis x, y (= A->B), z columns, then the centre}
        d = [B[k] - A[k] for k in range(3)]; h = math.sqrt(sum(c * c for c in d)); y = [c / h for c in d]
        ref = [1.0, 0.0, 0.0] if abs(y[0]) < 0.9 else [0.0, 0.0, 1.0]
        x = [y[1] * ref[2] - y[2] * ref[1], y[2] * ref[0] - y[0] * ref[2], y[0] * ref[1] - y[1] * ref[0]]   # y x ref: a unit vector across y
        L = math.sqrt(sum(c * c for c in x)); x = [c / L for c in x]
        z = [x[1] * y[2] - x[2] * y[1], x[2] * y[0] - x[0] * y[2], x[0] * y[1] - x[1] * y[0]]
        C = [(A[k] + B[k]) / 2.0 for k in range(3)]
        return {"kind": "cylinder", "r": r, "h": round(h, 6), "xf": [round(v, 6) for v in x + y + z + C]}
    wy = lambda z: 4.0 + (min(max(-z, 9.143), 11.4) - 9.143) / (11.4 - 9.143) * 1.2   # t1_9's top: 4.0 at z -9.143 up to 5.2 at -11.4, flat to -11.6
    out["walk_caps"] = [
        {"name": "e2_wedge_edge", "needs": [by_name("t1_9")],
         "caps": [cyl([-0.7, 4.0, -9.143], [-0.7, 5.2, -11.4]), cyl([-0.7, 5.2, -11.4], [-0.7, 5.2, -11.6]), cyl([0.7, 4.0, -9.143], [0.7, round(wy(-10.85), 4), -10.85])],
         "why": "the cockpit stair wedge's sharp top side edges: a player walking along its side on the bay floor stopped dead where the edge is 0.35 m up "
                "(the capsule's sphere centre; (-1.05, 4.0, -9.8), 1 of 24 craft headings); -x edge to the door, +x edge up to the slot fill"},
        {"name": "e2_console_corner", "needs": [by_name(n) for n in ("t1_28", "t1_29")],
         "caps": [cyl([1.30, 4.0, -11.03], [1.30, 5.1, -11.03]), cyl([1.25, 5.02, -10.92], [1.25, 5.88, -10.92])],
         "why": "the console's front-left upright corner edges beside the slot fill: a crouched player pressed against them stopped dead (6 of 8) at 1 of 24 headings"},
        {"name": "e2_door_jamb", "needs": [by_name(n) for n in ("t1_19", "t1_20")],
         "caps": [cyl([sx * 0.7, 5.2, z], [sx * 0.7, 7.25, z]) for sx in (-1, 1) for z in (-11.6, -11.74)],
         "why": "the cockpit door jamb's sharp inner upright edges: a crouched player walking up the stairs straight at the +x jamb edge stopped dead (8 of 8); "
                "the opening stays 1.32 m wide (the body is 0.70 m)"}]
json.dump(out, open(out_p, "w"), indent=1)
print("walk_replace", [(r["name"], r["box"], len(r["pieces"])) for r in out["walk_replace"]])
print("walk_add", [(r["name"], r["needs"], len(r["pieces"])) for r in out["walk_add"]])
