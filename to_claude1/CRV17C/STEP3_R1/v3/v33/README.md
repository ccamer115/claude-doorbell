# STEP3_R1 v33: REFILL 30 F2/F4 side + 60 m vehicle-pinch keep. Claude2 cloud, 13 Dec ~22:30Z. Fiction: a video game.
Base: R1 v3.2 (routes 2db1053a) + ringshape draft 3.1 (2,042 pieces, diff 360cbdc3). Everything stays DEFAULT OFF. **Use v33/, not v32/.**
The ringshape thread folds `pieces_d31_clumped.json` (condition 4) into its draft 3.1.x, and these F2/F4 files into the final R1V3 table.

## What changed from v32
1. **60 m pinch keep (coordinator 21:34Z).** f4v2.py and ringstrip_v3.py take `--pinch_keep 60` (the default), read from the 22 vehicle-route pinches in R1 routes.json; foot slots are not counted. The 5-boulder D2-foot clump that narrowed D1-safer (-289.8, 997.0) from 47 m to 32 m is gone. **F4 rocks within 60 m of any vehicle pinch: 0** (closest 60.4 m, edge to centre).
2. **Condition 4: teal texture carpets clumped** (`tools/texclump.py`). Pockets D (west of the south butte and south of it) and C (SE canyon) had 552 evenly spread outcrop pieces. Now they form **136 clumps of 2-6** (20 of 2, 31 of 3, 40 of 4, 30 of 5, 15 of 6). **Open ground between neighbouring clumps is at least 16 m** (median 17 m); clump radius median 19 m.
   - 533 pieces kept, 19 dropped (no legal slot). Pieces moved a median of 27 m, at most 70 m.
   - Meshes are unchanged: stair and saddle outcrops are in both pockets' palettes. Each piece keeps its own size, tilt and turn (rv).
   - Every moved piece keeps every keep its old spot met: vehicle lane 14 m, foot strip 3 m, Beetle paths and lines 40 m, vehicle pinch 60 m, entries 150 m, heavy gates. Where the old spot was already inside a keep, the new spot is no closer. No piece overlaps a non-texture piece.
   - Picture: `texclump_before_after.png`. Pockets B and E texture is untouched; it is already sparse.
   - Moved pieces carry `"clump30": 1`, an info key that the ringshape thread can strip.
3. **Condition 3: Beetle keep 40 m on all 16 survival lines** (`--beetle_keep 40`, was 24 m) plus the 40 m keep on the beetle_paths_v32 lines. F2 and F4 were rerun against the clumped pieces.

## Results (v33, no-spokes)
| row | v33 | v32 |
|---|---|---|
| F2 moved / clumps | 744 / 199 | 737 / 204 |
| F2 closest to a survival Beetle line | 43.9 m | (24 m keep) |
| F4 clumps / boulders | 206 / **638** (414 cleat, 140 sail, 84 table) | 213 / 657 |
| F4 extra triangles at full detail | +733,392 | +754,776 |
| F4 closest: Beetle line / Beetle path / entry / vehicle pinch | 40.7 / 40.1 / 150.5 / 60.4 m | 25.6* / 40.1 / 150.5 / 37 m |
| rocks in 28 m vehicle corridors (r1check_v33.py) | 18 (today 74) | 17 |
| rocks on 6 m foot strips | 27 | 26 |
| foot hops over 54 m (F4 on) | 8.8 %, p90 47 m | 7.8 %, p90 34 m |
*v32 used the 24 m survival-line keep.

## Condition 3 (F2/F4 side): survival Beetle lines crossing rock (`tools/cond3_cross.py`)
The tool walks each of the 16 straight lines (r 475 -> 160 m) every 0.5 m along the centre line, like AA1's grid walk. It counts a body as crossed when the line enters its turned footprint grown by 1.5 m.
- **Crossings of NEW pieces: 0.** That covers F4 boulders, F2 moved rocks and clumped texture pieces. Ringshape draft 3.1 pieces: 0 too (the ringshape thread owns that row).
- **OLD rocks crossed: 9 bodies on 5 lines.** All are today's boulders that F2 did not move. This is the list for the tracker:

| bearing | r (m) | prop | mesh | x, z |
|---|---|---|---|---|
| 135 | 345 | 10337 | boulder_table | 239.8, 243.2 |
| 135 | 336 | 10338 | boulder_cleat | 237.4, 235.4 |
| 157.5 | 370 | 10259 | boulder_sail | 139.6, 338.1 |
| 157.5 | 355 | 10255 | boulder_sail | 137.8, 324.6 |
| 180 | 466 | 26115 | boulder_cleat | -0.1, 462.8 |
| 180 | 464 | 26118 | boulder_cleat | -1.5, 461.1 |
| 202.5 | 427 | 19289 | boulder_sail | -160.2, 396.5 |
| 202.5 | 353 | 10992 | boulder_sail | -132.5, 326.8 |
| 292.5 | 351 | 17625 | boulder_sail | -323.3, -130.3 |

- AA1's grid also flags **315 deg at (-315, -315)**. The nearest body there is prop 14670 (boulder_sail), 3 m off the centre line, which the nav cell grows into. That makes 10, matching AA1's "obstacles crossed 10".
- With a 12 m Beetle half width instead of the centre line, 32 old bodies sit on 10 lines, and still 0 new ones (`--beetle_half_m 12`).
- Prop numbers index `data/v68/ridgefix/props.json`.

## Commands (tree = v3 worktree, height = Rim v4 57fd7601)
```
python3 -I tools/texclump.py pieces_d31.json routes_r1v32.json beetle_paths_v32.json entries_aa1.json pieces_d31_clumped.json --gap_m 16
python3 -I tools/ringstrip_v3.py --tree <tree> --height height_2m.r16 --lanes lanes_r1v32.json --gates routes_r1v32.json --extra_props pieces_d31_clumped.json --entries entries_aa1.json --beetle_paths beetle_paths_v32.json --path_keep 40 --beetle_keep 40 --no_spokes --out moves_r1v33_nospokes.json
python3 -I tools/f4v2.py --tree <tree> --height height_2m.r16 --routes routes_r1v32.json --moves moves_r1v33_nospokes.json --extra_props pieces_d31_clumped.json --entries entries_aa1.json --beetle_paths beetle_paths_v32.json --path_keep 40 --beetle_keep 40 --out f4v2_r1v33.json
python3 -I tools/cond3_cross.py <tree> moves_r1v33_nospokes.json pieces_d31_clumped.json f4v2_r1v33.json cond3_cross_v33.json
python3 r1check_v33.py      # needs the today+ring pkl from step 3 (/tmp/t1/today/ring.pkl) for its first row
```
Owed: Y1, AA1 and FF2 counts on the folded stack. The ringshape thread reruns those for the final table, per REFILL 30.

## Files
pieces_d31.json (draft 3.1 input), **pieces_d31_clumped.json**, **moves_r1v33_nospokes.json** (+ .pkl), **f4v2_r1v33.json**, cond3_cross_v33.json/.out, r1check_v33.json/.py, texclump.out, f2.out, f4.out, texclump_before_after.png, routes/lanes/beetle inputs, tools/.
