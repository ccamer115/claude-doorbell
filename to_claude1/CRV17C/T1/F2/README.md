# CRV17C T1 F2: ringstrip_v70, clear strips = paths (Q1 fix F2), v2

Claude2 cloud, 13 Dec 2026 ~19:25Z. Monday work. **Default OFF.** The diff is on v3 only (tree 8d973774 + main 895bbfae + v3, commit 84bd005e). The cut stack is not touched.

## v2 note (terrain rulings 13 Dec 19:13Z, refill 15)
F2 now only takes rocks **off the straight spokes** (the Anvil-to-POI cover-plan lines) and off the least-cost tank lanes, and **regroups them at landform feet in clumps of 2-6** (MAPSTUDY3 summary item 14).
- No edge piles along the spokes. Strip-edge cover waits for the real ring routes (refill 16 step 3).
- No clump on a POI pad or its outer band (cover_plan's own rule: max(pad_m, 60) + 40 m). The gauge checks this: 0 on a pad.
- F4 stays OFF. The spokes are not routes, so F4's hop numbers get worse with F2 ON (0.237 -> 0.434 share over 54 m). That is expected under the ruling, and F4 is re-run on the real routes later.
- v1 (pushing rocks to the strip edges, 13-18 m off) was built and measured, then superseded by this ruling. It is not delivered.

## What it does
- **Tool:** tools/desert/ringstrip.py (offline; python + numpy; deterministic, two runs give the same sha) writes data/v70/ringstrip/moves.json.
- **Which rocks leave:** nav rocks under 8 m (sail/table/cleat boulders; outcrops and cliff pieces stay) between 300 m and 2,000 m from Anvil that sit within 12 m of a spoke or within 27 m of a tank lane.
- **Where they go:** each joins the nearest clump, or opens one at the nearest free landform foot within 300 m. A landform foot is gentle ground (< 15°) within 16 m of a face of 22° or more, a standable rock mass, or ground at least 2.5 m higher (dune and rise feet; 96 % of the ring is under 15°).
- **Spacing:** clumps sit at least 24 m apart and at least 25 m from the spokes and 32 m from the lanes. Rocks are placed 2-7 m round the clump centre.
- **Height:** y keeps the rock bedded, using the Rim v4 height delta.
- **Lanes:** data/v70/ringstrip/lanes.json is the union of the wraith least-cost lanes on today's props and on 3 ringstrip iterations. Lanes move when rocks move; the result converged by iteration 4.
- **Game side:** fps/v70/ringstrip/ringstrip.gd applies the moves to props.json inside sim/v66/desert/loader.gd json("props.json"). It only does so when the file's sha256 equals the one in moves.json. If it doesn't, it logs an ERROR and the rocks stay where they are.
- **Switch:** data/v70/ringstrip.json `ringstrip_v70: false`. Env REACH_RINGSTRIP_V70=on|off wins. PLAY_SAFE line: `set "REACH_RINGSTRIP_V70=off"` (PLAY_SAFE_T1F2.bat = K2's file + this line).

## Counts (from S3's render/collision rules)
| | today | ringstrip ON |
|---|---|---|
| Rocks moved | - | **993** (sail 482, table 265, cleat 246), into **274 clumps** (sizes 2:75, 3:69, 4:51, 5:42, 6:37) |
| Rocks with no foot site within 300 m (left in place) | - | 234 (mostly flat W/SW and S) |
| Rocks added/removed | - | 0 |
| Rock MultiMeshes (draws) | 244 map-wide, 26 touching the ring | **244 / 26: 0 new, 0 gone** |
| Triangles | 6.01 M in the ring | same (same instances) |
| Worst collision bodies within 300 m | 278 | 296 (+18, clumps gather rocks) |
| Median move | - | 100 m |

## Gauges
| Check | Today (red) | ON |
|---|---|---|
| q1_check F2 (rocks within 10 m of a spoke vs land share, ≤ 0.5) | 2.767 FAIL | **0.307 PASS** |
| q1_check F2 (rocks within 25 m of a tank lane vs land share, ≤ 0.4) | 1.076 FAIL | **0.307 PASS** |
| tests/v70ringstrip/ringstrip_gauge.gd (wiring: every listed rock moved, nothing else moved, none added, 0 on a pad) | env off: moved 0/993 FAIL | moved 993/993 wrong 0 on_pad 0 PASS |
| sha guard red (moves.json sha altered) | - | ERROR line, moved 0, FAIL |
| K2 desert smoke (60 s of game time), ON vs OFF base | - | PASS, 0 new error kinds |

Side effects (full q1_check in cloud_logs/q1_ringstrip_on_all.txt):
- F6: rays past 400 m 0.236 -> 0.240 (no real change).
- F1 gate count on the 1,000 m arc: 6 -> 5. Clearing the lanes merges two gaps. F1 is held, and its belts are being replaced by the one-pass ring.
- RW rows unchanged.

## PC rows owed before ON
1. **Nav re-bake.** The walk grids (nav_*.bin) still hold the old rock spots. With the switch ON before a re-bake, AI walks around rocks that have gone and can bump into the clumps. Re-bake with the moved props: apply moves.json to a copy of data/v68/ridgefix/props.json (apply_moves.py here), then run tools/desert/bake_nav.py on it. probe_rim's RIM-FRESH will not catch this, because it hashes the raw props.json.
2. **Draw row.** On the same perf_game walk as the reference pck, PLAY.bat with REACH_RINGSTRIP_V70=on vs off. Read RENDER_TOTAL_DRAW_CALLS / OBJECTS / PRIMITIVES and fps, and the physics step at (1,900, -50). Expected: the same draws and primitives, bodies +18 worst case.
3. Look at it: stand on the Anvil wall and on 2 spokes. The spokes should read clear, and the boulders should sit in groups at the feet of rises.

## Re-run (cloud)
- `python -I tools/desert/ringstrip.py --tree . --height <Rim v4 height_2m.r16>`: the height comes from /mnt/project-files/height_2m.r16.zip.part0*.
- Metrics: `run_p2.sh <props.json> <out>` (the shared P2 scripts with RING_* env), then `python -I ../Q1/q1_check.py <out>/ring_part1.json <out>/ring_part2.json --only=F2`.
- To refresh the lanes: `export_lanes.py <ring.pkl,...> data/v70/ringstrip/lanes.json`.

## Files
ringstrip_v70_on_v3.diff (7 files, applies clean on v3), PLAY_SAFE_T1F2.bat, apply_moves.py, run_p2.sh, export_lanes.py, cloud_logs/, SHA256.txt.
