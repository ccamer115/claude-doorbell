# CRV17C GG1: height-patch gauge harness (REFILL 23). Claude2 cloud, 13 Dec 2026 ~21:35Z. Fiction: a video game.

Thread count: 1. No .r16 or .bin files are synced here (the stamped height is 72 MB and stays in cloud scratch).

## Result in short
- **Harness built: 8 checks (0-7). Each one has a red, and every red failed as it should.** The sample run on a synthetic terrace (pocket E) plus a ravine (pocket C) gives **ALL PASS** (`runs/`).
- **Finding: a ground patch's sampler height leaves its collision by up to 0.60 m today (gsweep TERRAIN mismatches).**
  - `Terrain.height_at` adds the patch's own bilinear grid to the base triangle. The collision tiles and the drawn patch mesh use the 2 m triangles of the patched nodes. Wherever a patch bends inside a 2 m cell (terrace ramp corners, trench walls), the two disagree.
  - On the synthetic sample: 518 of 160,418 rays mismatched, the worst by 0.602 m. Soldiers' floor walk, picking and anything else that reads `height_at` would stand up to 0.6 m off the ground you collide with.
  - This also applies to today's crash-crater patches (groundstamp_v66).
  - **Fix: `GG1_STAMPTRI_v70.diff`, switch `stamptri_v70`, ON in data, env `REACH_STAMPTRI_V70=off` = the old sum.** Inside a patch, `height_at` now reads the patched nodes on the sampler's own diagonal, which is exactly the collision surface. Off the patches nothing changes.
  - With it: 0 TERRAIN mismatches and 0 DRAWN mismatches in all 3 lay orders. Red (env off): 518 mismatches, FAIL.
- **Ringshape draft 3 (29d53776) has no height patches.** It is props only. Its ground hash over the whole 2.1 km ring, sampled every 2 m plus the full node bytes, is identical with the ringshape, ringtor and rockvary switches off, with them on, and on the base tree (e297f452). So checks 2-5 don't apply to it, and its nav (check 7) is the AA1 run in RINGSHAPE/draft3.
- **DD1 has not shipped a height diff yet** (CRV17C/DD1 has terrace_spots.json and pieces.json only). When it lands, run it with `run_gg1.sh` (below).

## The patch format the harness reads
The patches are the game's own groundstamp_v66 patches (`sim/v66/desert/terrain.gd stamp()`). A patches JSON looks like this:
`{"patches": [{"id", "kind": "terrace"|"ravine", "pocket"?, "origin": [x, z], "yaw", "dx", "dz"?, "cols", "rows", "dh": [...]}], "crossings"?: [{"x", "z", "r_m"}], "stairs"?: [{"x", "z", "kind": "foot"|"tank"}]}`
- If the real layer reads its own data file, point `GG1_ENTRY` at its script. Its static `apply()` must lay the patches with `Terrain.stamp` only when ringshape is on. Also export the same patches as this JSON for checks 0/3/4/5/7.
- The default `GG1_ENTRY` is `tests/v70gg1/gg1_standin_layer.gd`, which reads `GG1_PATCHES`.
- **Rule for authors:** keep `dx = dz = 2 m`, the corner node on the 2 m grid, yaw at a multiple of 90 deg, and every edge row and column at dh 0. Then collision = drawn = sampler, and the patch adds no LOD seam.

## Checks
| # | check | how | red, seen failing |
|---|---|---|---|
| 0 | FORM | every patch edge ring dh <= 1 cm (otherwise the drawn patch mesh and the cut-away base ground show a crack at every LOD); grid alignment reported; <= 32 patches (terrain_view draws at most 32, shared with crash craters) | `red_c0_seam` (plateau runs to the edge, 2.75 m): FAIL |
| 1 | ground byte-identical with the ringshape switch OFF | Godot `gg1_ground.gd -- off`: `apply()` with `REACH_RINGSHAPE_V70=off`. The node bytes, far bytes and `height_at` every 1 m over each footprint (+4 m) hash the same before and after; no stamp is laid; the resolved height file's sha equals the base (57fd7601 here) | `GG1_CONTROL=ignore_switch`: hash 3563c740 -> 697bdc73, 2 laid, FAIL |
| 2 | drawn = collision = sampler, LOD seams | Godot `gg1_ground.gd -- on before\|after\|cached`: REAL `terrain_collide.gd` tiles (watched bodies at each footprint), REAL `terrain_view._patch_mesh` triangles, and `Terrain.height_at`, on a 0.5 m grid, with gsweep's 5 cm rule. Seams: the patch edge against the base ground drawn at LOD 2/4/8/16/32/64 m; the gap the patch ADDS must be <= 5 cm (today's LOD error at the same spots is listed separately) | `REACH_STAMPTRI_V70=off`: 518 TERRAIN mismatches, max 0.60 m. `red_g2_offgrid` (yaw 30 deg, dx 1 m): 985 DRAWN mismatches, max 0.56 m. Both FAIL |
| 3 | no patch in a POI pad or its outer band | every node with \|dh\| > 1 cm is at least pad_m + 200 m from each POI (200 m = gen_height's pad blend) | `red_c3_poi` (226 m from Salt Pan, pad 250): FAIL |
| 4 | terraces | the step line = cells the patch closes to foot (soldier 38 deg), merged across gaps <= 16 m. Step = the patch's own rise 4 m either side (75th percentile), 2.5-3.0 m. Run <= ~120 m (+5 %). Foot crossings (ramp gaps, foot-slope ends, declared stairs) every <= 60 m. >= 1 tank crossing (wraith 22 deg over >= 10 m). <= 2 per pocket, pockets B/C/E only | `red_c4_terrace` (4 m step, 188 m run, no ramps): FAIL on all 4 |
| 5 | ravine | depth (the patch's own dig) 2-3 m; floor 4-8 m; walk-in ramps at both ends (foot slope along the line); a climb-out (one side at foot slope) every <= 40 m; one per pocket, B/C/E only; no cut inside an R1 vehicle tube (+-30 m) except within a mapped crossing or barrier (patches JSON `crossings`, or `crossings`/`barriers` in routes.json); never a heavy gate (design width / 2 + 10 m); never a pocket A lane | `red_c5_ravine` (4 m deep, 0.5 m floor, no climb-outs, across C1/C2 lanes): FAIL |
| 6 | walk-under hull | Godot `gg1_hull.gd`: every collision shape is a trimesh; a 2.2 m clear strip runs under the piece to open air on 2 opposite sides; crouch spots (1.3-2.2 m) all join stand or open air; the collision ceiling equals the drawn underside within 5 cm (no invisible wall). Real piece: `GG1_HULL=res://... GG1_HULL_XFORM=x,y,z,yaw,pitch,roll` (needs the PC's LOD1 trimesh bake) | `red_convex`: not trimesh, 0 stand, 4,224 ceiling mismatches, FAIL. `red_low` (ridge 2.0 m): no walk-through, FAIL |
| 7 | survival waves still reach Anvil | AA1 `nav_check.sh` (game bake_nav + nav_desert walker) on the STAMPED height (`gg1.py --write-r16`, node_h_stamped = what tiles and the stamped nav grid hold) vs the AA1 base walk | `red_c7_ringwall` (20 m berm on the 1,000 m circle): 76 new failures, FAIL |

**Sample run** (`runs/`, synthetic terrace E (-1086, 450) plus ravine C (545, 778), stamptri ON):
- 0, 3, 4 and 5 PASS:
  - Terrace: step 2.75 m, run 116 m, foot gap max 34 m, tank crossing 12 m.
  - Ravine: depth 2.5 m, floor 4.5-6.5 m, ramps at both ends, climb-out gap max 26 m.
- 1 PASS.
- 2 PASS in all 3 lay orders: 0/0 mismatches, seam added 0.
- 6 PASS: stand 132 m², crouch 96 m², walk-through.
- 7 PASS: 0 new failures vs base. Survival infantry 16/16.

## Run it (one command)
```
TREE=<tree with GG1_STAMPTRI_v70.diff + GG1_TESTS.diff (+ bake_nav DESERT_PROPS_IN)> HEIGHT=<real height_2m.r16> \
GODOT=<godot 4.7.2> ROUTES=CRV17C/R1/routes.json AA1=<dir with AA1 tool + base/walk.json> [GG1_ENTRY=res://<real layer>.gd] [HULL=1] \
  tool/run_gg1.sh <patches.json> <scratch out>
```
- Total time is about 6 min: data 10 s, ground 4 x ~40 s, nav ~3 min.
- `SKIP_NAV=1` skips check 7.
- The tree's `data/v67/desertrim/height_2m.r16` must be the same height file (the cloud uses Rim v4 57fd7601 as a stand-in for ridgefix 5e9edd82).
- The synthetic sample and reds: `python3 -I tool/mk_synth.py --routes R1/routes.json --map data/v68/ridgefix/desert_map.json --out synth/`. `red_c7_ringwall.json` is in `synth/`.

## Files
- `GG1_STAMPTRI_v70.diff`: terrain.gd plus the desert.json switch. This is a game change, ON in data with an env=off red.
- `GG1_TESTS.diff`: tests/v70gg1 (gg1_ground.gd, gg1_hull.gd, gg1_standin_layer.gd) and tests/v70navcheck/nav_walk.gd (AA1's walker). Test code only.
- `GG1_bake_nav_PROPS_IN_same_as_T1F4.diff`: the same 2 lines the T1/F4 diff adds to bake_nav.py. Skip it when F4 is applied.
- All three apply clean on the q2 cut tree (79967f4c + N1 + I3 + M6).
- `tool/`: gg1.py, mk_synth.py, run_gg1.sh.
- `synth/`: the sample and red patch files.
- `runs/`, `reds/`, `draft3/`: logs and JSON.

## Limits (measured vs guessed)
- **Measured:** every number above, run on the cloud with Rim v4 heights.
- **Guessed:**
  - The tank-crossing width (10 m = 2 x wraith radius + 1).
  - The crouch line (1.3 m, from DD1's guess).
  - The POI band (200 m, from gen_height's blend).
  - The terrace step taken as the 75th percentile (taper ends are lower by design).
- **gsweep itself** (the full game boot over the 12 km map) was not run in the cloud. Check 2 uses gsweep's rule (5 cm, DesTile hit vs sampler) on the real tile builder, and adds the drawn mesh. Running gsweep with `GS_BOX` over each patch on the PC is the final confirmation.
- **Check 6 ran on a synthetic A-frame only**, because there is no Seraph art in the cloud. The real lean-to needs the PC's LOD1 trimesh. A trimesh wound the wrong way shows up as ceiling mismatches.
