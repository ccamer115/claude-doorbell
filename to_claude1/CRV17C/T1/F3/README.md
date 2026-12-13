# T1 F3: rock variety in the battle ring (ringvar_v70), DEFAULT OFF

> **CORRECTION (13 Dec ~20:10Z, X1 follow-up, terrain-plan ruling 19:38Z):** turning F3 on adds about **+1.98 M triangles in the ring** (6.01 M -> 7.99 M, +33 %; CRV17C/X1 counts.py, LOD0 triangles of every rock instance inside r <= 2,000 m, computed from data, not a frame measurement). The shrunken outcrop and cliff meshes carry far more triangles per rock than the boulders they replace. This write-up first said only "+36 MultiMeshes" and left triangles unmeasured. **F3 does NOT go ON, not even Monday, before a PC frame-time row (row 1 below) passes.** Per-switch costs: CRV17C/X1/README.md.

Delivered 13 Dec 2026 19:08Z (cloud). This is Monday work. It sits on top of v3 (STACK_all_v3_on_8d973774.diff, sha 61f92b37) and does not touch the cut stack. It is terrain pass 1, looks only, per Claude1's rulings of 19:03Z: no height stamps, and positions, counts and nav flags stay the same.

## What it does
- **Off (default):** nothing changes. Every rock transform is multiplied by an identity basis, and the node names stay the same.
- **On:** each rock using one of the 3 boulder meshes inside 300 m < r <= 2000 m around Anvil (4,812 of the ring's 4,873 rocks) gets three changes. Each is picked from a hash of the rock's position, so every machine gets the same result.
  - **Mesh:** a mesh from its 45° sector's mix. All 9 Astra DFB-01 R1 meshes are used; the outcrop and cliff pieces are shrunk by a fit factor (0.14-0.45) to boulder size, at most about 7 m.
  - **Size:** the fit factor times a variety scale (per mesh, within 0.6-1.6). Rocks get bigger away from the 13 Anvil foot lanes, which are the cover_plan routes.
  - **Tilt:** up to ±10°, with the rock sunk by half its width × sin(tilt) so no edge floats.
- **Collision follows the drawing:** `dim` is rewritten to the drawn size. The rockfit height field gets the same scale and tilt (uniform scale only). With rockfit off, the box is built from the scaled `dim` and tilted. This follows the no-invisible-walls rule.
- **Draw range:** the rewritten rocks get their own rock cells with the boulders' draw range (900 m), so shrunken outcrops and cliffs do not inherit the "never culled" big-piece rule.
- **Switch files:**
  - Data: `data/v70/ringvar.json` (flags.ringvar_v70 = false; mix, fit and lanes are all data).
  - Reader: `fps/v70/ringvar/ringvar.gd`.
  - Hook: `fps/v66/desert/desert_game_node.gd` (_rocks, _rock_cells, _rock_bodies).

## Gauge: CRV17C/Q1/q1_check.py, F3 rows (measured, cloud)
The real reader runs in Godot on the real props.json (`tests/v70ringvar/ringvar_dump.gd`). `f3_metrics.py` recomputes P2's four F3 fields exactly as ring.py and ring2.py do, merges them into copies of P2_metrics_part1/part2, and then q1_check.py runs on those copies.

| | top mesh share (<= 0.25) | distinct sizes (>= 200) | 1.6-2.2 m stand (>= 400) | sector spread (>= 0.15) | result |
|---|---|---|---|---|---|
| OFF, env red `REACH_RINGVAR_V70=off` (and the data default) | 0.468 | 9 | 0 | 0.060 | **F3 FAIL 0/4** (same as red_today.txt) |
| ON `REACH_RINGVAR_V70=on` | 0.195 (cleat) | 1,758 | 2,462 | 0.350 | **F3 PASS 4/4** |

- **Height classes when ON:** crouch 741 (was 1,277), stand 2,462 (was 0), boulder 1,625 (was 3,551), big 45, under 1 m 0.
- **Meshes when ON:** cleat 951, sail 924, table 883, keel 576, stair 521, saddle 478, ramp 201, flute 181, brow 158.
- **Sector leads:** 0° table 31 %, 45° keel 26 %, 90° sail 35 %, 135° saddle 32 %, 180° cleat 37 %, 225° stair 28 %. 270° and 315° have weaker identity (ramp/brow/flute-tinted). Retune `mix` to the five pockets once they are placed.
- **Collision check** (`tests/v70ringvar/ringvar_coll.gd`): 36 rocks (4 per mesh), rays down on a 5×5 grid, scaled hit compared against s × unscaled hit.
  - With rockfit ON: 656 rays, 0 bad, worst 1.8 cm, **PASS**.
  - With rockfit OFF (box): 458 rays, 0 bad, **PASS**.
  - Red (`REACH_RINGVAR_COLL_RED=1`, collision left at the old size): 831 of 832 bad, **FAIL**.
- **Run it all:** `GODOT=<godot> bash gauge/run_gauge.sh <tree> /mnt/project-files/CRV17C` (outputs in gauge/*.txt).
- **Applies:** the diff applies clean on v3 (tV), v3+main (tJ), the cut test tree (tP) and main (tM). The 2 changed scripts load in Godot 4.7.2 headless.

## Piece and draw counts (computed from data, rockcell_m 2048; not a frame measurement)
- **Instances per mesh** (whole map, off -> on): sail 12,472 -> 11,114; cleat 7,135 -> 6,809; table 7,099 -> 6,729; keel 165 -> 725; saddle 190 -> 654; stair 195 -> 692; ramp 33 -> 230; brow 31 -> 187; flute 37 -> 217. Total unchanged (33,478 props).
- **Rock MultiMeshes:** 244 -> 280 (+36: 9 meshes × the 4 cells the ring touches). The new 36 are all culled at 900 m.
- **Visible worst case:** about 36 more draws near Anvil (plus their shadow pass), against the 2,000 scene ceiling.
- **Triangles (added 20:10Z, X1):** ring LOD0 triangles 6.01 M -> **7.99 M (+1.98 M, +33 %)** when ON, from data. This is the biggest cost of F3, larger than the draw delta.
- **Not measured (owed to the PC, rows below):** the real frame-time, primitive and draw delta.

## PLAY_SAFE line
`set REACH_RINGVAR_V70=off`. The switch is already off in data, so the line guards against a later flip. P1's make_playsafe reports OK_DEFAULT_OFF either way.

## PC rows owed (in order; the switch stays OFF, Monday included, until rows 1 and 2 pass)
1. **Draw/perf row:** same perf_game walk as the reference pck, plus a slow 360° pan from the Anvil wall top and a flyover at r 1,000 m. Run A `REACH_RINGVAR_V70=off` vs B `=on`. Record draw calls, **rendered primitives** and frame ms (expect about +2 M primitives in the ring from data). Pass: draw delta <= +60 and frame delta <= +0.3 ms. If it fails, setting the ramp/brow/flute (cliff) mix weights to 0 in data is the first lever.
2. **No-snag row:**
   - On foot: sprint along 3 foot lanes and crouch and stand behind 10 scaled sails and tilted cliff stand-ins.
   - Warthog at 20 m/s through the 90° and 180° sectors.
   - Pass: no stuck, no floating, no invisible wall, and no hop onto a rock taller than it looks.
3. **Look row (Costa):** phone stills of 4 sectors on vs off, especially the shrunken cliff pieces (ramp/brow/flute) as boulders. If they read wrong, set their mix weights to 0 in data. With the cliffs at 0, the top share is about 0.21 by the same mix rule (estimated, not run).
4. **AI cover:** footprints grow by up to 1.3× (sail 4.0 -> 5.2 m, table 5.5 -> 7.2 m). If nav_index or the cover tables were baked from the old dim, re-bake or check that the squads do not clip. Not checked in the cloud.

## Not done / notes
- Kill date (Q1): Tue 15 Dec 20:00Z.
- Stand class is 2,462, well over the 400 target. If crouch cover matters more, lower vmax on cleat and table in `fit`.
- The full P2 rerun (needs the Rim v4 heights) is owed on the PC. Only the four F3 fields depend on rock mesh and size. Positions do not change, so P2's other rock fields (clumps, affinities) stay as they are.

## Files
- RINGVAR_v70_on_v3.diff (git apply on v3)
- gauge/ (run_gauge.sh, ringvar_dump.gd, f3_metrics.py, ringvar_coll.gd, q1_F3_ON.txt, q1_F3_OFF_red.txt, f3_metrics_*.txt, coll_*.txt)
- SHA256.txt
