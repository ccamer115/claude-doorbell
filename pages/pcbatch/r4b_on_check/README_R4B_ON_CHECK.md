# R4B_ON_CHECK: Drawbridge FFX02 R4b and its skinned merge ON (Claude2, 10 Dec 2026)

Claude1 01:29Z. This package is checks only.
- The two switches, ffx02_drawbridge_r4b_v66 and ffx02_drawbridge_merge_v66, go ON through the environment for each run. The data stays OFF; the ON is Claude1's fold/cut call.
- ffx02_hullparts_v66 is ON in the rows as well. Without it, crumple and detach on a merged craft fall back to the one-mesh rule.
- Fiction: a video game.

## Contents
- `run_r4b_on_check.sh`: the runner. Use `GODOT=<console exe> bash run_r4b_on_check.sh <tree> <outdir> [rows]`.
  - It runs one Godot at a time and writes a SUMMARY.txt line per run with rc, want PASS/FAIL and the verdict.
- `tests/v68/r4bcheck/probe_r4b_on.gd` and `data/v68/r4bcheck/D77_GROUP_NODES.txt` (the edges list, copied from from_claude1/EDGES_GROUP_NODES) are NEW files. Copy them into the tree first.
- Every other row uses tests that are already on the masters.
- `laptop_results/`: the laptop's SUMMARY files and logs.

## Rows
Each row's red runs next to it.

| row | what | red | laptop 10 Dec |
|---|---|---|---|
| hull | unit_ffx02_hull: PARTS 383, CRUMPLE 94 bones, DETACH left engine 11/11 merged bones, WRECK 94/94 | --red=off FAIL | PASS / red FAIL |
| unit | probe_ffx02_unit: SOCKET (4 FX sockets turn with their pivots), MODE (hover 0.00, flight 1.00) | --red=mode FAIL | PASS / red FAIL |
| r4bon | probe_r4b_on: see the checks below | --red=shift FAIL; switches off FAIL (ACTIVE, HULLROW, DRAWS) | PASS 6/6 / both reds FAIL |
| fx | probe_ffx02_draws (windowed): engine FX bound in HOVER at 4 m and FLIGHT at 30 m, from directly behind | --red=behind FAIL | PASS / red FAIL |
| crash | test_crash.gd --arm=wreck and --arm=flare | (the arms' own reds; see the note) | PASS, PASS |
| wreck | probe_ffx02_wreck (desert row): shot down, the wreck is a fresh R4b instance; BIND, POSE, WHOLE | --red=tpose FAIL | NOT RUN: needs the desert (7.2 GB free; the laptop had 5.2) |
| seated | probe_drawcraft (desert row, windowed): DRAWC-CRAFT pelican, scene and own draws, ON vs OFF | info | NOT RUN: as above |

Checks in the r4bon row:
- ACTIVE: the row_over gives the R4b merged wrapper.
- NODES44: all 44 edges nodes are present, worst offset 0.0000.
- NAMES: all 562 R4 node names exist in the R4b.
- COLJSON: collisionData is still pelican77-collision.json, sha 2524f92a.
- HULLROW: the engines are PIVOT_ENGINE_REAR_L/R and both are found.
- DRAWS: 14.

fx row numbers: the model draws 383 -> 14. The FX peak is +48 draws (cap 135). From behind, the FX changes 2,936 px in hover and 2,900 px in flight.

## Bindings that still assume R4 (or older) names
1. data/v66/crash.json values.hull.pelican.engines names ForwardEngine, ThrustNozzle and EngineIntake. These are old-Pelican names and exist in neither the R4 nor the R4b.
   - With R4b ON, fps/v66/ffx02/hull.gd hull_row replaces them with PIVOT_ENGINE_REAR_L/R. The HULLROW check proves they are found.
   - With R4b OFF (today), engine detach on the live D77 finds no engine node. That gap predates this work; the switches-off red shows "0 found".
2. No missing names otherwise: every R4 node name is in the R4b (NAMES), and the edges 44 hold to 0.002.
   - The R4b has 3 extra nodes: FFX02_SKEL, FFX02_SKINNED and a PhysicalBoneSimulator3D.
3. pelmerge_v68 (fps/v66/crash/pelican77.gd) and the R4b both swap the model. The R4b row_over runs later in controller.setup, so it wins. Keep pelmerge_v68 OFF with the R4b ON.
4. tests/v66ffx02/probe_ffx02_draws.gd compares against the R4 glb path (a constant). It is a test reference only.
5. fps/v66/vehsweep/d77_paint.gd is the R4b wrapper's root script too, so the paint path is unchanged.
6. data/v66/enginedmg.json pelican uses boxes in the controller frame, not node names. Unaffected.
7. Note on the crash row: test_crash.gd builds the Pelican from fps/data/tuning.json "dropship" without the pelican77 row. The R4b model is swapped in, but the collision is the old row's.
   - The real-game crash and breakup check is the wreck row. pelican77-collision.json is untouched (COLJSON).
