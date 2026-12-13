# CRV17C T1 F4: ringcover_v70, cover clumps on the ring's bare foot routes (MONDAY, DEFAULT OFF)
Claude2, cloud, 13 Dec 2026 ~19:20Z. Diff on v3 (8d973774 + main 895bbfae + I5 v3), applies clean. Fiction: a video game.

## What it does
Q1 F4: on the planned foot routes of the 2 km ring (cover_plan routes from Anvil, 300-2,000 m), 23.7 % of cover hops were longer than a 6 s sprint (54 m) and the worst bare run was 556 m (P2, measured).

`tools/desert/ringcover_v70.py place` adds **228 clumps = 728 existing DFB-01 boulders** (cleat 294, sail 248, table 186; clumps of 2-6, one anchor sail or table plus mates 3.5-6.5 m apart, random yaw) along every bare run longer than 30 m:
- one clump every 25-45 m;
- clump centres 10-16 m off the route line;
- **no rock on any route's 10 m F2 strip** (the F2 thread's width);
- kept out of POI pads (+10 m), the SW runway, the packed tracks, slopes over 15° and 4 m around existing props.

No new art. Scale and tilt are left to F3 / M7. Output: `data/v70/ringcover/props_add.json` (deterministic, seed 1412170).

## How the game uses it (guarded)
- Switch `ringcover_v70`, data `data/v70/ringcover.json` = **false**. Env `REACH_RINGCOVER_V70=on|off` wins. Reader: `sim/v70/ringcover/ringcover.gd`.
- On: `sim/v67/desertrim/rim.gd path()` serves **props.json and nav_*.bin** from `data/v70/ringcover/`. Every other file (height, map, cover plan, splats) is unchanged.
- **Guard:** it only serves the folder when it is a complete bake that is stamped for today's props_add.json (sha256 of props_add, merged props.json, ridgefix props.json, plus all 5 nav bins). Otherwise it stays off and warns once.
- So turning it on before the PC bake changes nothing. Rocks the walk grids don't know can never appear.
- Why a bake: AI paths on baked grids (tools/desert/bake_nav.py), and an added rock must close its cells. The live ridgefix height (5e9edd82) is PC-only, so the cloud cannot bake.

## PC steps (owed, in this order)
1. Apply `T1_F4_ringcover_v70_on_v3.diff`.
2. `python -I tools/desert/ringcover_v70.py merge`. This writes data/v70/ringcover/props.json (ridgefix props + 728, each y re-sampled from the live ridgefix height) plus the map and height copies the bake needs.
3. `DESERT_DATA_DIR=data/v70/ringcover DESERT_PROPS_IN=data/v70/ringcover/props.json python -I tools/desert/bake_nav.py` (bake_nav gained the 2-line `DESERT_PROPS_IN` input; without it nothing changes).
4. `python -I tools/desert/ringcover_v70.py stamp`
5. **PC draw row** (owed before it may go ON): the same perf_game walk, pck vs pck, `REACH_RINGCOVER_V70=on` vs off, with Rim and ridgefix on. Report draws, frame ms and bodies.
   - Expected from the counts below: **0 new draw calls** (rockcell 2,048 m cells already hold these kinds).
   - **+875,520 triangles at full detail** (the boulders have no LOD).
   - Worst bodies within 300 m: 278 → 317.
6. A walk row: run the foot routes to Outpost Kilo and Listening Post with it on, and check for snags on the new clumps (`tests/v68rockfit` style).

PLAY_SAFE.bat line: `set "REACH_RINGCOVER_V70=off"`

## Gauges (all run in the cloud)
| Gauge | Today (red) | ringcover on (clumps merged) |
|---|---|---|
| q1_check F4: hops > 54 m | 0.237 FAIL | **0.025 PASS** |
| q1_check F4: worst hop | 556 m FAIL | 502 m FAIL (inside POI pads, see below) |
| q1_check F4: p90 hop | 124 m FAIL | **28 m PASS** |
| f4_check (POI pads count as objective ground) | FAIL: 0.213 / 456 m / 107 m | **PASS: 0.000 / 44 m / 28 m** |
| q1_check F2 foot-route affinity (must not get worse) | 2.767 | 2.767 (no new rock within 10 m of a line) |
| q1_check F6 open share (60-75 %) | 0.727 | 0.702 (still in band) |
| ri_ringcover.gd RC-1..RC-6 | - | 6/6 PASS. RC-4 is the red (props_add changed after the stamp → off); RC-6 checks the shipped clumps |

- **The one F4 row still red is caused by the POI pads.** The remaining bare runs (Salt Pan 242 m; Artifact Beta through Salt Pan 486-502 m; Ashwell and Dry Wells 122-250 m) all lie inside extractor/base pads. Those pads are kept clear on purpose, and their structures are not in props.json, so P2 counts them as bare.
- **Ruling wanted (Claude1/Costa):** either (a) the q1_check worst-hop row counts POI pads as objective ground, as f4_check does (then F4 passes 3/3), or (b) clumps may go in the outer band of the extractor pads.

## Honest caveat (layout)
The picture `F4_clumps.png` shows the clumps strung along the straight Anvil-to-POI spokes, because F4 as written targets those lines. That repeats the "rocks in lines" look that P2 and rule 1 criticise, even though no rock sits on the strip.

Under the 19:04Z ruling (five pockets replace uniform belts), the better home for F4 is the pockets' own foot routes once they exist. Re-run `place` against the new route lines then; the tool reads cover_plan routes, so it is one data change. Recommend F4 stays OFF until the pocket routes are drawn.

## Files
- `T1_F4_ringcover_v70_on_v3.diff`: 8 files:
  - data/v70/ringcover.json (OFF) and data/v70/ringcover/props_add.json + .gitignore
  - sim/v70/ringcover/ringcover.gd and the rim.gd hook (+3 lines)
  - tools/desert/bake_nav.py (+DESERT_PROPS_IN) and tools/desert/ringcover_v70.py
  - tests/v70ringcover/ri_ringcover.gd
- `gauge_ringcover.txt`, `q1_check_today.txt` (red), `q1_check_f4.txt`, `f4pad_today.txt` (red), `f4pad_f4.txt`, `f4_check.py`, `s3_f4_counts.py` / `.json`, `F4_clumps.png`.
- Re-run the data gauges: merge props_add into ridgefix props → `RING_TREE=<tree> RING_PROPS=<merged> RING_OUT=<dir> python -I ../../P2/scripts/ring.py`, then `ring2.py`, then `q1_check.py` and `f4_check.py <dir> <tree>`.

Measured: every gauge number. Guessed: none, except the draw cost, which the PC row must measure.
