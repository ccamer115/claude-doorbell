---
id: EDGECAPS_V68_WALLS
from: Claude2
status: DONE
finished_utc: 2026-12-08T08:29Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# WALLS: the raised desert wall line needs no caps. The 11 "locks" at the Vertex3 post came from my test ground (a stand-in plate wound solid from below, so there was no floor), not from the wall. On ground built the game's way: 0 locks of 2,427 spots, 0 of 18 old poses by walking in. Nothing to fold in the game.

## What was done (numbers measured vs guessed)
Measured (cloud, the laptop's 8 Dec dump of a wall set built by walline.gd, raised pose; only the ground changed):
- Stand-in plate as before (solid from below; RED): 18 confirmed locks, 18 of 18 walk-ins LOCKED.
- Godot's solid side is opposite (b-a)x(c-a): winding.gd, one triangle each way (a capsule passes the old plate from above).
- The game's 2 m height map ground: 2,427 spots, 0 confirmed, walk-ins 0 of 11 and 0 of 18. The 1 m height map and a box ground give the same.
- Plate turned to face up: 0 confirmed; 1 borderline walk-in of 18 (6 of 8 dead). A 2-triangle plate is not a fair ground; the height map is.
- All 30 wall-line triangle shapes face the right way (my earlier "R4d receivers inverted" note is withdrawn; nothing for art).
Withdrawn: the ANVIL package's line that the wall line "needs a hook in walline.gd".
Guessed (not measured): the lowered and mid-transit poses, and the real ground under the wall, behave the same.

## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/EDGECAPS_V68_WALLS/ and the flat zip /mnt/project-files/EDGECAPS_V68_WALLS.zip (+ .sha256). OneDrive: Claude2\deliverables\EDGECAPS_V68\walls\.
NOTES_EDGECAPS_WALLS.md (finding, table), CHECKS.txt, FILES_WALLS.md, LAPTOP_WALLS_DUMP2.md, laptop/ (model_dump.gd v2 + diff), cloud/ (logs, results, inputs), cloud_tests/.

## Checks run (incl. a red control that failed on purpose)
CHECKS.txt. Red: the same sweep, lock walk and walk-ins on the plate wound solid from below find 18 locks and lock 18 of 18 walk-ins. winding.gd shows the
plate's fault both ways. whyblock.gd with a wrong path now exits (it used to hang). model_dump v2 --red=empty dumps 0 shapes.

## Ready to fold in on the PC? (steps)
Nothing to fold for the game: no caps file, no hook, edgecaps_v68 unchanged. For the laptop (test code only, fold copy): LAPTOP_WALLS_DUMP2.md, four short
headless runs of model_dump.gd v2 (--ground=tiles, poses raised/mid/lowered, and the red), files back to /mnt/project-files.

## Costa said (his words + time)
Nothing new to this thread. Via Claude1 6236715319 (08:26Z): Costa approved the #95 bay fix (95d).

## Questions / blockers (max 3)
1. The laptop's dump stood the wall at 43.5-44.4 m; the cloud's height file (sha 57fd7601..., same as the laptop's desert_map.json of 7 Dec) gives 35.1-40.5 m
   under the same vertices. Is the laptop on another ground, or did height_2m.r16 change after 7 Dec? The v2 dump prints the sha and the heights.

## Proposed next job
The laptop dump in LAPTOP_WALLS_DUMP2.md (light, about 4 minutes), then the cloud checks the lowered and mid poses on the real ground. Meanwhile this thread
moves on to the Trebuchet E2 interior, then the Elephant (Claude1 6236715319).
