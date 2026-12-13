# R1V3 FINAL SHEET: the whole 2 km ring on R1 v3.2 (refill 17, final step). Claude2 cloud, 13 Dec ~21:50Z. Fiction: a video game.
**Picture:** `R1V3_sheet.png` (one sheet, north up). It shows R1 v3.2 lanes and foot paths, pinch names, both heavy gates on the Beetle least-cost lines (black dots), the ringshape draft 3.1 masses, pinches, callouts, texture and fins, the F2 v3 moved rocks, the F4 v2 cover boulders, the Beetle-size walker paths on all layers together (x = refused), and the survival Titan Beetle arc.
**Stack:** R1 v3.2 (`R1/routes.json`, 21:19Z) + ringshape draft 3.1 (`RINGSHAPE/draft3_1`, diff 360cbdc3, 2,042 pieces) + F2 v3 no-spokes + F4 v2 (`STEP3_R1/v3/v32`, 737 moves, 657 boulders). Every switch is DEFAULT OFF. Heights: Rim v4 57fd7601 (stand-in for the map's 5e9edd82, as in every cloud run).

## Gauge table (full stack unless marked; logs in `logs/` and `RINGSHAPE/draft3_1/logs/`)
| gauge | result |
|---|---|
| **Y1 RINGGATES, REACH_RINGSHAPE_V70=on and REACH_RINGTOR_V70=on**, F2 as --props, F4 as --add-props | **ALL PASS**: tanks, light and hover 22/22 routes, narrowest 34 m; foot 12/12; survival infantry 100 %; Titan Beetles 12/12 straight lanes; REDW and REDG refused, as they should be; DELTA: none broken |
| Y1, draft 3.1 alone (switches ON) | ALL PASS (22/22, narrowest 28 m; D1-foot 16 m) |
| **AA1 nav_check vs today** (game bake_nav + nav_walk) | **PASS: 0 new failures, 0 stuck.** Foot, light, tank and Locust 16/16 each (max 1.42x); survival infantry 16/16 |
| **Beetle floor row** (at least 5/16 from 3 sides, 0 stuck, pocket A/north open) | **PASS 12/16 from all 4 sides**: N 0/22.5/315/337.5 (2.5x/2.0x/1.37x/1.19x), Kilo line 45/67.5 (1.08x/1.07x), Hamlet line 247.5/270 (1.02x/1.20x), 292.5 1.94x, 180-225 round through E. Red: AA1 RED_wall gives 0/16 = FAIL |
| C and D closed to Beetle-size movers | yes: no walker path through C or D |
| survival straight Beetle lines crossing rock | 10 (today 17: F2 clears 3) |
| heavy gates as built | Kilo 80.7 m, Hamlet 79.9 m; no other piece within 40 m of either Beetle line |
| pinches as built (ringshape, square to the lane) | B/C/D/E 50-60 m; pocket A 78-94 m; B1 Kilo Neck = tors T1/T3 |
| foot hops over 54 m | about 2 % with F4 (STEP3_R1 README) |
| q1 RW (draft 3.1) | PASS 3/3: second level 0.279, C/D pockets at 0.40 or more, A 0.088 |
| q1 F6 rays past 400 m (draft 3.1) | FAIL 0.15 (target 0.12); median 150 m and open share 0.66 PASS |
| near rock bodies within 300 m (draft 3.1) | 398 (budget 400); F4 adds 657 boulders, PC frame row owed |
| nav rebake + stamped walk-grid folder (rule 4) | owed on the PC before any ON |

## Ship rules
1. Ringshape goes ON only together with F2 v3 (d3/v32). On the q2 cut tree, ringshape alone failed two safer lanes at today's boulders, and F2 fixes them.
2. Before ON: a nav rebake, a stamped walk-grid folder, and a PC frame row.
3. The F2/F4 v32 files were made against draft 3's pieces. The full stack above uses draft 3.1, and it passes.

## Correction
The first version of this sheet, and the draft 3 README, quoted a Y1 "ALL PASS" for ringshape alone that ran with both switches OFF. Every Y1 row above has ringshape and ringtor ON; `cand.log` lists both as ON.

## Files
`R1V3_sheet.png`; `logs/` (Y1 full stack, AA1 full stack + walk paths, AA1 draft 3.1 alone, Beetle row + red); `tools/` (sheet.py, lanecheck.py, beetle_row.py).
