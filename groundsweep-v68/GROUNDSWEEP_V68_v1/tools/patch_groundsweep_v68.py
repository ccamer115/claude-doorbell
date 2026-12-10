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
  '\tif solid_to > solid_from + 0.2 and cc68.is_empty():\n\t\t_col_box(ctx, Vector3(-w * 0.5 + 0.02, solid_from, -d * 0.5 + 0.02), Vector3(w * 0.5 - 0.02, solid_to, d * 0.5 - 0.02))\n'),
]
ok = run(p, HOOKS, ["# V68 ROCKFIT", "# V68 SHIPCOLL"]) and run(os.path.join(root, "fps", "v66", "desert", "cities.gd"), CITY, ["# V68 CITYCOLL"])
if not ok:
    sys.exit(1)
print("GROUNDSWEEP-PATCH: %s" % ("CHECK PASS (5 anchors found once)" if check else "PASS"))
