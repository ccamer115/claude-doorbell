# CRV17C F7: long soldier rays (> 48 m) visit every soldier. CONFIRMED and patched (longray_v70)
Claude2 cloud, Godot 4.7.2 headless, 13 Dec 2026 ~17:45Z. Base main 8d973774. Nothing pushed. Fiction: a video game.
`F7_longray_v70_on_8d973774.diff` applies clean on 8d973774 (git apply --check).

## Diagnosis (source)
The review's line (director.gd:954) has moved. The code is fps/soldier_draw/soldier_hits.gd `_candidates()`. Every director shot, bolt step and
aim ray that includes the hit layer goes through SoldierHits.ray(). A ray shorter than GRID_MAX_M (48 m) uses the 8 m broadphase grid, but a
longer one (hitscan shots, aim rays) returns the WHOLE soldier list. Each list entry then pays is_instance_valid, is_inside_tree, global_position
and a sphere test: O(N) per long ray. The segment is clipped to the world hit first, so only rays with a long clear path pay this.

## Fix (switch longray_v70, default ON in data/v70/longray.json; env REACH_LONGRAY_V70=off wins = the old list walk; reader fps/v70/longray/longray.gd, cached)
- A long ray takes the soldiers of every OCCUPIED grid cell whose centre lies within REACH + MOVE_MARGIN + half a cell diagonal of the ray (2D).
  This is a conservative superset of what the sphere test can accept, so the answers are the same.
- Squads cluster, so the occupied cells are few. The cost is O(occupied cells), not O(soldiers).
- The grid is the same one short rays already build once per physics tick. If a soldier was registered or removed since that build, the long
  path rebuilds it, because the old list walk always saw the live list.
- stats.longray_rays and stats.longray_cands count the long rays and their candidates.

## Gauge tests/v70longray/ri_longray.gd (headless, logic and CPU only)
200 stand-in soldiers with 10 boxes each, in 25 squads of 8, through the real SoldierHits registry. 2,000 seeded rays of 60-400 m, a third aimed at
a soldier. Every ray runs with the arm's setting AND with the list walk, and the answers must be identical.
PASS = 2,000/2,000 identical AND mean candidates under 25 % of the soldiers.

| Run | Same answers | Candidates per long ray | us per ray (arm / list walk) | Verdict |
|---|---|---|---|---|
| ON, 1.2 km field | 2000/2000 (81 hits) | 0.8 of 200 (0.4 %) | 31.8 / 68.7 | PASS |
| RED env off, 1.2 km | 2000/2000 | 200 of 200 | 76.3 / 73.2 | FAIL (as it must) |
| ON, 300 m field (dense, `--field=150`) | 2000/2000 (437 hits) | 5.7 of 200 (2.8 %) | 61.7 / 91.6 | PASS |
| RED env off, 300 m | 2000/2000 | 200 of 200 | 112.1 / 100.6 | FAIL (as it must) |
Times include the world intersect_ray (an empty world here). They are measured on a cloud CPU and come from a synthetic stand-in, so they are not a game number.
In the game, the saving per long ray is roughly (N soldiers x ~0.2 us) minus the cell scan, where N is the number of soldiers. A PC perf row would give the real figure.

## Notes
- The same Bresenham-free corridor could also serve shape() (line ~207 walks every soldier too). Not changed here, because it was not part of F7.
- If a soldier is swapped within one tick (one leaves and one joins, so the list size is unchanged), the grid can miss the newcomer for that tick. Short rays already behave this way. It costs at most one tick, and MOVE_MARGIN covers movement.
