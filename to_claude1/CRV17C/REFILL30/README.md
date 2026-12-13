# REFILL 30: final R1V3 table, ringshape draft 3.1.1 (Claude2 cloud, 13 Dec ~22:20Z). Fiction: a video game.
R1V3 approved with conditions (CRV17B/BACKLOG_REFILL_30_R1V3_CONDITIONS.md). Everything stays **DEFAULT OFF**. Stack measured = R1 v3.2 + **ringshape draft 3.1.1** (this folder) + **F2/F4 v33** (CRV17C/STEP3_R1/v3/v33, A3 thread) on 6173c498 (v3+main + M7 + M7 ADD1 + T1/F5).

- Diff: `RINGSHAPE_DRAFT3_1_1_ringshape_v70_on_v3_M7_F5.diff`, sha256 **6509907f** (full value in SHA256.txt). Pieces: `files/data/v70/ringshape/pieces.json` (2,082). It replaces draft 3.1 (360cbdc3).
- Picture: `R1V3_final_sheet.png` (north up, pieces by role, F2/F4 v33, lanes, heavy gates, Beetle lines and walker paths).
- FF2 counts on the folded stack: `FF2_TABLE_r311_v33.md`.

## Final R1V3 table (full stack = ringshape 3.1.1 + F2 v33 + F4 v33, unless marked "alone")
| # | row | result | red / reference |
|---|---|---|---|
| C1 | tank-passable share of the 1,000 m arc (q1 F1), <= 0.60 | **PASS 0.546** (alone 0.546) | draft 3.1: 0.934 |
| C2 | NW mass row: >= 3 clumps, no straight run > 80 m, bend >= 20 m (`gauge/nwrow.py`) | **PASS**: 3 clumps of 5 (39-58 m across), straight run 0 m, bend 57 m | draft 3.1: FAIL, straight run 260 m, bend 8.5 m |
| C3 | survival Beetle lines crossing a NEW piece (ringshape, F2-moved, F4, clumped texture), = 0 | **PASS 0** (`gauge/bcross.py`, 1.5 m and 2 m growth) | old crossings listed below (AA1 obstacles crossed: 17 today -> **9** full stack) |
| C4 | teal texture carpets clumped 2-6 (A3 thread) | **folded**: 136 clumps, gaps >= 16 m (see v33 README) | 3 clumped pieces came within 20 m of C1/C1-safer lanes and were dropped here (lanes 26.5 -> 45.4 m) |
| C5 | sightline rays past 400 m (q1 F6), excess inside pocket A? | **0.142, excess NOT only in A**: A 0.194, E 0.166, B 0.132, D 0.114, C 0.057; without A 0.127. 3 aimed fins added in E (worst non-A) as the condition says; they cut ~16 rays, which is within sample noise | option (not shipped): 109 aimed fins on the same keeps reach 0.114 |
| C6 | README ship rules 1-3 | **confirmed**, see below | |
| Y1 | ring_gates, switches ON (REACH_RINGSHAPE_V70=on REACH_RINGTOR_V70=on), full stack | **ALL PASS**: 22/22 vehicle routes (narrowest 34 m), foot 12/12, Beetles 12/12 (narrowest 109 m), DELTA none; REDW/REDG fail as they should | alone: ALL PASS too |
| AA1 | nav_check vs base, full stack | **PASS**: 0 new failures, 4 fixed, 0 stuck, 2 Beetle detours 202.5/225 (by design) | alone: PASS, 0 new |
| BR | Beetle reaches Anvil >= 5/16 from >= 3 sides, 0 stuck, north open | **PASS 12/16 from 4 sides** (full stack and alone) | RED_wall 0/16 FAIL |
| RS | Godot ringshape gauge RS-1..4 | **PASS** (2,082 pieces, 0 twins, 0 floating, 0 collision mismatches) | env off FAIL, nofit FAIL |
| HG | heavy gates on the Beetle lines | Kilo 80.7 m, Hamlet 79.9 m | |
| PN | built pinches | C/D 53-59 m, B 53 m, E 50-51 m | |
| LN | vehicle lanes clear of ringshape pieces | narrowest 45.4 m (>= 28) | |
| BD | rock bodies within 300 m | 400 (budget 400) | today 278 |
| RW | second level 0.278, 2 sectors >= 0.40, A 0.089 | PASS 3/3 | |

### Old Beetle-line crossings for the tracker (today's boulders F2 did not move; 1.5 m growth = AA1's 9)
| bearing | mesh | x, z |
|---|---|---|
| 135 | boulder_cleat | 237.4, 235.4 |
| 135 | boulder_table | 239.8, 243.2 |
| 157.5 | boulder_sail | 137.8, 324.6 |
| 157.5 | boulder_sail | 139.6, 338.1 |
| 180 | boulder_cleat | -1.5, 461.1 |
| 180 | boulder_cleat | -0.1, 462.8 |
| 202.5 | boulder_sail | -160.2, 396.5 |
| 202.5 | boulder_sail | -132.5, 326.8 |
| 292.5 | boulder_sail | -323.3, -130.3 |
At 2 m growth a 10th appears: 180 deg, boulder_sail (3.1, 477.6), just outside the r 475 spawn. Same list as the v33 README except its 315 deg nav-cell note.

## What draft 3.1.1 changes (from 3.1)
1. **Condition 1, masses grown on the 1 km band** (`gen7.py` TX `arcfill`, role `mass_grow`, 106 pieces): cliff and outcrop pieces across the r 1,000 m line in pockets B, D and E, long side along the band, slow radial wobble. Every piece keeps every keep (lanes 36 m + piece, foot paths, heavy gates and Beetle lines, Y1/AA1 Beetle lanes, entries, tors, pads, scale <= 1.0 near lanes). Pocket A (open vehicle sector) and C (already 17 % blocked) are left out. Skipping only A gave 0.468; skipping C and D gave 0.634.
   - **Shape caution:** the gauge samples only the exact 1,000 m circle, so passing it takes a broken line of rock on that circle between the lanes. On the sheet it reads as a thin broken arc (red). If the terrain owner wants it to read as mass, the next step is a second staggered row 20-40 m behind it (no gauge change, about +100 bodies against the 400 budget).
2. **Condition 2, NW row** (TX `nwclumps`, role `sight_clump`): the 4 straight sight-wall ridges (35 pieces on one 450 m line) become 3 clumps of 5 at (-1080,-1000), (-1280,-1097) (pushed 60 m off the old line) and (-1400,-1285).
3. **Condition 5**: 3 aimed keels in E (TX `sightrays/sightn/sightsec`, role `sight_fin_aimed`).
4. **Fold** (`gauge/fold.py`): A3's `pieces_d31_clumped.json` (acf5a922), minus the old NW wall, plus the new pieces above. 25 texture/fin pieces under a new piece or inside the pocket A 80 m spacing were dropped, plus 2 thinned for the body budget. Then `gauge/lanefix.py` dropped 3 clumped texture pieces within 20 m of a vehicle lane. The `clump30` info key is stripped. Reproduced byte-for-byte from the logged commands.

## Ship rules (confirmed)
1. Ringshape goes ON only together with F2 (v33 moves). Draft 3 alone broke A2-safer and C2-safer on the q2 tree at today's boulders. F2 stays OFF unless ringshape is ON.
2. Every switch is DEFAULT OFF. The red is env `REACH_<NAME>_V70=off`. Nothing goes ON before the PC nav rebake, stamped walk grids and the PC frame row.
3. Run Y1 with `REACH_RINGSHAPE_V70=on REACH_RINGTOR_V70=on`; otherwise it tests nothing (check that cand.log "Y1 inputs" lists both ON). Y1 must stay ALL PASS and AA1 0 new failures on the exact stack that ships.

## FF2 counts (folded stack, exact draws and LOD0 tris; cloud stand-ins with the manifest's triangle counts)
| switch alone | worst camera (vis + shadow) | 5-camera sum | LOD0 tris, whole map |
|---|---|---|---|
| RS ringshape 3.1.1 | +5.90 M tris, +30 draws | +16.01 M, +73 draws | 34.05 -> 38.53 M |
| F3 ringvar | +3.85 M, +45 draws | +5.69 M, +65 | 36.03 M |
| F4 v33 (638 boulders) | +0.96 M, **0 draws** | +0.96 M, 0 | 34.79 M (0 new MultiMesh nodes) |
| F5 ringtor | +0.23 M, +20 draws | +0.38 M, +33 | 34.14 M |
| F2 v33 | 0 | -0.15 M, 0 | 0 |
| ALL ON | +9.75 M, +65 draws | +14.84 M, +93 | 41.66 M |
`today` matches FF2's earlier table exactly (275 draws, 10.09 M). PC frame row order stays: ringshape, F3, F4, F5. The FF2 findings (boulder cell centres, rv cells pop, F3/rockvary "rv" key clash) still stand. The count tree guards rockvary with `rv is Dictionary`, count only, not delivered.

## Commands
- Generate: `GEN=gen7.py` with `gauge/txj_a4.json` (its `sightrays` = `gauge/rays_fullstack_a3.json`), then `fold.py <v33 pieces_d31_clumped.json> <gen7 out> <out> <ridgefix props>` and `lanefix.py <R1 routes.json> <fold out> <pieces.json> 20`.
- Full stack props: `mkbase.py` (today + F2 v33 moves + F4 v33), and place.py adds the pieces.
- Y1 full stack: `run_ring_gates.sh ... --diff <this diff> --props f2_v33.json --add-props f4_v33.json` with both env ON.
- AA1: `AA1/tool/nav_check.sh <props> <out> base`. Beetle row: `gauge/beetle_row.py <walk.json>`.
- q1: `q1_check.py ... --only=F1,RW,F6`. Sightline sectors: `gauge/rays.py <ring out>` then `gauge/sect.py`.
- FF2: `FF2/tool/ff2_run.sh <tree> <out> <f4_v33 props_add>`.
Logs: `logs/` (gauge_on/red, y1_run.out = alone, y1_full.out, aa1_alone/full_stack, beetle rows, bcross, nwrow, q1, sight, lanes_pinches, bodies, fold, lanefix, ff2/).
