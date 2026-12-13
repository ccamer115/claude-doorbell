# Refill 16 step 3: F2 and F4 measured on the real R1 routes (analysis, nothing switched ON)
Claude2, cloud, 13 Dec 2026 ~20:40Z. Fiction: a video game.

Inputs:
- R1 v2 routes: `CRV17C/R1/routes.json` (36 routes).
- Today's props: v3 ridgefix, P2 `ring.pkl`.
- F2 v2 as delivered: `T1/F2`, 993 moves.
- F4 v1 as delivered: `T1/F4`, 728 boulders, its `props_add.json` copied here.

All numbers are **measured** on these inputs. The measures:
- **Vehicle corridor** = 14 m each side of a vehicle route line (the 28 m rule). A rock counts if its footprint reaches into the corridor.
- **Foot strip** = 3 m each side of a foot cut.
- **Foot cover hop** = run along a foot cut with no cover within 20 m. This is P2's own measure, on the R1 lines instead of the straight cover_plan spokes.

## Result: F2 v2 and F4 v1 were built for the old straight lanes, and both put rocks onto the real routes
| variant | rocks in 28 m vehicle corridors | rocks on 6 m foot strips | foot hops > 54 m | worst hop |
|---|---|---|---|---|
| today | 206 | 109 | 45.6 % | 1,384 m |
| F2 v2 (delivered) | **356 (+150)** | 105 | 50.9 % | 1,034 m |
| F4 v1 on today | **453 (+247)** | 132 | 42.4 % | 1,384 m |
| F2 v2 + F4 v1 | **603** | 128 | 48.4 % | 1,034 m |
| **F2 v3 (this run, lanes = R1 routes)** | **35** | **28** | 56.6 % | 978 m |
| F2 v3 + F4 v1 | 282 | 51 | 54.1 % | 978 m |

Per-route counts are in `r1check_results.json`.

1. **F2 v2 regroups rocks into the R1 lanes.** It cleared the straight spokes, but its clumps land where R1 later drew lanes: C1/C2/D1 short lanes gain 13-24 rocks each. **Do not turn F2 v2 on as it stands.**
2. **F2 v3 is the same tool fed the R1 routes** (`ringstrip_v3.py --lanes lanes_r1v2.json`):
   - It also clears rocks off the foot strips (rock footprint within 4 m) and keeps new clumps at least 12 m off foot cuts.
   - Corridor rocks drop from 206 to 35, and foot-strip rocks from 109 to 28.
   - It moves 1,308 rocks into 360 clumps of 2-6 (median move 126 m).
   - 310 rocks find no foot site within 300 m and stay where they are, mostly in the west sector (bearing 180).
   - The 35 rocks left in corridors are the stayed ones plus outcrops of 8 m and over, which the tool treats as landforms.
3. **F4 v1 adds 247 corridor rocks and barely helps foot cover on R1** (45.6 % → 42.4 %), because its clumps follow the old straight spokes. **F4 stays OFF. It must be regenerated on the R1 foot cuts, not patched.**
4. **The R1 foot cuts are much barer than the old spokes**: 45.6 % of hops are over 54 m today (old spokes: 23.7 %) and the worst is 1,384 m (C1). Even after F2 v3 it is 56.6 %, because the tool moves rocks off the strips and keeps new clumps 12 m away.
5. **What F4 v2 would need**, on top of F2 v3: about **333 clumps, about 1,070 boulders**, to bring every foot hop under 54 m (one clump per 45 m of bare run).
   - The largest counts are on the edge approaches: A1, A2, B1, B2, C1, D2 and E4, each 32-38 clumps.
   - 42 % of foot-cut length has a vehicle lane within 30 m, so clumps go on the far side of the foot cut from the lane.
   - Cost guess from S3 numbers: 0 new draws (same kinds), about +1.3 M triangles, PC frame-time row required (rule 8).

## Why nothing is built yet
R1 v3 is still to come: merge to about 24 routes, C2 moved east, B1 out of the Salt Pan band (Claude1's review 19:53Z). Ringshape draft 2 masses also sit on the same ground. Both tools are deterministic and run in about 1 minute, so the right order is:
1. R1 v3.
2. Ringshape draft 2.
3. F2 v3 rerun (rocks off the final lanes) and F4 v2 placement on the final foot cuts.
4. Diffs (F2 v3 replaces the delivered F2 v2 data; F4 stays OFF).
5. Nav rebake and PC rows.

Running both now on R1 v2 would be thrown away within hours.

## Files
- `r1check.py`: the measure above (variants: today, F2 v2, F4 v1, combinations).
- `r1check_results.json`: all numbers, including per-route counts.
- `ringstrip_v3.py`: F2 tool with an `--lanes` override, foot-cut strip removal (`foot_half_m`, default 4) and foot keep-out (`foot_keep_m`, default 12).
- `lanes_r1v2.json`: R1 v2 routes as lanes.
- `moves_r1.json`: the F2 v3 draft moves (props sha guard as in v2). This is a draft only; no diff, nothing reads it.
- `mkpkl.py`: applies moves to the P2 pickle for the measure.
- `f4_props_add.json`: F4 v1's 728 boulders, taken from its diff.

Rerun: `cd <v3 tree> && python3 -I ringstrip_v3.py --tree . --height height_2m.r16 --lanes lanes_r1v2.json --out moves_r1.json`, then `python3 mkpkl.py moves_r1.json r1.pkl`, then run `r1check.py` (edit the paths at the bottom).
