# EDGECAPS_V68 WALLS: the desert wall line (walline.gd), raised pose

Fiction: a video game. Cloud only (Godot 4.7.2 headless, --fixed-fps 60). Input: the laptop's dump of a small wall set built by the game's own
`fps/v66/desert/walline.gd` (3 titanium walls, a post, the turret corner, a post, the R4 gate; 108 shapes; `/mnt/project-files/EDGECAPS_DUMP_walls_full.json`,
8 Dec 03:04Z). Every check below uses that dump with only the ground changed.

## Result
**The raised wall line needs no caps.** On ground built the way the game builds it (2 m HeightMapShape3D tiles, `fps/v66/desert/terrain_collide.gd`),
the sweep finds 0 locked spots out of 2,427, and walking into the 18 earlier "lock" poses locks 0 of 18. Nothing changes in the game: no caps file,
no hook in walline.gd, the switch `edgecaps_v68` is untouched.

**The earlier 11 (and 18) locks were my test's fault, not the wall's.** The dump has no ground, so the cloud added a stand-in plate (two big triangles
through the 7 body origins, `cloud_tests/tools/add_ground.py`). I wound that plate the wrong way for Godot: it was solid only from BELOW. A capsule
above it fell straight through, so near the wall the only floor was the thin receiver and cap plates at the posts, and bodies standing on those at
Vertex3 locked. `cloud_tests/tests/v68/edgecaps/winding.gd` shows it: a face wound V0,V2,V1 (its cross product points up) lets a capsule pass from
above and blocks it from below; V0,V1,V2 does the opposite. Godot's solid side is opposite to (b-a)x(c-a).

So two things I wrote earlier are wrong and are withdrawn:
- the ANVIL package (05:58Z) said the wall line has "11 walk-in locks at a Vertex3 box corner" that "need a hook in walline.gd": they do not;
- my working note that the R4d receiver and cap collision meshes are wound inside out: they are not. All 30 wall-line triangle shapes follow
  Godot's glb import winding (the same test as above). Nothing for Astra/art.

## Numbers (measured, cloud)
The same dump, the same tests; only the ground differs. Sweep = `edge_sweep.gd` prefree=2 lips=0, standing 1.9 m and crouched 1.15 m (r 0.35);
confirmed = `lockwalk.gd` (6+ of 8 directions dead, head clear); walk-in = `whyblock.gd` (walks in from up to 8 directions; LOCKED = 6+ of 8 dead where it stops).

| ground | spots | marked | confirmed | its own poses locked by a walk-in | the 11 first poses | the 18 poses |
|---|---|---|---|---|---|---|
| plate solid from below (the 8 Dec runs; RED) | 320 | 19 | 18 | 18 of 18 | 11 of 11 | 18 of 18 |
| same, first sweep (prefree=1, lips on) | 181 | 11 | 11 | 11 of 11 | 11 of 11 | - |
| plate turned to face up | 2,427 | 6 | 0 | - | 1 of 11 | 1 of 18 (6 of 8 dead, one direction) |
| height map, 1 m cells | 2,427 | 9 | 0 | - | 0 of 11 | 0 of 18 |
| **height map, the game's 2 m grid** | **2,427** | **7** | **0** | - | **0 of 11** | **0 of 18** |
| box (as the Anvil tests) | 2,427 | 6 | 0 | - | 0 of 11 | 0 of 18 |

The wrong plate also explains the spot count: with no ground from above, bodies at grade never stood, so only 320 spots on the pieces counted.
Even the correctly turned two-triangle plate gives one borderline walk-in (6 of 8 dead) that no height map or box gives, so the game-built 2 m
height map (`walls_labs.py hm2`) is the ground to test on.

Cap experiments on the wrong plate (all still 11 of 11 locked, VOID because the ground was missing): receivers turned over, both faces solid, a hull cap
over #102 (3 mm), hull caps over all 30 triangle shapes (3 mm and 30 mm), #102/#103 replaced by hulls. Kept as lab logs only (cloud/logs/app_walls_*.log).

## Not checked yet (guessed: likely the same, not measured)
1. **The real ground under the wall.** The 8 Dec dump stood the wall on the laptop's ground at 43.5-44.4 m (a plane through the 7 origins fits within
   1.5 cm). The cloud's copy of the desert height file (sha 57fd7601..., the same sha as the laptop's desert_map.json of 7 Dec) gives 35.1-40.5 m under
   the same vertices. So either the laptop runs other ground there, or its height file changed after 7 Dec. The cloud cannot rebuild that ground.
2. **The lowered and mid-transit poses** (the Elephant crossing). The dump has only the raised pose.

Both need one more laptop dump. `laptop/tests/v68/edgecaps/model_dump.gd` (v2, test code only) adds `--ground=tiles` (the game's own ground tiles under
the set, through terrain_collide.gd) and `--pose=raised|mid|lowered`, and prints the height file sha and the ground under every vertex. Steps:
LAPTOP_WALLS_DUMP2.md. Dry run in a cloud stub (no wall glbs there, so 0 pieces): the ground tiles dump and match the height file node for node
(max difference 0.0000 m); `--red=empty --ground=tiles` dumps 0 shapes.

## Tool fixes in this package
- `add_ground.py` now winds the plate solid from above (and says to prefer the height map).
- `whyblock.gd` stopped on a wrong dump path instead of hanging (it hung 5 minutes once; red: cloud/logs/red_whyblock_badpath.log).
- `walls_labs.py` rebuilds every lab world from the dump byte for byte (checked for all 11 labs).
