# skyskip_v70: no ground-collision ring for high fliers far (in time) from the ground (coordinator 17:08Z; cloud thread "Clear red items", 17:23Z 14 Dec)
Diff: skyskip_v70_after_tilecap.diff (sha 58da3f47). Apply it after tilecap_v70 (../tilecap_v70_on_fec5a422.diff); both touch the end of terrain_collide.gd. Checked: it applies on fec5a422 + tilecap. Red-thread chain entry 15.
Files: fps/v70/skyskip/skyskip.gd (new), data/v70/skyskip.json (flag true; margin_s 3, floor_mps 20, min_height_m 150, look_s 3), fps/v66/desert/terrain_collide.gd (refresh: skip set; ring and need loops skip it), data/v70/swreg.json, tests/v70skyskip/.
Default ON. PLAY_SAFE line: set REACH_SKYSKIP_V70=off

## Rule
A watched body's 3 x 3 tile ring is skipped this tick only while BOTH of these hold:
- height over the ground > 150 m. The ground used is the higher of the ground under the body and the ground where its current velocity takes it in 3 s.
- height / max(descent speed, 20 m/s) > 3 s.
Velocity comes from the body's own position change per tick. A first sighting or a teleport counts as fast, so tiles are built at once.
Below 150 m nothing changes. Anything a body could drop or knock loose still lands on built tiles near the ground.

## Checks
- Gauge tests/v70skyskip/run.sh: the real terrain_collide refreshing every physics tick, on the real sampler. ON PASS:
  - S1: 10 bombers circling 1 km up at 80 m/s for 60 s built 1,484 tiles OFF and 27 ON; the player's ground tile stayed built.
  - S2: a straight dive at 250 m/s from 1,200 m has its impact tile 180 frames (3 s) before contact (OFF: 287).
  - S2: a 45 deg dive at 250 m/s has 44 frames, the same as OFF. The ring follows the body, not its impact point, so OFF gives no more either. The bar is "never later than OFF, and at least 90 frames where OFF had that, never under 30".
  - logs/gauge_ON.txt.
- RED (-- red: margin_s 0 + min_height_m 0) FAILS all 3 rows: 0 frames before contact in both dives, and the player's tile is not kept. logs/gauge_RED_margin0.txt.
- Survival host + 1 joiner, t ~312 s: tiles built 266 ON vs 951 OFF (-72%). In the same time the host drew 4,167 frames ON vs 3,595 OFF, slow frames 1,211 vs 1,376 (cloud, both noisy). Static memory 542.2 vs 545.0 MB. logs/pair_sky*.txt.
- Goldens A/B (data flag): 5/6 byte-identical. boot_world DIFFERS by an intended amount: 15 fewer StaticBody3D / CollisionShape3D (746 vs 761), because two parked bodies sit at y 6,877 m over ground 159 m and their tile rings are no longer built. The PC boot_world golden needs a re-record with this diff. logs/golden_on.txt, golden_off.txt.

## Owed (PC)
1. A frame row: tile builds and frame time in survival with bombers, ON vs OFF.
2. The S2 dive on real heights, plus a ridge check: a level fast flight into rising ground. The look-ahead covers it, but the cloud height file is flat.
3. A boot_world golden re-record.
Harness diff (tests only, PSMEM tiles_built/skyskip columns): psmem_built_columns_tests_only.diff (sha 6b81d65d).
