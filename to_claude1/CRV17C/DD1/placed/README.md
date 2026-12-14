# REFILL 27: pieces_v70 placed on the final ring (Claude2 cloud, 13 Dec 2026; re-run 23:10Z on ringshape 3.1.1 + F2/F4 v33). Fiction: a video game.

**Final, not DRAFT.** Inputs:
- R1 v3.2 (CRV17C/R1/routes.json, sha 2db1053a)
- ringshape **draft 3.1.1** (CRV17C/REFILL30, diff 6509907f, 2,082 pieces)
- F2/F4 **v33** from STEP3_R1/v3/v33 (`moves_r1v33_nospokes.json`, 744 moves; `f4v2_r1v33.json`, 638 boulders, with the F4 pinch keep)

The first run (22:50Z, ringshape 3.1 + v32) is replaced. Placement moved terrace E, ravines C and E, and hull B.

**Diff: `pieces_v70_v2_placed.diff`** (17 files, sha b6791866). **It replaces 64795c56 and 691438ea.** Switch `pieces_v70` is DEFAULT OFF; PLAY_SAFE line: `set "REACH_PIECES_V70=off"`.
- It applies clean on the REFILL 27 stack (below) and on MONDAY e00f0db7.
- Ground patches are laid only when ringshape is ON (pieces.gd ground_on() follows ringshape.gd on()), so ringshape gating is in the code.

Stack, in the apply order the job gives, every step `git apply` clean:
1. 8d973774 + 895bbfae + I5 v3
2. M7
3. M7 ADD1
4. T1/F5
5. ringshape 3.1.1
6. STACKFIX 583f50c1
7. GG1 stamptri_v70 + GG1 tests
8. this diff

Picture: `R1V3_pieces.png` (the same image is in the R1V3 sheet, new section).

## What changed from 64795c56
- **Terraces (GG1 check 4 fixes).**
  - Run 112-118 m: L is capped at 45 m, so the face closes to foot out to about L + 13 m of each end taper.
  - Each terrace has a **12 m wide tank ramp** square to the face (20 m run, 7.8 deg plus the ground's own slope).
  - Two foot ramps sit at -20 and +9 m. Crossings are no more than 38 m apart.
- **Ravines (GG1 check 5 fixes).** Each is one straight 96 m cut (GG1 reads a ravine as a line; the L shape broke its floor and ramp reads).
  - Floor 4 m: GG1 reads 4.5-5.0 m, my gauge 4.1 m. Depth 2.5 m.
  - 8 m walk-in ramps at both ends. Climb-outs every 24 m on alternating sides.
- **Placement on the final ring.** The ring now holds 36,230 rocks (ridgefix with the F2 moves, plus 638 F4 boulders and 2,082 ringshape pieces), so the site finder changed:
  - Terraces get an exact footprint test against every rock, tor and ring piece.
  - Mazes go where the fewest live rocks sit.
  - Ravines stay 230 m from any gate post.
  - Ravine ground is 10 deg or flatter: on 12 deg ground a climb-out read 30.1 deg.
  - **A piece's pocket must match the pocket of its nearest R1 route.** The first pass put "terrace C" at compass 76, on B2's East Knoll Gap lanes; it is now at (1050, 1388), compass 143.
- Pocket D: its natural-step props now clash with ringshape's D texture clusters and F2's strip moves, so only 2 of the 6 are placed (ringshape already dresses that step).
- Tools: `pieces_sites.py` and `run_make.sh` take `PROPS` (the live rock set), `TORS` (the tree's ringtor tors) and `RINGSHAPE_PIECES` (default: the tree's own file).
- Gauge `tests/v70pieces/pieces_gauge.gd`:
  - TERR now checks the tank ramp square to the face (10 m of width, wraith limit 22 deg) and the run (126 m or less).
  - The wall red now plants its own body. On the new layout, the old red's extra shape on the maze body was never hit, so the red passed when it should fail. That is fixed.

## Sites (x east, z south; all in pockets B, C, E except where named)
| piece | where | pocket |
|---|---|---|
| terrace_B | (1534, -514) | B |
| terrace_C | (1050, 1388) | C |
| terrace_E | (-1042, 794) | E |
| ravine_B | (930, -642) | B |
| ravine_C | (1058, 772) | C |
| ravine_E | (-1084, 362) | E |
| hull_B (walk-under Seraph) | (1276, -1216) | B |
| hull_E (walk-under Seraph) | (-1822, 106) | E |
| maze_C | (1508, 532) | C |
| maze_D | (-1012, 1616) | D |
| plates_C | (884, 1278) | C |
| plates_E | (-894, -178) | E |
| shelf_A (low shelf, no height change) | (-288, -1646) | A |
| terrace_D props (natural step) | (-169, 1161) | D |

The placement checks ran on R1 v3.2 (`logs/place/make.log`):
- PLACE_CHECK PASS: 17 gate, post and split-mass keep-outs checked, including **Kilo (711, -462) and Hamlet (-803, 283)**. No patch is on a pad or its band, on a lane or foot strip, or on a heavy gate, and 0 routes cross a patch.
- PLACE_CHECK2 PASS: 0 rocks or ring pieces on changed ground.
- MAZE_CHECK PASS: 6 entries in one region, no shut-in pockets.
- Nothing is in a pocket A lane: shelf_A is 212 m from the nearest lane.

## Gates (cloud, Rim v4 57fd7601, all switches ON: pieces, ringshape, rockvary, ringstrip, ringvar, ringtor, ringcover; logs/)
| gate | result |
|---|---|
| **GG1** (`run_gg1.sh`, GG1_ENTRY = gg1_pieces_layer.gd, stamptri ON) | **ALL PASS**. 0 FORM, 3 POI, 4 TERRACE (runs 118/122/116 m, step 2.75, tank crossing 12 m, foot gap 38 m), 5 RAVINE (floor 4.5-5.0 m, depth 2.5, both ramp ends walkable, climb-out gap 26 m). 1 switch OFF: identical, 0 laid. **2 collision = drawn = sampler: 245,070 rays x 3 lay orders, 0 TERRAIN, 0 DRAWN, LOD seam added 0.000 m** |
| GG1 red: stamptri off + pieces bilinear (both fixes off) | **FAIL, as it should: 1,398 mismatches, max 0.619 m.** Either fix alone gives 0, so the old single red no longer fails; the red is now both off. |
| **AA1 nav** (game bake_nav + nav_walk; full stack + pieces vs full stack without them) | **PASS: 0 new failures, 0 detours over 1.5x, 0 stuck.** Foot, light, tank and Locust 16/16; survival infantry 16/16. Cells closed: soldier 3,411 (13,644 m2), wraith 4,006, scarab 6,456 |
| **Beetle row** (draft 3.1 beetle_row.py) | **PASS 12/16 from 4 sides, 0 stuck, north open on 4 bearings.** The same refused and closed bearings as without pieces (90, 112.5, 157.5 refused; 135 spawn closed), so the entries chosen are kept. Ratios: 270 goes 1.20 -> 1.57x (ravine E and terrace E sit on that side; NAVCMP counts no detour over 1.5x of base), 247.5 1.02 -> 1.17x, 45 1.08 -> 1.12x, the rest within 0.05x |
| **Y1** (props = full stack + pieces rows, height = stamped) | **ALL PASS.** 22/22 vehicle routes (44 tank + light rows), **narrowest 34 m, every gate the same as without pieces**. Foot 12/12, survival infantry 100 %, Titan Beetles 12/12. REDW and REDG fail as they should; DELTA: none broken |
| **pieces gauge ON** | **PASS**. GROUND 0.000 m; SEAM 6 skirts; HULL B/E strip 13.0 / 12.5 m at 2.2 m, 0 touches, crouch exits OK; NOINV 31,683 rays, 0 undrawn; TERR x3 and RAV x3 PASS |
| gauge reds | env off: FAIL (no node). PG_RED=convex: FAIL, 281 undrawn. PG_RED=wall: FAIL, 6 undrawn |
| **FF2 counts** (`logs/ff2/`, tri-count stand-ins = real triangles and draws for the rock kit) | Pieces ON over the full stack: **+15 MultiMesh nodes, +256,896 LOD0 triangles across the map (174 rock instances), +29 draws over the 5 cameras**. Worst camera: ring edge SW, +12 draws, +0.20 M triangles (vis + shadow). Pieces alone on today's ring: +22 draws, +0.34 M |
| drawn ground patches (gauge) | 3 x 7,696 + 3 x 2,344 = 30,120 triangles of patch mesh (skirts included); 6 of terrain_view's 32 patch slots |

Real art the cloud can't count: the 2 Seraph hulls (triangles x materials) and the 7 pelsite plates. Their draws come on top of the numbers above.

## PC owes
1. **Real-art run** of `tests/v70pieces/pieces_gauge.gd` with the env in `logs/gauge/` (expect PASS; reds env off / PG_RED=convex / PG_RED=wall FAIL), plus real triangles and draws for the Seraph and plates.
2. **Nav rebake + stamped walk-grid folder** through ringnav_v70. Inputs: `python -I tools/desert/pieces/pieces_bake_inputs.py <stack props> <height> data/v70/pieces/pieces.json <out>`.
3. **Look pass** of the 14 sites.
4. **Ringshape gating:** coded (ground follows ringshape on()). The PC confirms pieces OFF = byte-identical and ringshape OFF = no patch.
5. **Trimesh bake for the walk-under hull:** the Seraph LOD1 trimesh for hull_B and hull_E. The cloud gauge used its collision proxy, and GG1 check 6 needs it too.
- A cloud-only note: with FF2's tri-count stand-in rocks in the tree, 1 NOINV ray in maze_C read a collision 1.9 m above the drawn stand-in. Those stand-ins contain loose inner triangles. With the gauge's own stand-ins there are 0. Watch NOINV on the real-art run.
- Overlap, for Claude1 to rule: pieces' own `tri` stamp and stamptri_v70 each fix the same mismatch. Keeping stamptri alone is enough.

## Files
- `pieces_v70_v2_placed.diff`
- `pieces.json` (the placed data, also in the diff)
- `R1V3_pieces.png`
- `logs/gauge/` (on + 3 reds)
- `logs/gg1/` (run.log, red, patches.json)
- `logs/nav/` (pieces vs stack base, Beetle rows)
- `logs/y1/` (pieces, base)
- `logs/ff2/` (table, arm JSONs, runner with the pieces arm, count script with the pieces hook; both cloud only)
- `logs/place/` (make.log, sites.json, pic.py)
