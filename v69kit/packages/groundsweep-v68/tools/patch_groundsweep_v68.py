#!/usr/bin/env python3
"""GROUNDSWEEP_V68 patcher (rockfit_v68 + shipcoll_v68 + citycoll_v68): three hooks in fps/v66/desert/desert_game_node.gd, two in
fps/v66/desert/cities.gd. Idempotent per file; LF or CRLF.
Usage: python -I patch_groundsweep_v68.py <source root> [--check]. Fiction: a video game."""
import sys, os
root = sys.argv[1]; check = "--check" in sys.argv
p = os.path.join(root, "fps", "v66", "desert", "desert_game_node.gd")
HOOKS = [
 ("ROCKFIT",
  '\t\t\tb.rotation.y = float(r["yaw"])\n\t\t\tvar cs := CollisionShape3D.new()\n',
  '\t\t\tb.rotation.y = float(r["yaw"])\n'
  '\t\t\tvar rf68 = load("res://fps/v68/rockfit/rockfit.gd").shape_node(String(r["mesh"]))   # V68 ROCKFIT (rockfit_v68): the drawn rock\'s top, not one tall box (off: null)\n'
  '\t\t\tif rf68 != null:\n\t\t\t\tb.add_child(rf68)\n\t\t\t\trock_bodies[i] = b\n\t\t\t\tcontinue\n'
  '\t\t\tvar cs := CollisionShape3D.new()\n'),
 ("SHIPCOLL hide",
  '\t\tgame.exterior.bounds = AABB(Vector3(-8200, -800, -8200), Vector3(16400, 8000, 16400))   # the state guard\'s box: the whole desert and its sky\n',
  '\t\tgame.exterior.bounds = AABB(Vector3(-8200, -800, -8200), Vector3(16400, 8000, 16400))   # the state guard\'s box: the whole desert and its sky\n'
  '\tload("res://fps/v68/shipcoll/shipcoll.gd").sync(game)   # V68 SHIPCOLL (shipcoll_v68): the hangar\'s door bodies go down with it (off: nothing)\n'),
 ("SHIPCOLL tick",
  '\t\trock_t = 2.0\n\t\t_rock_bodies()\n',
  '\t\trock_t = 2.0\n\t\t_rock_bodies()\n'
  '\t\tload("res://fps/v68/shipcoll/shipcoll.gd").sync(game)   # V68 SHIPCOLL (shipcoll_v68): re-check every 2 s (off: nothing)\n'),
]
def run(path, hooks, marks):
    s = open(path, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    if all(m in s for m in marks):
        print("GROUNDSWEEP-PATCH: %s already applied" % os.path.basename(path)); return True
    for name, a, b in hooks:
        if crlf:
            a = a.replace("\n", "\r\n"); b = b.replace("\n", "\r\n")
        n = s.count(a)
        if n != 1:
            print("GROUNDSWEEP-PATCH: FAIL anchor %s count %d" % (name, n)); return False
        s = s.replace(a, b)
    if not check:
        open(path, "w", encoding="utf-8", newline="").write(s)
    return True

CITY = [
 ("CITYCOLL hole",
  '\t\t\t\tvar hz := rng.randf_range(inner_lo.z + 1.0, inner_hi.z - 1.0 - hd)\n',
  '\t\t\t\tvar hz := rng.randf_range(inner_lo.z + 1.0, inner_hi.z - 1.0 - hd)\n'
  '\t\t\t\tctx["hole68"] = [hx, hz, hw, hd, ys]   # V68 CITYCOLL: the broken slab\'s hole, recorded (no new random numbers)\n'),
 ("CITYCOLL solid",
  '\tif solid_to > solid_from + 0.2:\n\t\t_col_box(ctx, Vector3(-w * 0.5 + 0.02, solid_from, -d * 0.5 + 0.02), Vector3(w * 0.5 - 0.02, solid_to, d * 0.5 - 0.02))\n',
  '\tvar cc68: Array = load("res://fps/v68/citycoll/citycoll.gd").solid_boxes(ctx, w, d, solid_from, solid_to) if solid_to > solid_from + 0.2 else []   # V68 CITYCOLL (citycoll_v68): open under the broken slab\'s hole (off: [])\n'
  '\tfor bx68 in cc68:\n\t\t_col_box(ctx, bx68[0], bx68[1])\n'
  '\tif solid_to > solid_from + 0.2 and cc68.is_empty():\n\t\t_col_box(ctx, Vector3(-w * 0.5 + 0.02, solid_from, -d * 0.5 + 0.02), Vector3(w * 0.5 - 0.02, solid_to, d * 0.5 - 0.02))\n'
  '\tfor st68 in (load("res://fps/v68/citycoll/citycoll.gd").pit_steps(ctx, solid_to) if not cc68.is_empty() else []):   # V68 CITYCOLL v1.4: drawn stair out of the pit\n'
  '\t\tg.box(xr, st68[0], st68[1], tint, M_CONC, false)\n\t\t_col_box(ctx, st68[0], st68[1])\n'),
]
ANVIL = [
 ("TOWERCOLL overlay",
  '\t\tcoll = Loader.json("anvil_collision_j34merge.json" if OS.get_environment("REACH_ANVILCOLL_CONTROL") == "merged" else COLL_FILE)\n',
  '\t\tcoll = Loader.json("anvil_collision_j34merge.json" if OS.get_environment("REACH_ANVILCOLL_CONTROL") == "merged" else COLL_FILE)\n'
  '\t\tcoll = load("res://fps/v68/towercoll/towercoll.gd").overlay(coll)   # V68 TOWERCOLL (towercoll_v68): tower-top rows fitted to the art (off: as is)\n'),
 ("TOWERCOLL rows",
  '\t\tif r.has("p"):\n\t\t\tif sh == null:\n',
  '\t\tif r.has("drop"):   # V68 TOWERCOLL: no art inside the old box\n\t\t\tcontinue\n'
  '\t\tif r.has("t"):   # V68 TOWERCOLL: the art\'s own triangles (static concave, both faces)\n'
  '\t\t\tif sh == null:\n\t\t\t\tvar cp68 := ConcavePolygonShape3D.new()\n\t\t\t\tvar fv68 := PackedVector3Array()\n\t\t\t\tvar t68: Array = r["t"]\n'
  '\t\t\t\tfor k68 in range(0, t68.size(), 3):\n\t\t\t\t\tfv68.append(Vector3(float(t68[k68]), float(t68[k68 + 1]), float(t68[k68 + 2])))\n'
  '\t\t\t\tcp68.set_faces(fv68)\n\t\t\t\tcp68.backface_collision = true\n\t\t\t\tsh = cp68\n'
  '\t\telif r.has("p"):\n\t\t\tif sh == null:\n'),
]

GATE = [
 ("TOWERCOLL gate artbox",
  '\t\tfor r in _rows(String(b["source_glb"]).get_file()):\n\t\t\tn += 1\n',
  '\t\tvar tcr68: Dictionary = load("res://fps/v68/towercoll/towercoll.gd").replaced(String(b["source_glb"]).get_file())   # V68 TOWERCOLL: fitted rows are no box\n'
  '\t\tvar ri68 := -1\n'
  '\t\tfor r in _rows(String(b["source_glb"]).get_file()):\n\t\t\tri68 += 1\n\t\t\tif tcr68.has(str(ri68)):\n\t\t\t\tcontinue\n\t\t\tn += 1\n'),
]

V13_BOX = '\tif solid_to > solid_from + 0.2 and cc68.is_empty():\n\t\t_col_box(ctx, Vector3(-w * 0.5 + 0.02, solid_from, -d * 0.5 + 0.02), Vector3(w * 0.5 - 0.02, solid_to, d * 0.5 - 0.02))\n'
UP14 = [("CITYCOLL v1.3 -> v1.4 stair", V13_BOX, V13_BOX + CITY[1][2].split(V13_BOX)[1])]   # a tree patched at v1.3 gets only the stair lines
cp = os.path.join(root, "fps", "v66", "desert", "cities.gd")
cs = open(cp, encoding="utf-8", newline="").read()
city_hooks = UP14 if ("# V68 CITYCOLL" in cs and "CITYCOLL v1.4" not in cs) else CITY
ok = run(p, HOOKS, ["# V68 ROCKFIT", "# V68 SHIPCOLL"]) and run(cp, city_hooks, ["CITYCOLL v1.4"]) and run(os.path.join(root, "fps", "v66", "desert", "anvil_layout.gd"), ANVIL, ["# V68 TOWERCOLL"]) and run(os.path.join(root, "tests", "v66desert", "anvil_coll_gate.gd"), GATE, ["# V68 TOWERCOLL"])
if not ok:
    sys.exit(1)
print("GROUNDSWEEP-PATCH: %s" % ("CHECK PASS (5 anchors found once)" if check else "PASS"))
