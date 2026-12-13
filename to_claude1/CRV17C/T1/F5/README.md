# CRV17C T1 F5: landmark tors in the W and N of the 2 km ring (ringtor_v70). MONDAY, default OFF. Claude2 cloud, 13 Dec ~19:12Z. Fiction: a video game.

## Result
- **8 tors**, each a stack of 4 existing Astra DFB-01 R1 pieces (cliff flute + cliff ramp crossed at the base, a cliff brow on them, an outcrop stair on top). About **26 m** tall over their lowest ground. **No new art.**
- **Q1 F5 gauge: PASS 2/2 with the tors, FAIL 0/2 on today's data (the red, seen failing).**
  - Landmark spacing median 408 -> **284.5 m** (target <= 300).
  - p10 of spots seeing >= 3 landmarks within 1.5 km: 1 -> **3.0** (target >= 3). **This margin is thin:** 20 of 200 gauge spots still see fewer than 3. A 9th tor would add margin (one more entry in tors.json). Q1 asked for 6-8, so I stopped at 8.
- **Nothing else in q1_check moves the wrong way** (logs/q1_with_tors.txt vs logs/q1_today_RED.txt):
  - F2 and F3 move a hair better.
  - F6 rays past 400 m: 0.236 -> 0.234. F6 is not fixed by tors alone, as Q1 said.
  - RW sector A (open vehicle sector) second level: 0.006 -> 0.014 (target <= 0.15).
- In-game placement gauge (Godot, live Rim v4 heights): **PASS** with REACH_RINGTOR_V70=on. Props go from 33,478 to 33,510 (+32), 8 tors, each 25.9-26.0 m tall, 0 floating base pieces, all inside the W/N ring sector. **FAIL** with env off, which is also the data default (logs/godot_gauge_*.txt).

## Rulings kept
- Pass 1 is looks/props only: no height stamps.
- F1 belts are not touched (HELD).
- The cut stack is untouched: this diff is on v3 for Monday.
- Placement keeps >= 120 m from every landmark and POI, >= 60 m from the cover-plan foot routes, >= 30 m from big rocks, on ground under 12 deg slope. Tors are >= 250 m apart, and each is within 300 m of a landmark or another tor.
- **Flag for the terrain-plan thread:** T1, T3 and T5 (around (660, -780) to (1020, -1180)) sit in the N/NE. That may be the NE "rock neck + gate posts" pocket. If the pocket owns that ground, move those three (data only: x/z in tors.json) or let the pocket's gate posts be the tors. T4 (-541, 58) is the nearest to Anvil, at 544 m W.

| tor | x, z | from Anvil | ground |
|---|---|---|---|
| T1 | 662, -782 | 1,024 m | 101 m |
| T2 | -1,459, -1,182 | 1,878 m | 33 m |
| T3 | 820, -1,022 | 1,310 m | 99 m |
| T4 | -541, 58 | 544 m | 23 m |
| T5 | 1,018, -1,182 | 1,560 m | 86 m |
| T6 | -1,582, -941 | 1,841 m | 34 m |
| T7 | -1,622, -660 | 1,751 m | 19 m |
| T8 | -1,542, 1,061 | 1,872 m | 26 m |
(z negative = north.)

## The diff (T1_F5_ringtor_v70_MONDAY_on_v3.diff, 5 files, +728 lines; most of it is tors.json)
- sim/v66/desert/loader.gd (+2): `json("props.json")` appends `ringtor.pieces()`. Every consumer (rock MultiMeshes, near rock bodies, rockfit, desert_map) sees the tors as ordinary rocks. Off: nothing is added.
- fps/v70/ringtor/ringtor.gd: the reader.
  - Each tor's base is set to the lowest live ground under its base pieces' footprints, so nothing floats.
  - Pieces stack by `dy`, and each is bedded 15 % of its height, as props.json is.
- data/v70/ringtor.json: `ringtor_v70` **false**. data/v70/ringtor/tors.json holds the 8 tors and their 32 pieces.
- tests/v70ringtor/ringtor.gd: the in-game gauge.
- Applies clean on 8d973774 + I5 v3, and on v3 + main 895bbfae.
- PLAY_SAFE line: `set "REACH_RINGTOR_V70=off"`. That is the default anyway; the line keeps PLAY_SAFE safe if the data default is flipped later.
- Turn it on for a test: `set "REACH_RINGTOR_V70=on"`.

## Cost (counted from data, per S3's method)
- +32 instances.
- **+8 colour-pass draws.** These are new (kind, cell) MultiMeshes at rockcell_m 2,048; shadow cascades repeat them.
- About +0.09 M triangles at full detail (S3: 28 pieces = +0.08 M).
- Up to 4 extra near rock bodies when the player stands at a tor.
- **Not handled:** AI nav. The prebaked nav_index.json does not know the tors. They sit off the foot routes, but a soldier path near one could bump it. This needs a check in a desert fight on the PC.

## PC draw row owed (before the switch may go ON)
On the reference perf_game walk (same pck vs pck rule), run `REACH_RINGTOR_V70=off` then `=on`. Read Monitor RENDER_TOTAL_DRAW_CALLS, RENDER_TOTAL_PRIMITIVES and RENDER_TOTAL_OBJECTS, plus fps, at Anvil looking W, and standing at T4 (-541, 58). Expect about +8 draws and about +0.1 M primitives when the tors are in view. Then look at one tor from the ground: does it read as one rock tower, with no gaps or floating parts? That is Costa's or Astra's call on the look.

## Gauge, how to rerun (gauge/)
1. `python3 -I tor_place.py <ring.pkl> <ring_part2.json> <tree> tors.json 8` (deterministic; logs/tor_place.txt).
2. Make props.json + the tor pieces. Then run `RING_PROPS=<that> ring.py`, and `RING_TORS=<tors with top = ground + 24> ring2.py`.
   ring2.py has a 3-line addition (ring2_RING_TORS.patch): tors are props, so the gauge must be told they are landmarks. I used top = centre ground + 24 m, which is below the real ~26 m over the lowest ground, to be conservative.
3. `python3 -I q1_check.py ring_part1.json ring_part2.json --only=F5`.
Heights: Rim v4 height_2m.r16 (sha 57fd7601, /mnt/project-files/height_2m.r16.zip.part0*). The live ridgefix file (5e9edd82) is not in the cloud; it differs by <= 1.5 m inside the ring, and the reader places tors on whatever ground is live.
