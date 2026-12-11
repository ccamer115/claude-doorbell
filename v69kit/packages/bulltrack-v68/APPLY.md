# BULLTRACK_V68: the Bull's treads roll, and it lies on slopes instead of hovering

Costa, 10 Dec 01:08Z (V68 play, in the Bull): "The treads aren't moving as I roll forward ... going up the slope ... it's not even touching the ground. It's just hovering."

## Causes (code, confirmed in the cloud on the V68 fold2 tree)
1. **Treads.** `veh_treads_v58` moves `TreadShoe*` nodes. The R5 Bull (`Scorpion_R5.glb`) has none, so nothing moved. R5 carries its own drive rig: `TREAD_1-4` meshes with blend shapes "Tread travel 1-4" (each = 0.0687 m of band travel, 5 steps per 0.344 m shoe pitch) and 22 `WHEEL_n_m` road wheels, which nothing drove.
2. **Hovering.** `_vd_springs` (veh_climb_v58 + climb_v61, reach 0.62 x 4.74 m = 2.9 m) holds every spring point at the highest ground under the footprint, and the leveller pulls the hull to world-level. On a dune slope the tank sat level at the uphill end's height: the low end floated 1.58 m on an 11 degree slope (cloud, switch off).

## Fix (two switches, both ON in data/v68/bulltrack.json)
- `treadroll_v68`: each pod's band blend shapes and road wheels follow that pod's ground speed (forward and back, and differential in turns).
- `slopehug_v68`: fit a plane through the spring rays' hits. The slope is ground: each point holds its own ride, and the leveller aims at the slope. Only something standing more than 0.35 m above that plane (a barrier, crate, rock) lifts the tank as before. A 0.2 m extra ride on slopes of 10 degrees and up keeps the hull's box ends from dragging (without it the tank crawled at 0.3 m/s up 11 degrees).
- Env `REACH_TREADROLL_V68` / `REACH_SLOPEHUG_V68` = on|off win over data. Applies to rows scorpion (+ grizzly, elephant, rhino, wolverine if present). The Wraith and Millipede are unchanged.

## Apply
`python tools/patch_bulltrack_v68.py <source_root> --check` then without `--check`.
- 5 insert-only anchors in `fps/v58/vehicle_v58.gd` (LF or CRLF; refuses if any anchor is missing or not unique; idempotent).
- Expected sha256 before (fold2 tree): `5a86efc8...e339d`. After: `6ea2eeee...5c72`. If the V68 cut's file differs, the anchors still decide.
- Copies the new files: `fps/v68/bulltrack/{loader,treadroll,slopehug}.gd`, `data/v68/bulltrack.json`, `tests/v68bulltrack/bulltrack_gauge.gd`.
- **No art, .glb, texture or import changes.** It writes blend-shape values and wheel transforms on the existing `Scorpion_R5.glb` nodes at runtime.
- Collision note for Claude 2's `scorpion_merge_v68` / `rhino_merge_v68`: treadroll looks up `TREAD*` MeshInstance3D nodes that have at least 4 blend shapes, plus `WHEEL*` siblings under the same parent. If the merge renames or reparents those nodes, or bakes the wheels into one mesh, treadroll finds nothing (no error; the treads just stay still). Keep those names and parents, or tell me and I'll point treadroll at the merged nodes.

## Gauge (tests/v68bulltrack/bulltrack_gauge.gd; real desert, real Bull, W)
BT-FLAT (baseline), BT-REST (parked on a 10-17 degree slope: gap <= flat + 0.30 m), BT-DRIVE (5 s uphill: mean gap <= flat + 0.35 m, >= 8 m), BT-TREAD (band travel 0.6-1.4x distance per pod, weights and wheels move), BT-STEP (rides over a 0.9 m block).
Reds: `BT_MODE=off`, `REACH_BULLTRACK_CONTROL=frozen` (BT-TREAD fails), `=level` (BT-REST and BT-DRIVE fail).

### Cloud results (Linux headless, V68 fold2 tree + V68_PLAY.bat env, survival off), 4/4 as expected
- BT_on PASS: flat -0.010; rest on 11.0 deg +0.189 m (hull within 0.3 deg of the ground); drive 15.0 m up, mean +0.012 m; treads 1.01-1.02x per pod; step 54.6 m.
- BT_red_off FAIL: rest +1.586 m (hull level, 10.7 deg off the ground), drive never touches; no treads.
- BT_red_level FAIL (same hover). BT_red_frozen FAIL (BT-TREAD).
- Logs: /mnt/project-files/bulltrack-v68/cloud_results/.

### Test notes
- In headless the forward action did not register the injected W key, so the gauge also drives through the game's own qa command path (`demo.qa_mode` + `test_command`).
- Survival mode puts the motor-pool Bull away (layer 0, not processed), so the rows set `REACH_SURVIVAL_V67=off`. The vehicle code is the same as for a pad-bought Bull.
- Seen, not changed: desert prop boxes (DesertGame StaticBody3D, about 2.3 m) on slopes are within the 2.9 m climb reach, so the Bull perches on them. That is climb_v61's existing behaviour; the gauge picks a slope without one.

## v2 (10 Dec ~02:45Z): the Rhino, Grizzly and Wolverine tracks roll too
- Their R5 packages name the tracks `TRACK_*`, not `TREAD*`. Each has the same 4 "Tread travel" shapes, measured on the straight runs: Rhino 0.0685 m per step (6 tracks), Grizzly 0.0685 (4), Wolverine 0.0696 (2). The Bull is 0.0687. These are in `tread_step_by_actor`. The Elephant R5d's `TRACK_*` have no blend shapes, so there is nothing to drive.
- **Files only. The vehicle_v58.gd anchors are the same as v1**, which is already in V68_1. Copy over v1: `fps/v68/bulltrack/treadroll.gd`, `data/v68/bulltrack.json`, `tests/v68bulltrack/bulltrack_gauge.gd`. Or rerun the patcher: on a v1 tree it says "hooks already in vehicle_v58.gd (v1): copying files only" and copies the v2 files; on a clean tree it adds the hooks too.
- Gauge v2: `BT_ACTOR` = scorpion | rhino | grizzly | wolverine. It finds the driver seat by role (the Rhino's is "operator"), BT-STEP drives 10 s and wants the tail past the block, and `BT_STEP_INFO=1` prints the step instead of judging it.
- Cloud 12/12 (cloud_results_v2/):
  - On: every model lies on a 10-11.5 degree slope within 0.23 m and drives 14.5-17.9 m up it in 5 s; tracks run at 1.00-1.02x ground speed.
  - Off: the low end floats 1.35-2.77 m (Rhino 2.77 m).
  - Frozen and level reds fail on the Rhino and on the Bull.
- **Finding, not changed:** the Rhino stops at a 0.9 m block with the switches on AND off (14.9 m both ways), so that is an existing climb limit for the 60 t Rhino, not this fix. That's why its BT-STEP is INFO.
- PC rows: `PC_ROWS_V2.bat` (8 rows, about 1.5 min each).

## v3 (10 Dec ~12:15Z): treads hold still while paused
- Costa, 11:56Z (V68_2): "I'm paused right now and the tank treads are still moving."
- Cause: the game's pause stops the physics server (merged world) and sets the vehicle's `paused`, but treadroll runs in `_process` from `linear_velocity`, which keeps its last value. So the bands and wheels kept rolling.
- Fix, under the same `treadroll_v68` switch: no tread movement while `paused` or the tree is paused. Red control `REACH_BULLTRACK_CONTROL=nopause` brings back the old behaviour.
- Files only: `fps/v68/bulltrack/treadroll.gd` and `tests/v68bulltrack/bulltrack_gauge.gd` (new BT-PAUSE row: pause at speed for 60 frames, band must move < 0.01 m). The patcher copies them onto a v1/v2 tree.
- Cloud (cloud_results_v3/):
  - Arm PASS: band moved 0.000 m while paused at 5.3 m/s.
  - Red nopause FAIL: band moved 5.2 m.
  - The Bull, Rhino, Grizzly and Wolverine arms are all PASS, including BT-PAUSE.
- PC rows: `PC_ROWS_V3.bat` (2 rows).

## v4 (10 Dec ~12:20Z): no "axis must be normalized" errors
- Seen in Costa's V68_2 play_last.log: repeated `slopehug.gd:99` errors while driving the Bull.
- Cause: the leveller target's slerp from the body's up vector, which is not exactly unit length (e.g. 0.998 / 1.0005); Godot's slerp needs unit vectors.
- Fix: a unit-safe blend (`_toward`) that normalizes both inputs and falls back to world up on zero or NaN. Also guards a zero forward vector when building the slab basis.
- Files only: `fps/v68/bulltrack/slopehug.gd`. Same switches, no anchor changes.
- Cloud, 4 arms: all PASS, with 0 axis errors in every log. With the v3 code the same rows logged 39 (Rhino) and 1 (Wolverine). Results in cloud_results_v4/. PC rows: `PC_ROWS_V4.bat`.
