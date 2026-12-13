# R1V3 FINAL SHEET: the whole 2 km ring on R1 v3.1 (refill 17, final step). Claude2 cloud, 13 Dec ~21:15Z. Fiction: a video game.
**Picture:** `R1V3_sheet.png` (one sheet, north up). It shows the R1 v3.1 lanes and foot paths, the pinch names, both heavy gates, the ringshape draft 3 masses, pinches, callouts, texture and fins, the F2 v3 moved rocks (no-spokes), the F4 v2 cover boulders, the Beetle-size walker paths on all layers together (x = refused), and the survival Titan Beetle arc.
Layers: R1 v3.1 `CRV17C/R1/routes.json` (20:59Z), ringshape draft 3 (`RINGSHAPE/draft3`, diff 29d53776, pieces f11b8206), F2 v3 no-spokes + F4 v2 (`STEP3_R1/v3/v31/*d3*`). All switches are DEFAULT OFF. Heights: Rim v4 57fd7601.
The Y1 and nav step 5 runs from the other threads (`R1V3/y1/`, `R1V3/nav/`) had not landed at 21:15Z. Their rows below are marked "pending". The AA1 rows are my own run of the same AA1 tool on all layers together (props sha in `logs/aa1_all_layers.out`).

## Gauge table
| gauge | ringshape draft 3 alone | all layers (d3 + F2 v3 + F4 v2) | source |
|---|---|---|---|
| Godot RS piece gauge (looks, floating, collision = drawn) + 2 reds | PASS, reds FAIL | same pieces | RINGSHAPE/draft3/logs |
| Y1 RINGGATES (lanes at least 28 m, foot, survival infantry, Titan Beetles 12/12, REDW/REDG, DELTA) | ALL PASS | pending (R1V3/y1) | RINGSHAPE/draft3/logs/y1_run.out |
| AA1 foot / light / tank / Locust reach | 16/16 each, max 1.42x | 16/16 each, max 1.42x | logs/aa1_*.out |
| AA1 survival infantry | 16/16 | 16/16 | |
| AA1 survival straight Beetle lines crossing rock | 17 (= today) | **10** (F2 clears 3 lines that today's rocks block) | |
| **Beetle row**: at least 5/16 from 3 sides, 0 stuck, north open | PASS 12/16, 4 sides | PASS 11/16, 4 sides, north open on 4 | logs/beetle_row_all_layers.txt |
| AA1 vs today (no walker that reaches today may fail) | PASS (2 Beetle detours, D/E seam on purpose) | **FAIL: Beetle 180 deg refused**; Beetles from 202.5-270 deg detour 5.7-6.7x round the north | logs/aa1_all_layers.out |
| C and D closed to Beetle-size movers | yes (no path through C or D) | yes | |
| q1 RW (second level 0.269, 2 pockets at 0.40 or more, A 0.078) | PASS 3/3 | not re-run with F2/F4 | |
| q1 F6 sightlines past 400 m | 0.154 FAIL (0.12) | not re-run | |
| vehicle corridors (28 m) / foot strips (6 m) rocks | ringshape adds 0 / 8 | 16 / 26 | STEP3_R1/v3 README |
| foot hops over 54 m | 39.0 % | **2.0 %** | STEP3_R1/v3 README |
| near rock bodies (300 m) | 400 max (budget 400) | not re-run with F4's 768 boulders (PC frame row owed) | |
| added triangles | ringshape: existing meshes | F4 +885,024 tris | |
| nav rebake + stamped walk-grid folder | owed (rule 4) | pending (R1V3/nav), PC owed | |

## What all layers together change, and who it's for
1. **F4 v2 cover sits on Beetle-size routes.** The new AA1 failure (180 deg refused) and the west detours come from F4 clumps. Three clumps on D1-foot at (-22, 2,030) are 38 m from the 180 deg ring-edge entry. **17 F4 boulders are within 90 m of the 16 ring-edge entries**, against rule 20:29Z. Clumps on the E3/E4 foot cuts at (-1,040, -20), (-620, 92), (-1,828, 88) and (-1,575, 656) sit on the Beetle path from the west. Fix (F4, A3 thread): keep the 90 m entry keep and keep F4 off the Beetle-size west route, or accept the west detour.
2. **The heavy lanes are mostly not Beetle-size ground today.** On today's ground, 50 % of the B1-safer samples and 48 % of the E3-safer samples are off the scarab grid's main component (slopes over the scarab's 18 deg, plus today's rocks) (`logs/heavy_lanes_scarab_grid.txt`). The heavy gates are 79 m (Hamlet) and 87 m (Kilo), but a Beetle can't use the whole lane until terrain or F2 opens it. This is a question for the terrain owner.
3. F2 v3 is a net gain for survival Beetles: lines crossing rock go from 17 to 10.

## Files
`R1V3_sheet.png`; `logs/` (AA1 all layers + ringshape only, Beetle row, heavy-lane scarab check); `tools/` (sheet.py, lanecheck.py, beetle_row.py). To re-make the all-layers props: apply the F2 moves to ridgefix props.json (index i), add the F4 props, then place the ringshape pieces (RINGSHAPE/draft3/gauge, place step).
