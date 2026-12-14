# tilecap_v70: cap the desert ground-collision shape cache (R2H / R3_17 caps, Claude1 GO 16:47Z; cloud thread "Clear red items", 17:08Z 14 Dec)
Diff: tilecap_v70_on_fec5a422.diff (sha 01559157). Applies on plain fec5a422 (checked) and on the red-thread chain (entry 13). It is independent of sharecap_v70.
Files: fps/v70/tilecap/tilecap.gd (new), data/v70/tilecap.json (flag true, cap 256, batch 32), fps/v66/desert/terrain_collide.gd (2 hook lines + preload), data/v70/swreg.json (entry), tests/v70tilecap/.
Default ON. PLAY_SAFE line: set REACH_TILECAP_V70=off  (off = never evicted, as before).

## What it does
terrain_collide.gd _shape_cache keeps the HeightMapShape3D of every 128 m tile ever built, so a body coming back reuses it. Only a ground stamp evicted entries. Fast fliers (Dragonfly, Cicada) change tile 10-16 times per 10 s (Beetle thread data), so the cache grew about 200 tiles a minute, at ~20 KB each.
ON: the cache keeps every LIVE tile's shape (never evicted while in use) plus at most 256 idle shapes, least recently used first. The check runs once per 32 new shapes. A tile built again after eviction gets the same heights from the sampler, exactly as after the stamp path's own eviction.

## Checks
- Gauge tests/v70tilecap/run.sh: the real terrain_collide on the real sampler, one body walking a 20 x 20 tile snake (1,171 builds).
  - ON PASS: T1 cache peak 302, within live + cap + batch. T2 a revisited tile reuses the same shape object. T3 an evicted tile rebuilds with identical heights (in the cloud the stand-in height file is flat, so T3 is weak there; the PC row covers it).
  - RED REACH_TILECAP_V70=off: T1 FAIL (peak 484, nothing evicted).
  - logs/gauge_ON.txt, gauge_RED_off.txt.
- Goldens A/B (data flag on vs off): 6/6 dumps byte-identical (logs/golden_on.txt, golden_off.txt).
- Host + 1 steady joiner, survival (SURVIVAL_JOIN.bat env), sharecap_v70 applied in both arms, ~10 min (t 590 s):

| arm | tile cache | static MB |
|---|---|---|
| ON | 452 (live 177) | 571.7 |
| OFF | 1,294 (live 184) | 586.4 |

  ON is 14.7 MB lower and the cache is bounded. Logs: logs/pair_sc_tcon.txt, pair_sc_tcoff.txt.
- Host alone, sharecap applied, t 444 s: ON cache 417, static 562.0 MB. OFF cache 1,291, static 577.3 MB.
- Host alone, no sharecap, t 505 s: ON 562.6 MB, OFF 579.2 MB.
- The rest of the static growth (~0.09 MB/s in both arms over 10 min) tracks object growth (+2.7k objects as waves arrive). It is not the tile cache.

## Not done (follow-up idea, needs a word)
Tile CHURN, a CPU cost rather than memory: about 1,300 tile builds a minute under bombers flying 1 km up (Beetle thread data). Skipping the ground ring for watched bodies far above the ground would remove most of it. That changes when a diving craft first gets collision, so it is not in this late diff.
## Owed
A PC row: the same A/B on the real height file (T3 with real heights), and a frame row (a rebuild costs ~3.5 ms per tile in the cloud; with the cap, more rebuilds only on revisits more than 256 idle tiles back).
Harness diff (tests only, PSMEM tile columns in tests/v70lanreh/lr.gd): psmem_tile_columns_tests_only.diff (sha c99a83d7).
