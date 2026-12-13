# Backlog F3 (tacmap3d.gd:940, the map sorts candidates on every update): CONFIRMED as a cost, but it is the clump loop, not the sort. Patched (tacsort_v70). Fiction: a video game.
Cloud, Godot 4.7.2 headless, 13 Dec. Base 8d973774 (+ CRV17 stack; no CRV17 patch touches tacmap3d.gd). Nothing pushed. `F3_tacsort_v70_on_8d973774.diff` applies clean on 8d973774.

## Diagnosis (measured, cloud CPU)
`_update_units` runs every frame while the tac map is open. sort_custom on N vehicles is cheap. The DECLUTTER clump then tests every candidate
against every kept vehicle (O(N x K)). Old code per frame: N=30 0.19 ms, N=60 0.73 ms, N=120 2.8 ms, N=300 15.9 ms.

## Fix (switch tacsort_v70, default ON in data/v70/tacsort.json; env REACH_TACSORT_V70=off wins)
The clump moved into `static func clump()` (same rule; OFF = the old loop verbatim). On: kept vehicles go into a screen grid per side, cell = the
largest possible overlap distance (2 x max r x clump_overlap), so a candidate only tests the 3 x 3 cells round it and takes the EARLIEST kept
one that overlaps: the same pick as the full scan. New per frame: N=30 0.10 ms, N=60 0.20 ms, N=120 0.44 ms, N=300 1.17 ms.
Map output unchanged. PLAY_SAFE: `set REACH_TACSORT_V70=off`.

## Gauge tests/v70tacsort/ri_tacsort.gd (real TacMap3D.clump)
| Row | ON | RED env=off |
|---|---|---|
| SAME: 300 random sets (N 1..300, off-screen, above-floor, radii 2..120 px), kept + n + pairs equal to the old scan | PASS (0 of 300 differ, 16,292 folds) | PASS |
| FAST: N=120 under 1.0 ms a frame | PASS 0.44 ms | **FAIL** 2.82 ms |
Not measured: real vehicle counts with the map open in a desert match (PC/laptop). Timing is cloud CPU, not an official perf number.
