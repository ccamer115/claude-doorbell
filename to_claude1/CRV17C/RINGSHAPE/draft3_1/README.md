# CRV17C RINGSHAPE DRAFT 3.1: ringshape_v70 on R1 v3.2 (heavy gates on the Beetle's own lines). DEFAULT OFF, MONDAY. Claude2 cloud, 13 Dec ~21:45Z. Fiction: a video game.

`RINGSHAPE_DRAFT3_ringshape_v70_on_v3_M7_F5.diff` (**sha 360cbdc3**) replaces draft 3. The apply order is the same: M7, M7 ADD1, T1/F5, then this diff. The code is unchanged; only the data and the generator changed (`gauge/gen6.py`). It has 2,042 pieces, all existing DFB-01 R1 meshes, each with its own size, tilt and turn; collision matches the drawn shape. Switch `ringshape_v70` is OFF; PLAY_SAFE has `set "REACH_RINGSHAPE_V70=off"`. Kill date: Wed 16 Dec 20:00Z. Picture: `ringshape_draft3.png`.

## Changes from draft 3
- Placed from **R1 v3.2** (CRV17C/R1/routes.json, 21:19Z). The heavy lanes are R1's `heavy_lanes_beetle`, the scarab least-cost lines at compass 45 and 247.5.
- **Kilo Heavy Gate (711, -462) and Hamlet Heavy Gate (-803, 283)** are built from R1's posts, 3 pieces each, pulled in to 78 m. As built they measure 80.7 m and 79.9 m. **No other piece is within 40 m of either Beetle line** (or inside a gate): every masses, cover, callout and pinch post is checked against both lines.
- B1-safer and E3-safer are normal vehicle lanes again, with their own 50 m pinches (built 55 and 50 m).
- **Fix found by running Y1 with the switches ON:** a fin at (432, -40) sat on the Titan Beetle lane at game angle 355. The generator now keeps all 12 Y1 Beetle lanes clear (game angles 355-95, r 475 -> 160 m, 24 m + 6 m + piece), as well as AA1's 16 lines.
- Everything else from draft 3 is unchanged: R1 named posts, pocket A pieces at least 80 m apart, scale 1.0 or less near lanes, the 16 ring-edge entries kept open, the tank lane through C, and the two D texture clusters that close the D/E seam.

## Checks (cloud, Rim v4 57fd7601; logs in `logs/`)
| check | draft 3.1 alone | full stack: 3.1 + F2 v3 + F4 v2 (STEP3_R1/v3/v32, no-spokes) |
|---|---|---|
| Godot RS gauge | PASS (2,042 pieces, 0 twins, 0 floating, 0 collision mismatches); reds env off / nofit FAIL | same pieces |
| **Y1, REACH_RINGSHAPE_V70=on and REACH_RINGTOR_V70=on** (cand.log lists both ON) | **ALL PASS**: 22/22 lanes, narrowest 28 m; foot 12/12 (D1-foot 16 m); infantry 100 %; Titan Beetles 12/12; REDW and REDG fail as they should; DELTA: none broken | **ALL PASS**: 22/22, narrowest 34 m; foot 12/12; Beetles 12/12; DELTA: none |
| AA1 nav_check vs today | PASS: 0 new failures, 0 stuck; foot, light, tank and Locust 16/16 | PASS: 0 new failures; F2 fixes 3 survival Beetle lines (crossings 17 -> 10) |
| **Beetle row** (at least 5/16 from 3 sides, 0 stuck, north open) | PASS 12/16, 4 sides | **PASS 12/16, 4 sides**; west via Hamlet 1.02x, north 315/337.5 now 1.37/1.19x |
| C and D closed to Beetle-size movers | yes | yes (202.5/225 go round through E, 2.5-2.7x) |
| q1 RW | PASS 3/3 (second level 0.279, C/D at 0.40 or more, A 0.088) | not re-run |
| q1 F6 rays past 400 m | FAIL 0.15 (target 0.12) | not re-run |
| near rock bodies (300 m) | 398 (budget 400) | F4 adds 657 boulders: PC frame row owed |

The F2/F4 v32 files were made against draft 3's pieces. Draft 3.1 differs only around the two heavy gates and one removed fin, and the full-stack runs above use 3.1.

## Ship rule
Turn ringshape ON together with F2 v3 (d3/v32). On the q2 cut tree, draft 3 alone failed A2-safer and C2-safer at today's boulders (see R1V3/y1), and F2 fixes both. A nav rebake and a stamped walk-grid folder are owed before ON (rule 4).

## Correction to draft 3
The Y1 line in the draft 3 README ("ALL PASS") was run with ringshape and ringtor OFF, so it did not test draft 3. The real draft-3-alone result, from the Y1 thread, failed. Draft 3.1 is tested with both switches ON.

## Files
`files/data/v70/ringshape/pieces.json`; `gauge/` (gen6.py, lanes3.py, beetle_row.py, draw.py, bodies.py, xlanes_d3.json, nav_walk_with_paths.gd); `logs/` (gauge on/off/nofit, y1_run.out = draft 3.1 alone, y1_full_stack_v32.out, aa1_nav_check.out = 3.1 alone, aa1_full_stack_v32.out, beetle rows, lanes_pinches, q1, bodies).
