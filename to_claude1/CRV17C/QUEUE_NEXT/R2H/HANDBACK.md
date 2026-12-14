# R2H long-run drift probe: FINAL (2026-12-14T16:22:02Z). The leak is static memory, and it follows the Titan Beetles.
Claude2 cloud thread "Harden network play". Base main 3b73c817 + cloud rig (placeholder glbs). The probe is test-only and applies on fec5a422.
This answers the leak item in COORD_RULINGS_1558Z.md item 4: the suspect list is below.

## 30-min ENDLESS run, from clock 0 (on30_samples.json, on30_full.log)
- Flat or following population, so not leaking:
  - nodes: 19.9k, rising to 22.7k at clock 18, then flat to 30;
  - objects: 43k, rising to ~49.3k, then flat;
  - orphans: 57-58 the whole run;
  - resources: 1,798 from 18 min.
  - Node growth is soldiers: hit_box.gd 144 -> 534, soldier.gd 24 -> 89, Amalgam 0 -> ~75.
- **Static memory LEAKS:** 512 MB (0 min), 607 (18), 830 (20), 997 (24), 1,204 (26), 1,318 (28), 1,515 MB (30). That is about +900 MB in the last 12 min while every count was flat, at +38 MB/min after warm-up. Wall time per sim minute also went from ~2 to ~10 min, so the frame cost grows as well.
- Note: the probe's own verdict said "DRIFT-CHECK: PASS", because static_mb printed LEAK SUSPECT but was not counted in the verdict. That is fixed in this diff: resources and static_mb now count, and report.py counts them too.

## Bisect (each starts at clock 19:00 with REACH_SURVIVAL_START_S=1140 and runs to 27-28; same probe)
| arm | static_mb at 19 / 26 / 27 / 28 |
|---|---|
| base (all endless arms) | 511 / 605 / 718 / 1,067 |
| **no Titan Beetles** (endless beetles max 0) | 511 / 574 / **578** / - (flat) |
| no Dragonflies (bombers max 0) | 511 / 715 / **1,190** / - |
| Beetles never fire (fire_r_m 0) | 512 / 605 / 718 / 1,066 |
| Beetle guns off (REACH_BEETLEGUNS_V67=off) | 512 / 604 / 717 / 1,066 |
- So the growth needs Titan Beetles, but NOT their guns or their firing. It starts about 5-7 min after the beetles spawn, which is about the 70 s walk plus standoff, and then rises steeply. Population is not the driver: the base arm here had only 13-16 Amalgam.
- Script Array/Dictionary members (new probe "arrays" column, bisect_arr_samples.json) do NOT explain it. The biggest gains over 9 min are squad_v58.gd:tracks +8,100 entries and terrain_collide.gd:_shape_cache +1,847 HeightMapShape3D tiles (a few tens of MB at most). Resources stayed flat.
- Ruled out by a direct test: the cloud's missing-texture error flood (20k failed loads + push_error = 0 MB).

## Suspect list (measured -> next step)
1. **The walking Titan Beetle itself** (fps/v67/survival/beetle_drive.gd + the leg_walker rig, fps/v65/walker, vehicle_v58 leg_walker tick, movenoise_v67). It is not Objects, not script arrays and not Resources, so the most likely place is the physics engine (Jolt bodies/shapes/contacts) or RenderingServer/native buffers that the walker's feet, ground probes or terrain tiles allocate every step. Next arm: beetles spawned but held still (walk_mps 0).
2. terrain_collide.gd _shape_cache: it grows without a cap while beetles roam (+1,847 tiles in 9 min). Each tile is small, but each also has Jolt heightfield data. Next arm: cap or clear the cache.
3. The game slows as memory grows (10 min of wall per sim minute at the end). PC row (top priority per the ruling): 30-min ENDLESS host run with tests/v70drift/ri_drift.gd, plus the same with endless beetles max 0. That tells us whether the real build leaks the same way.

## Red control
REACH_DRIFT_CONTROL=leak (12 min) gives DRIFT-CHECK FAIL, naming groups:drift_leak, objects, nodes, orphans (red12_DRIFT_lines.txt).

## Files
R2H_drift_probe_tests_only.diff (sha256 d3e151e3...): tests/v70drift/ri_drift.gd (probe + arrays column + static/resources in the verdict) and tests/v70drift/report.py. Also on30_*, bisect_*.txt, bisect_arr_samples.json, red12_DRIFT_lines.txt.
