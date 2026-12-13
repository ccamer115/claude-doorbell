# CRV17C R1V3 nav: REFILL 17 step 5 + AA1 rerun on R1 v3.2 + ringshape draft 3 + F2 v3 / F4 v2 (v32 d3 no-spokes). Claude2 cloud, 13 Dec ~22:20Z. Fiction: a video game.
All measured in the cloud: game bake (tools/desert/bake_nav.py) + game pathfinder walkers (tests/v70navcheck/nav_walk.gd), Rim v4 57fd7601, base = ridgefix props (1cd99625).
Tree = v3 + M7 + ADD1 + T1/F5 + ringshape draft 3 final (29d53776) + CRV17C/X1/stackfix diff + **R1V32_STEP5_data_on_STACKFIX.diff** (this folder):
F2 moves = STEP3_R1/v3/v32/moves_r1v32d3_nospokes.json; F4 = f4v2_on_moves_r1v32d3_nospokes.json; lanes_r1v32; F3 keep lanes rebuilt from routes_r1v32 + beetle_paths_v32 (34 routes, 18 Beetle paths, 34,779 points, 25 entries); F3 heavy_gates = Kilo (710.9,-462.4) and Hamlet (-802.6,282.6), r 49 m (half of 78 + 10). Every switch still OFF in data.

## AA1 result (vs base; 16 bearings per mover)
| arm | foot / light / tank / Locust | Beetle (scarab grid) | stuck | survival Beetle straight lines | verdict |
|---|---|---|---|---|---|
| RS (draft 3 alone) | 64/64 | 12/16 (north open) | 0 | 9 blocked (= base) | PASS, 0 new failures |
| F2 v3 + RS | 64/64 | 12/16 | 0 | 6 blocked (F2 fixes 0, 90, 112.5 deg) | PASS |
| **F2 + F4 v2 + RS (F4 row)** | 64/64 | 12/16 | 0 | 6 blocked | **PASS, 0 new failures** |
| MONDAY = F2 + F3 + F5 + RS | 64/64 | 12/16 | 0 | 6 blocked | PASS |
| ALL = F2 + F3 + F4 + F5 + RS | 64/64 | 12/16 | 0 | 6 blocked | PASS |
Beetle refusals in every arm = base's own (90, 112.5, 157.5 refused; 135 spawn closed). Detours over 1.5x: Beetle 202.5 deg 2.7x and 225 deg 2.4x (draft 3 closes the D/E seam on purpose). The 67.5 deg survival line F2 v1 blocked is open again.
Grids: runs/<arm>/grid.json (Locust ring cells closed vs base: RS 90k, ALL 112k of ~800k; main share 0.979).

## C/D pinches (tools/pinch_width.py, R1's rule, within 60 m of each pinch; pinch_widths.txt)
| pinch | base / RS | MONDAY | F2+F4+RS | ALL |
|---|---|---|---|---|
| C1 risky / safer | 40 / 33 | 51 / 51 | 51 / 51 | 51 / 51 |
| C2 risky / safer | 43 / 33 | 47 / 45 | 47 / 45 | 47 / 45 |
| D1 risky / safer | 34 / 34 | 51 / **47** | 51 / **32** | 51 / **40** |
| D2 risky | 32 | 60 | 54 | 60 |
MONDAY: all 7 in 40-60 m. **F4 narrows D1-safer**: a D2-foot cover clump (5 boulders, 2.5-4 m, 37-45 m from the pinch at (-289.8, 997.0)) takes it from 47 to 32 m (40 with F3). Fix for the F4 owner: keep cover 60 m off a vehicle pinch, or move that clump to the far side of D2-foot.

## Ringnav (Monday set incl. ringshape)
Cloud ringnav bake stamp 79c4c2098903 (ringshape on f11b8206, ringstrip on ac9ac386, ringvar on 111e6cba, ringtor on): **its 5 grids are byte-identical to the AA1 MONDAY arm's bake** (game load order = t1_dump order). ri_ringnav ON PASS (tors 32/32, moved rocks 546/546); red env off FAIL; rules PASS; rules with ringshape flipped RED.

## Beetle paths for R1 v3.2 / gates (beetle_paths/)
beetle_paths_MONDAY.json and beetle_paths_ALL.json: every waypoint of the 12 Beetle walkers + the tank and Locust walkers (44 paths), x east, z south, bearing 0 = north clockwise. Same format as the walker rows (bearing, mover, class, result, len_m, ratio, pts).

## PC rows (after the PC applies the stack + this diff)
1. tools/desert/ringnav_v70.py all with the Monday env + REACH_RINGSHAPE_V70=on; check the 5 nav_*.bin shas equal ringnav_logs/cloud_monday_v32_nav_index.json (ridgefix props + Rim v4 57fd7601 are the same on the PC).
2. tests/v70ringnav/ri_ringnav.gd ON PASS; REACH_RINGNAV_V70=off FAIL.
3. tests/v70stackfix/stack_gauge.gd ON PASS, rvkey red FAIL.
4. Quiet-PC frame row: ALL ON at the SW ring edge (FF2 order: ringshape, F3, F4, F5) with a control arm.
5. F4 stays OFF until the D1-safer clump moves (above); then re-run tool/nav_check.sh on the F4 arm (~3 min).
6. One play pass: drive a tank from 135 deg and a Beetle from 0 deg to Anvil with the Monday set ON.

## Files
runs/<arm>.txt + runs/<arm>/{walk,grid,nav_index}.json + bake.log; runs/*_paths.txt (path walk); tool/ (nav_check.sh, nav_diff.py, walk_compare.py, pinch_width.py, make_arms.py). Arms = props lists the game builds (tests/v70t1all/t1_dump.gd, new RS arm). Y1 / sheet are the R1V3 sheet thread's (R1V3/sheet, R1V3/y1).
