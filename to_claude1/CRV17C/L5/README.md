# CRV17C L5: rock repetition audit, baseline for the terrain-feel redo (cloud, 13 Dec ~18:45Z). Fiction: a video game.
Read from the data the game loads (props.json, desert_map.json, cover_plan.json) and the placement code (desert_game_node.gd `_rocks` / `_rock_cells`) on 8d973774 + v3 (no stack change touches rocks). Demo ground = Rim ON, so data/v67/desertrim is the one that ships; the old v66 desert is shown for comparison. Numbers are measured from the files, except the route distance (marked estimate). Script: audit.py (python3 + numpy), full output: out.txt.

## Baseline table (Rim ON / old desert)
| Measure | Rim (ships) | old desert |
|---|---|---|
| 3D rocks placed | 27,527 | 24,617 |
| Distinct rock meshes | 9 | 9 |
| Share of the 3 boulder meshes (sail 46 %, cleat 26 %, table 26 %) | **97.6 %** | 98.6 % |
| Effective distinct meshes (entropy) | **3.3** | 3.1 |
| Outcrops + cliffs (6 meshes) | 665 (2.4 %) | 349 |
| Yaw spread | full circle, near uniform (12 bins 2,217-2,402) | same |
| Pitch / roll tilt | **none** (yaw-only transform) | none |
| Scale variation | **none** (scale 1.0; one size per mesh) | none |
| Nearest rock: median / p10 / p90 | 6.5 / 2.4 / 14.2 m | 6.6 / 2.4 / 14.2 m |
| Same mesh within 10 m | **40 %** of rocks | 41 % |
| Copied clusters (same 3-neighbour layout, 0.5 m) | 2 rocks (0.01 %): no stamp or tile | 6 (0.02 %) |
| Pattern period (2D spectrum of a 10 m density map) | no peak: top 20 frequencies under 2 km hold 0.15 % of the power | 0.14 % |
| Cover-plan boulder clusters | 5,627 clusters of 3-6 rocks (median 5) | 5,263 (median 5) |
| Distance to routes, ESTIMATE (22 routes as straight lines POI to POI) | median 693 m; 572 rocks (2.1 %) within 5 m, 2,240 within 20 m | median 1,020 m; 317 within 5 m |

## What makes it look repetitive (from the numbers)
1. **Three meshes at one fixed size are almost every rock.** 97.6 % of the rocks are 3 boulders, each always the same size, always upright. Yaw is the only variation. With a 6.5 m spacing, a player usually sees the same boulder 2-4 times in one view (40 % have a same-mesh twin within 10 m).
2. **Same cluster recipe everywhere.** 5,627 clusters of 3-6 boulders with the same size range read as "the same little group" repeated across the map.
3. **No tiling or stamp.** Positions are not periodic (no spectral peak, no copied layouts). Fixing placement patterns is not needed; fixing variety per rock is.
4. Big shapes are rare: outcrops and cliffs are 2.4 %, so the far view has few landmarks between the boulder fields.
5. Routes (estimate): ~2 % of rocks sit within 5 m of a straight POI-to-POI line. The real routes bend, so check that on the route polylines before acting.

## Cheap levers for the redo (suggestions, not done)
- Per-instance scale 0.7-1.4 and tilt up to ~8 deg in the transform: free in a MultiMesh (no new meshes, same draw calls).
- Mix the outcrop/cliff meshes into clusters (1 in 10) and vary cluster size (2-12).
- 2-3 more boulder meshes (Astra kit variants or damage/decimate of the existing ones, per the art rule) would move effective meshes from 3.3 to about 5-6.
