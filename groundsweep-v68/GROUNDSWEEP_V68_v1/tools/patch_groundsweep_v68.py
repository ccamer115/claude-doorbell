#!/usr/bin/env python3
"""GROUNDSWEEP_V68 patcher (rockfit_v68 + shipcoll_v68): three hooks in fps/v66/desert/desert_game_node.gd. Idempotent; LF or CRLF.
Usage: python -I patch_groundsweep_v68.py <source root> [--check]. Fiction: a video game."""
import sys, os
root = sys.argv[1]; check = "--check" in sys.argv
p = os.path.join(root, "fps", "v66", "desert", "desert_game_node.gd")
s = open(p, encoding="utf-8", newline="").read()
crlf = "\r\n" in s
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
if "# V68 ROCKFIT" in s and "# V68 SHIPCOLL" in s:
    print("GROUNDSWEEP-PATCH: already applied"); sys.exit(0)
for name, a, b in HOOKS:
    if crlf:
        a = a.replace("\n", "\r\n"); b = b.replace("\n", "\r\n")
    n = s.count(a)
    if n != 1:
        print("GROUNDSWEEP-PATCH: FAIL anchor %s count %d" % (name, n)); sys.exit(1)
    s = s.replace(a, b)
if check:
    print("GROUNDSWEEP-PATCH: CHECK PASS (3 anchors found once)"); sys.exit(0)
open(p, "w", encoding="utf-8", newline="").write(s)
print("GROUNDSWEEP-PATCH: PASS")
