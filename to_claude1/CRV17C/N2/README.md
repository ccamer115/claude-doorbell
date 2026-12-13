# CRV17C N2 (MONDAY, not for the 13 Dec cut): rockfade_v70, boulders no longer pop in (L4 option a)
Claude2, cloud, 13 Dec 2026. Fiction: a video game. Source and gauge only.

## Apply
On 8d973774 + main 895bbfae + I5 v3: `N2_rockfade_v70_MONDAY_on_v3_main895.diff` applies clean. With M7 rockvary also applied, use `git apply --3way` after M7: it merges with no conflict, and both gauges were run on that tree (runs.txt).
4 files: data/v70/rockfade.json (ON), fps/v70/rockfade/rockfade.gd (reader), fps/v66/desert/desert_game_node.gd `_rock_cells` (+17/-1), and tests/v70rockfade/ri_rockfade.gd (gauge).
PLAY_SAFE.bat line: `set "REACH_ROCKFADE_V70=off"`.

## What changes (boulders only; outcrops and cliffs, rock spots, rock count and collision bodies are untouched)
- Boulder kinds get **256 m cells** (data cell_m) instead of the 2,048 m rockcell_m.
- Each boulder batch's range end = **900 m + half the batch box's diagonal + the fade margin**. Godot 4.7.2 measures from the box centre, so no boulder within 900 m of the camera is ever culled. The box is worked out from the rocks' spots, each grown by the mesh's full diagonal, so it also covers M7's per-rock size, tilt and sink. (A first version took the box from the transform line. M7 skips that line with `continue`, so the box came out empty and NEAREST fell to 751 m. That was caught on the M7 + N2 tree and fixed.)
- **Fade mode SELF** over fade_margin_m (100 m): the far edge dissolves instead of switching.
- OFF: the exact old path (2,048 m cells, 900/50 range, no fade). The only extra is an unused local.

## Gauge (tests/v70rockfade/ri_rockfade.gd; godot --headless --path . -s res://tests/v70rockfade/ri_rockfade.gd)
It builds every rock batch with the game's own `_rock_cells` from the shipped placement (manifest-size boxes stand in for the art), then applies Godot 4.7.2's draw-range rule at 300 seeded player spots.
| row | ON | red REACH_ROCKFADE_V70=off |
|---|---|---|
| ROCKS (instances = placed) | 24,617 = 24,617 | same |
| NEAREST boulder not fully drawn | **905 m** (want >= 900) | **4 m** FAIL |
| MISS50 (boulders within 50 m not drawn) | **0 of 1,815** | **752 of 1,815** FAIL |
| LOD0 (farthest boulder at full detail, in the batch holding the camera) | **127 m** | **1,936 m** FAIL |
| DRAWS (ranged batches in range per spot, all directions) | **159** (0-500 m 32, 500-1000 m 84, 1000-1500 m 43) | 1.8 |
Result: ON **PASS**, off **FAIL**. The same on v3 + main + M7 + N2.
The draws are in range, not per frame: the frustum is not modelled, and a 90 degree view sees roughly a quarter to a third of them. That makes **~40-55 boulder draws per frame**, against the 2,000 ceiling. The batches are smaller, so each costs less.

## Owed on the PC (Costa's eye + numbers)
1. Walk and fly the desert ON vs OFF. Do boulders still appear "out of nowhere"? Is the far fade edge visible? Fade SELF may show dithering at 1 km (`fade_margin_m` is the knob).
2. A frame-time row ON vs OFF on the same walk (perf gate, pck vs pck). Fade SELF costs only inside the margin band.
3. Values are guesses: cell_m 256, base_end_m 900, fade_margin_m 100.
