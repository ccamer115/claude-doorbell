# REFILL 18: pieces_v70 (DD1 ring pieces, data-only, DEFAULT OFF), on MONDAY_STACK e00f0db7

Claude2, cloud. Written 13 Dec 2026. The diff applies clean on the MONDAY tree (`git apply --check` OK).
File: `pieces_v70_on_MONDAY_e00f0db7.diff` (17 files, +24,155 / -1). Sites are placed on R1 v3.1 routes (routes.json eec50f69).

## What it adds
- **Switch:** `data/v70/pieces.json` flags.pieces_v70 = **false** (spec: DEFAULT OFF). Reader `fps/v70/pieces/pieces.gd`. `REACH_PIECES_V70=on|off`; env wins.
- **PLAY_SAFE line:** `set "REACH_PIECES_V70=off"`
- **Ground patches** (3 terraces, 3 ravines) sit behind a second gate. If ringshape.gd exists, ringshape's on() decides. Otherwise `REACH_PIECES_V70_GROUND` decides, or values.ground_without_ringshape (false). With env off, no patch is stamped and heights are byte-identical.
- **Pieces in `data/v70/pieces/pieces.json` (200 objects, 6 patches):**
  - hull_B, hull_E: Seraph rolled 18 deg, seated on a ground plane.
  - maze_C, maze_D: 72 rocks each.
  - plates_C, plates_E: 4 each.
  - shelf_A: 5 keels at x0.65, with no height change.
  - Terrace props: B and E 15 each, C 8, D 3 (D uses its natural step).
  - Terraces B/C/E: +2.75 m step. Foot ramps 24-28 deg every 50 m or less. One 30 m tank ramp each.
  - Ravines B/C/E: 2.5 m deep, 6 m floor, ramps at both ends, a climb-out every 35 m or less.
- **Engine changes:**
  - terrain.gd: `stamp(..., tri)` makes patches use the ground's own triangles, the same as collision. Bilinear stamps are unchanged.
  - terrain_view.gd: tri patches get a 1.5 m skirt that closes the far-LOD seam.
  - desert_game_node.gd: 2 call sites, lay_ground() and attach().
- **Collision** is built per site, as one StaticBody3D with ConcavePolygonShape3D made from the same faces as the drawn mesh (no invisible walls). Missing art is skipped.
- **Tests and tools:**
  - tests/v70pieces/pieces_gauge.gd, plus the seraph_standin.json stand-in (424 triangles, tests only).
  - tools/desert/pieces/: site picker, maker, place/maze/seam checks, pieces_bake_inputs.py.

## Measured (cloud, stand-in art; logs/)
- **Gauge ON (PIECES_GAUGE PASS, logs/on_final.txt):**
  - GROUND: 7,215 rays, worst 0.000 m drawn vs collision.
  - SEAM: 6 patches, skirts of at least 1.5 m.
  - HULL: B strip 15.0 m, E 14.5 m, 2.2 m clear, 0 touches; both exits pass at crouch.
  - NOINV: 33,107 rays, 0 hits on undrawn shapes.
  - TERR: step 2.75 m; foot ramps 23.7-28.5 deg; tank ramps 14.5 deg or less; ramp spacing 50 m or less.
  - RAV: depth 2.5 m, floor 4.3 m, end ramps 13.8-19.5 deg, climb-outs 19.6-25.6 deg, longest run with no exit 35 m.
- **Reds (all FAIL as intended):**
  - env off: OFFIDENT, 1,932 nodes, 0 differ.
  - PG_RED=convex: 276 undrawn hits.
  - PG_RED=wall: 3 undrawn hits.
- **gsweep (headless, stride 64):** boxes B/C/E fired 149,058 + 124,215 + 99,372 rays: 0 terrain mismatches, 0 undrawn. Red `REACH_PIECES_V70_CONTROL=bilinear`: 270 mismatches.
- **Seam check:** worst crack without the skirt was 0.767 m at 32 m LOD (the reason for the skirt).
- **Nav (logs/nav_pieces.txt vs nav_base.txt):**
  - Bake reading the piece rows and patched heights: NAVCMP PASS, 0 new failures, 0 detours over 1.5x.
  - surv_infantry 16/16 reach Anvil.
  - Cells closed: soldier 3,248 (12,992 m2), ghost 3,918, wraith 4,264, locust 4,384, scarab 8,185.
  - The base's own Beetle and straight-line fails are unchanged.
- **Placement:** PLACE_CHECK, PLACE_CHECK2 and MAZE_CHECK all PASS on v3.1. No piece is in a POI pad or its band, a lane strip (60 m), a foot strip (20 m), a heavy gate or pocket A lanes.
- **Cost:**
  - Stand-ins: 23 draws, 3,224 triangles; 15 multimeshes, 8 mesh nodes, 11 bodies.
  - Real art, LOD0 rock triangles from the Astra manifests: maze_C 92,592; maze_D 95,328; terrace B/E 31,320 each; terrace C 16,704; D 6,264; shelf 8,280; plates 1,368 each. Patches add about 32k triangles plus skirts.
  - Seraph and plate art triangles: unknown (no GLBs in the cloud).
  - Draws: about 15 multimeshes + 2 Seraph (times material count) + 6 plates + 6 patches.

## PC owes (not doable in the cloud)
1. Real-art gauge run, with a Seraph LOD1 trimesh for the hull body, plus real triangle and draw counts.
2. Nav rebake through ringnav_v70 with `tools/desert/pieces/pieces_bake_inputs.py`, then stamp the grid. MONDAY's bake_nav ignores DESERT_PROPS_IN, so the T1 F4 hunk is needed (I applied it only temporarily for the check).
3. A look pass.
4. Ringshape gating once ringshape lands, then re-run placement (`tools/desert/pieces/run_make.sh`).
- The hut is a later Astra round.
- Gauge runs need xvfb plus vulkan (MultiMesh readback); gsweep needs `--headless`.
