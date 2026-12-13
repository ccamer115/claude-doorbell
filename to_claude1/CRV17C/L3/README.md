# CRV17C L3: native libs built in the cloud; hit_table, damage_table, soldier_trace ON vs OFF vs base

Trees: base = 8d973774 + MAIN_895bbfae diff (cca4188e). v3 = base + I5 STACK_all_v3 (61f92b37). OFF = v3 with J1's j1_off.env (54 OFF lines), passed through each test's env dict (run_golden strips REACH_*; same driver as J1, /mnt/project-files/CRV17C/J1/drive.py).

## Native libraries (built here, Linux debug)
- Godot 4.7.2 Linux, godot-cpp c83a6514, api from `--dump-extension-api`, `pip install scons`.
- reach_ai (same source in both trees), reach_soldier and reach_sight built from EACH tree's own native/ (v3 changes reach_sight 1.1 and reach_soldier pose.cpp). so/ = v3, so/base_m895/ = base.
- reach_soldier's SConstruct hard-codes ../../cpp_toolchain_2026-11-25/godot-cpp: symlink that path to the godot-cpp clone for the build, remove after.
- Stand-in only (not for the cut): linux.debug lines added to bin/reach_soldier.gdextension and reach_sight.gdextension (standin_linux_gdextension_lines.diff). reach_ai.gdextension already has them.
- Check: ReachPairs, ReachSoldierStore, ReachNavGrid, ReachPose, ReachSight all load in both trees.

## Other cloud stand-ins
- Flat height_2m.r16; placeholder soldier glbs (already in the trees).
- soldier_trace needs the walk grids: baked here with the tree's own tools/desert/bake_nav.py on the flat ground into a side folder (DESERT_DATA_DIR, 88 s, needs scipy), the 5 nav_*.bin copied into both trees (gitignored).
- 105 placeholder FX glbs for assets/candidates/astra/n07_b8 (bolt/tracer FX; missing art made the fight script-error). List: n07_placeholders.txt.

## Results (dumps in dumps/)
| golden | base | v3 OFF | v3 ON | vs PC golden |
|---|---|---|---|---|
| damage_table | 845eedb6b92c | = base | = base | base == PC golden EXACTLY |
| hit_table | 83569998115e | = base | = base | differs from PC (flat ground: soldiers stand at y -54.6 vs 45.6; placeholder body meshes). A/B only |
| soldier_trace | 186 bolts, 183 hits, 7 kills | = base, byte for byte | DIFFERS: 303 bolts, 260 hits, 10 kills | not comparable (stand-in ground and grids) |

**OFF is exactly base on all three.**
soldier_trace ON: bisected (bisect/): only **farhitnow_v70** (CRV17C F4) changes it; with only that switch ON the dump equals full ON; every other switch ON alone equals base. This is F4's intended change: far soldiers' (past 300 m) hit boxes sit on the current pose instead of one far step back, so more far shots land. Every soldier in this trace counts as "far" (no player near), so the whole fight moves.
=> The PC soldier_trace golden will change with v3 ON. It must be re-recorded with farhitnow_v70 ON (or run with REACH_FARHITNOW_V70=off to compare against the old golden). Measured here, not on the PC.

## What the PC rows can drop
- damage_table: cloud matches the PC golden exactly; ON/OFF/base all equal.
- hit_table and soldier_trace: still need the PC for the absolute golden (real ground + art). Cloud gives A/B: OFF == base on both.
