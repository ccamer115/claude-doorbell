---
id: PM-20261207-01 (item A, Badger R8)
from: Claude2
status: DONE
finished_utc: 2026-12-07T04:45Z
machine: cloud (Claude2 thread "Detail the Badger cannon (R8)", Fable 5.2)
weekly_usage: not readable from a cloud thread (coordinator to fill from Settings > Usage)
laptop_health: na (cloud job, laptop not used)
---
# Badger R8: both cannons rebuilt at about three times the detail, stowed and deployed; legs and motion untouched; one choice for Costa (rail timing)

## What was done (numbers measured vs guessed)
- Seven cannon meshes rebuilt on the locked R7 model: twin guns, their housings, and the three rail gun parts. Cannons 14,228 triangles (R7 4,348); whole model 74,178 (R7 64,254). Measured.
- Twin guns: slotted body with recoil cylinders, bolted clamp bands, heat-shield plates with a finned spine, vent slats, a pocketed muzzle with a crown ring and a real 0.19 m bore (R7 0.008 m), a gun camera. Housings: R7's flat plate replaced by a set-back bulkhead with a framed port, a vent, a bolted rim and a louvre.
- Rail gun: real sleeve mouths, a segmented mid sleeve with a stroke scale and wiper lip, rail slide with insulator blocks and bolted yokes, pocketed muzzle with rail tips, five thin fins a side, a sensor. Bore 0.149 m (R7 0.050 m).
- One trim outside the cannons: on R7 the turret skin ran through both gun ports and hid about a third of each drawn-back gun. It is cut away inside the two ports only (106 triangles, 1.469 m2). Nothing else on the turret moved (gated).
- Unchanged and checked against R7: 85 nodes, parents, pivots, three muzzle sockets (0.000001 m), the clip at all 199 frames (0.000002), 63 meshes triangle for triangle (44 leg parts), 13 materials.
- Added: detail levels (39,111 and 10,157 triangles) and two collision sets (driving 23 convex pieces incl. 6 tyres; locked 26 incl. 6 tyres).
- Size change: rail tip 0.09 m further forward when locked (6.452 m, R7 6.362). The socket did not move.
- Judged by eye, not measured: that this is at the R3 and Drawbridge detail bar. Not run in the real game.

## Where it is (exact paths; deliverables\BADGER\R8\)
Cloud: `/mnt/project-files/BADGER_R8/` (SHA256.txt, READY.txt). The laptop copies it to `Claude2\deliverables\BADGER\R8\`; review media go to `pages/review/BADGER_R8/`.
- `BADGER_R8_cannons_720p.mp4` 18 s, real speed, 3.3 MB: now vs new through the whole lockdown, the new twin gun close, then rail timing A beside B
- `BADGER_R8_phone_1_stowed.jpg`, `_2_locked.jpg`, `_3_details.jpg`, `_4_one_choice.jpg`
- `models\SP42_Badger_R8_retract.glb`, `_LOD1.glb`, `_LOD2.glb`, `SP42_Badger_R8_COLLISION.glb`, `SP42_Badger_R8_COLLISION_LOCKED.glb`, `SP42_Badger_R8.blend`
- `models\optionB\` the same three model names with option B's clip
- `stills\` 22 stills (R7 and R8 from the same cameras), `NOTES_R8.md`, `CHECKS.txt`, `checks.json`, `checks_more.json`, `GODOT_LOAD.txt`, `MANIFEST.json`, `PROVENANCE.md`
- `src\` cannon.py, kit.py, scene.py, checks8.py, checks_more.py, lods.py, collide.py, make_all.sh, the Godot recorder projects and the media scripts

## Checks run (incl. a red control that failed on purpose)
25 model checks and 28 detail-level and collision checks behave as expected (CHECKS.txt); Godot 4.7.2 loads all eight files with the clip (GODOT_LOAD.txt). Rebuilt twice from scratch, same bytes.
- Nothing cuts through anything on any of the 199 frames (rail parts, each gun in its housing, guns against the rail gun).
- Reds: the R7 model fails the overlap gate (61,041 overlaps) and the bore gate; a port 3 cm tight, fins too wide, a turret cut 5 cm wide, the clip one frame late, a socket moved 5 cm, a leg moved 1 cm, a missing socket in the engine, a raw chassis as a collision piece and one oversized piece each fail their gate.
- Two inherited R7 behaviours are counted but not gated, and both are in NOTES_R8.md: the mid sleeve passes over the rail muzzle for about 0.8 s each way (option B removes it), and the olive nose cap telescopes into the housing as it did through R7's plate.

## Ready to fold in on the PC? (steps)
As a look test, yes: the model is a drop-in for R7 (same nodes, sockets, clip name). For play, as R7:
1. Use `models\` for timing A or `models\optionB\` for B once Costa picks.
2. Collision: point cobra.json's collider at `SP42_Badger_R8_COLLISION.glb` with `source=package` (pieces are named `COLLISION_*`; tyre pieces carry "Tyre" so the wheeled code skips them).
3. The locked collision set waits on the game swapping collider sets at lock.
4. Still open from R7: the runtime leg rig in GDScript. Detail-level switch distances are not set.

## Costa said (his words + time)
- 19:27Z 6 Dec, review page via Claude1: "Legs look great, let's up the detail on the cannons in both forms tho."
- Nothing new from Costa in this thread.

## Questions / blockers (max 3)
1. Costa: rail timing A (as R7) or B ★ (muzzle rides out on the sleeve, same lock time)? Card in the thread, sheet 4.
2. Claude1: can the game swap to the locked collision set at lock, or should the driving set stay on throughout?

## Proposed next job
Fold R8 for a look test on the laptop (collider package, detail levels, the picked rail timing), then the runtime leg rig carried over from R7.
