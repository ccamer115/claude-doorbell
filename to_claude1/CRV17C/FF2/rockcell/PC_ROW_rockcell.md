# PC row spec: rockcell_v70 candidates vs N2 (REFILL 24). Run on the PC, Rim ON (V68 bats), same build for every arm. Fiction: a video game.

## Build
v3 + M7 + M7_ADD1 + N2 (`git apply --3way` after M7), then `ROCKCELL_rockcell_v70_on_v3_M7_ADD1_N2.diff`. On a stack with ringvar/ringshape (F3/RS), `_rock_cells_of` takes `rv`: keep `var small := rv or ...` and add the two rockcell lines under it (see README).

## Arms (env only; data flags unchanged, rockcell_v70 false)
| arm | env |
|---|---|
| TODAY | REACH_ROCKFADE_V70=off REACH_ROCKCELL_V70=off |
| N2 (control) | REACH_ROCKFADE_V70=on REACH_ROCKCELL_V70=off |
| C512 (cand 1) | REACH_ROCKCELL_V70=c512 (wins over N2 for boulder kinds) |
| C1024 (cand 2) | REACH_ROCKCELL_V70=c1024 |
Run each arm twice: today's rocks, then the ALL stack (ringshape + ringvar + ringstrip + ringtor + F4 ON).

## Rows (each arm, same perf_game walk and the 5 FF2 cameras in tool/cams.json)
1. **Rock draws, worst view:** Performance RENDER_TOTAL_DRAW_CALLS_IN_FRAME with rocks minus with rocks hidden (or the RockCell_* count from the FF2 tool). Pass: 600 or fewer.
2. **Frame time:** p50 and p99 ms over the walk, pck vs pck. Pass: inside the hold (reference 1412 pck ~11.1 ms; no arm more than the hold above TODAY).
3. **Triangles:** RENDER_TOTAL_PRIMITIVES_IN_FRAME, worst view. Report only, no bar (the cloud's LOD0 upper bounds are in ROCKCELL_TABLE.md).
4. **Pop meter:** fly the 0.8 -> 1.6 km band out from Anvil at 30 m/s, two passes, and record a clip. Count the boulders that appear or vanish in one frame with no dither, by eye or by frame difference (pixels that change from sky/ground to rock in one frame inside the 0.9-1.6 km band). Pass: no worse than N2. Expected: each rock fades on its own over 60 m or more (cand 1/2), against N2's whole-cell fade (about 5 rocks a cell).
5. **Look check:** a still at 300 m and at 1 km, C512 against N2, for the rock colour, normal and shadow. The fade shader copies the kit material's albedo, normal, roughness, metallic and AO only; UV scale, detail and vertex colour are not copied. Rock shadows must show (the cloud gauge checks this; it was broken before the fix).
6. **Gauge:** `tests/v70rockcell/ri_rockcell.gd` on the PC renderer: PASS; red `REACH_ROCKCELL_CONTROL=lightcam` FAIL on RC-4.

## Cloud expectation (ALL set, worst view; ROCKCELL_TABLE.md)
TODAY 149 draws / 17.4 M tris (but nothing drawn near Anvil); N2 416 / 6.5 M; C512 282 / 10.1 M; C1024 256 / 21.4 M. With palette K=5: C512 195 draws. All arms are under 600 draws.
