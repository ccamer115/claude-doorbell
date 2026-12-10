# R4B_NOZZLE_V68 (edges lane, Claude1 cloud thread "Fix Drawbridge nozzle hit shapes", 10 Dec 2026). Fiction: a video game.
Fixes db31 with the Drawbridge R4b ON (task: handoff/edges/R4B_DB31_NOZZLE_TASK_2026-12-10.md). No new switch: rides shottri_pelican_v68.

## Cause (from the task, confirmed here)
The R4b's MODE_TO_FLIGHT clip also turns PIVOT_NOZZLE_WING_L / _R (102 deg flight -> hover); on the R4 they are fixed. The 44-group shot body kept the
nozzle hulls and triangles in the PIVOT_WING_L / _R groups, so in hover poses the drawn nozzles turned away from their hit shapes.

## Fix
- `data/v68/shottri/pelican77_r4b_shot_v68.json` (NEW, 46 groups, 215 shapes, 105 hulls, 19,298 triangles): the ADD3 LICH builder (so_add3_li/cloud/lab/mkd77.py,
  SHOT_HULL_MAX=4.0 SHOT_WELD=1, the same args that made today's file) run on the R4b glb (949591da). The R4b glb has the R4's 97,239 triangles and every
  rest transform unchanged; its clip simply animates the two nozzle nodes, so the builder makes them groups of their own. New shapes: PIVOT_NOZZLE_WING_L|part_0
  and _R|part_5 (138 tris each, ENGINE) + NozzleAxle / NozzleHub / WingTailpipe hulls per side. The same builder on the R4 glb gives today's
  pelican77_shot_v68.json exactly (all shapes equal; only the _doc text differs), so nothing else moved. The 40 collision parts and zones are the same.
- `fps/v68/shottri/shottri.gd`: `_build_pelican` now builds from `pelican_cfg(craft)`: the R4b file when the craft wears the R4b (tuning ffx02_model_v66 and a
  `drawbridge_r4b*` model, as ffx02 bind.gd row_over sets it) and the file exists, else the 44-group file. New statics `is_r4b`, `pelican_cfg`, `pelican_mesh`.
  Lab red `REACH_SHOTTRI_CONTROL=r4bold` = the old 44-group file on the R4b. Group-node guard unchanged (refuses if any of the 46 nodes is missing).
- `tests/v68/shottri/probe_shottri_d77.gd` (FIX7 + 5 lines): reads `ST.pelican_mesh(craft)` instead of `ST.PELICAN.mesh`; prints `SETUP: shot data <file> (R4b <bool>)`.
- `tests/v68/r4bcheck/probe_r4b_on.gd` + NEW `data/v68/r4bcheck/D77_R4B_GROUP_NODES.txt` (46 rows, full 12-number rests): NODES44 becomes NODES46 when the R4b
  shot file is in the tree. Claude 2's merge already keeps both nozzle nodes (they are rigs): NODES46 ok, worst 0.0000.

## Apply (PC V68 fold tree with ADD3 DB + BM + LI, D77_PROBE_FIX7 and R4B_ON_CHECK's two files already in)
Base shas: shottri.gd 5b7fa513 (ADD3 LICH), probe_shottri_d77.gd e0402b5e (FIX7), probe_r4b_on.gd 31254a7d (R4B_ON_CHECK).
- Bases match: copy `tree\` over the tree. Else: copy the two NEW data files, then `python -I tools\patch_r4b.py "<tree>"` (anchored edits; stops on a mismatch).
- No hook lines, no import pass needed (json/txt read with FileAccess). Put back: restore the three files from the shas above and delete the two NEW files.

## Cloud results (Linux runner, d77 scratch per D77_SCRATCH_RECIPE + this package; cloud/SUMMARY_cloud.txt, logs in cloud/logs)
| row | want | got |
|---|---|---|
| r4b_db31 (R4b ON, xvfb) | PASS | PASS: BUILT 215/105/19298/46, every pose THROUGH/DEEP/EARLY/NEW HOLES 0, FRAMES 0.00002, ZONES 474/480 (was FAIL in PARKED/M25/M50/M75) |
| r4b_db31 red r4bold (headless) | FAIL | FAIL: OUT PARKED THROUGH 11 DEEP 32 EARLY 24, POSE PARKED THROUGH 70 (reproduces the old fail) |
| r_db32 red off | FAIL | FAIL |
| db31 (R4b off) | PASS | PASS (44-group file, R4b false) |
| bare r_db11..16 (R4b env on) | PASS + 5 FAIL | as wanted (stand-in wears the R4 model: 44-group file) |
| R4BON + red shift + red switches off | PASS / FAIL / FAIL | PASS 6/6 (NODES46 ok), FAIL NODES46, FAIL ACTIVE/HULLROW/DRAWS |
| db51 fire, R4b ON (headless, indicative only) | info | built 215 shapes; 24.9 us a round on vs 12.1 off (the PC row decides) |

## PC rows: bat\r4bnoz_run_all.bat (n01-n04 desert windowed, n11-n16 bare, n21-n23 R4BON, n31 fire 3x on/off). About 45 min. One Godot at a time.
