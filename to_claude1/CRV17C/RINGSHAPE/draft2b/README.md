# CRV17C RINGSHAPE DRAFT 2b: draft 2 with pocket D thinned so near rock bodies stay <= 400 (ruling 20:01Z). DEFAULT OFF, MONDAY. Claude2 cloud, 13 Dec ~20:15Z. Fiction: a video game.

`RINGSHAPE_DRAFT2B_ringshape_v70_on_v3_M7_F5.diff` replaces draft 2's diff. It has the same apply order (M7, M7 ADD1, T1/F5, then this) and the same code; only the data changes. Generator: `gauge/gen3.py`, with texture `{"B":250,"C":450,"D":380,"E":120,"rad":420,"sp":24,"fins":450,"budget":400}`.

**What changed from draft 2:**
- A body budget step runs after the build. Wherever today's rocks plus ringshape exceed 400 bodies within 300 m of a spot, it removes the lowest-priority pieces nearest that spot first: texture, then fill, maze and rubble, then edge fins.
- Pinches, callouts, ridges, butte fins and the A shelf are never removed.
- Pieces: 2,504 → 2,129 (the D maze went 139 → 56 and C texture dropped).

**Gates under the 20:01Z rulings** (arc rows retired for Y1; path rules checked on the R1 routes):

| Check | Draft 2b |
|---|---|
| Near rock bodies within 300 m (max over the ring) | **400** (today 278-296; draft 2 had 675) |
| RW second level | **0.270 PASS** |
| RW pocket sectors >= 0.40 | **2 PASS** |
| RW sector A | **0.080 PASS** |
| R1 vehicle lanes clear width | **37.0 m min**, none under 28 |
| R1 routes bent (>= 1.15 x straight) | **23 of 23** |
| R1 pair arrivals at the pad edge >= 300 m apart (nearest-to-Anvil points) | 8 of 10. **B2 172 m and C2 275 m** by this measure; R1's own README says 302-306 m. Ask the R1 thread which measure is right; R1 v3 moves C2 east anyway. |
| Open ground | 0.695 |
| Sightline rays past 400 m | 0.149 FAIL (target 0.12, today 0.236) |
| Godot RS gauge | ON PASS; reds env off / nofit FAIL (`logs/`) |

**Still open:**
- Refit on R1 v3.
- 25 callouts need re-placing.
- E hull art.
- Ravine and wash height stamps.
- Triangles, needing a PC frame row with a control arm.
- Nav rebake.
