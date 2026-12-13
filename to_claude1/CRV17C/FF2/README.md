# FF2: cloud draw-call and triangle counts of the ring switches (Claude2 cloud, 13 Dec ~21:20Z). Fiction: a video game.
**Current table: `FF2_TABLE_r1v31_d3.md` (F2 v3 no-spokes + F4 v2 + ringshape DRAFT 3, all on R1 v3.1; see the draft 3 section at the end).** Earlier: `FF2_TABLE_r1v31_rs2c.md` (F2 v3 no-spokes + F4 v2 on R1 v3.1, ringshape draft 2c). First draft on R1 v3: `FF2_TABLE_r1v3_rs2c.md`. Rerun owed on ringshape draft 3 (~2 min).
Counts are exact; no frame times (llvmpipe). Rock layer only: the switches only change props, so every delta below is the switch's own cost.

## How it counts
- Tree: v3 (84bd005e) + M7 + M7 ADD1 + T1/F5 + RINGSHAPE 2c + T1/F2 + T1/F3 + T1/F4; F2 moves.json and F4 props_add swapped for the STEP3_R1/v3/v31 files.
- The REAL `desert_game_node.gd _rocks()` builds the rock MultiMeshes (rockcell_v66 cells of 2,048 m, boulder draw range 900 m, Rim + ridgefix props). A real Vulkan renderer (lavapipe under xvfb) draws each camera, and the viewport's own render info gives draws, triangles and objects for the visible pass and the shadow pass. `mesh_lod_threshold = 0`, so all triangles are LOD0 (an upper bound; the PC's auto-LOD lowers far ones).
- The rock GLBs are not in the cloud: `tool/mk_standins_tricount.gd` writes stand-ins with the manifest's **exact triangle count**, bounding box and one material per piece. So draws and LOD0 triangles equal the real kit. CLOUD ONLY, not for delivery.
- A CPU cross-check (cells in the frustum and inside their draw range, times instances times triangles) matches the GPU numbers exactly on every non-ringshape row.
- Sun: 4 shadow splits, 300 m (deslight default; the PC's bats may differ). Cameras (`tool/cams.json`, 1.8 m eye, fov 75, far 25 km): Anvil pad N looking out, Anvil pad SE looking out, ring 1 km E looking in, ring edge SW (r 1,950) looking in, 80 m over Anvil looking NE.
- F4 is appended by a count-only hook (`tool/countonly_f4_hook_NOT_FOR_DELIVERY.diff`), because the real loader serves it only after the PC bake.

## Result (R1 v3.1 + ringshape 2c; worst camera = visible + shadow pass)
| switch alone | worst camera | 5-camera sum | LOD0 triangles, whole map |
|---|---|---|---|
| **RS ringshape 2c** | +5.52 M tris, +35 draws | +9.44 M, +54 draws | +4.36 M (2,091 pieces) |
| **F3 ringvar** | +3.85 M tris, +45 draws | +5.69 M, +65 draws | +1.98 M (boulders become outcrop/cliff mix) |
| **F4 ringcover v2** | +1.32 M tris, **+0 draws** | +1.32 M, **+0 draws** | **+0.95 M (826 boulders, 0 new MultiMesh nodes)** |
| F5 ringtor | +0.23 M tris, +20 draws | +0.38 M, +33 draws | +0.09 M |
| F2 ringstrip v3 | 0 | -0.14 M, 0 draws | 0 (moves only) |
| T1 set (F2+F3+F5) | +3.92 M, +65 draws | +5.93 M, +98 | |
| ALL ON | **+10.48 M tris**, +65 draws (ring edge SW: 4.3 M visible + 14.2 M shadow) | +15.58 M, +93 | 41.9 M vs 34.1 M |

**PC frame row order: 1 ringshape, 2 F3 ringvar, 3 F4, then F5; F2 needs none (0 cost).** Run ALL ON at the SW ring edge as the worst case.
**MultiMesh check for F4: yes.** +951,552 LOD0 triangles across the map, 0 new MultiMesh nodes, and 0 new draws in all 5 cameras. The rocks join existing kind-per-cell batches.

## Findings for the PC (both are measured here, not guessed)
1. **Boulders around Anvil are not drawn at all today.** The 900 m draw range is measured from each 2,048 m cell's AABB centre. The four cells round Anvil centre about 1.4 km away, so from the pad (and from the 1 km ring) only outcrops and cliffs show: 6 of 9 meshes in view, 136-380 instances. Boulders appear only near a cell centre (the SW edge camera: 9 meshes, 1,542 instances).
   - So F2/F4 boulders near Anvil are invisible today, and F4's cost only shows where a cell centre is near (+1.32 M at SW).
   - Smaller cells (`CITYM_ROCKCELL`, measurement env) fix the pop:
     - 512 m: today 815 draws over 5 cameras (vs 275 at 2,048 m), ALL ON +400 draws.
     - 256 m: today 1,183 draws (vs 275), F4 +13 draws / +0.76 M tris, ALL ON +620 draws / +5.7 M tris.
   - That is a rockcell_m / draw-range ruling for the PC (draw budget 2,000), not an F-switch change.
2. **Ring pieces pop in whole cells.** RINGVAR and RINGSHAPE rocks with "rv" go in separate "_rv" cells that always get the boulder 900 m range, even 20-35 m cliffs and outcrops. With every switch ON, the rv cells' AABB centres move, so whole cells near Anvil vanish: ALL shows fewer ring pieces from the pad than RS alone (anvil_pad_N 0.33 M vs 0.37 M tris).
3. **F3 ringvar and ringshape/M7 clash on the "rv" key.** Ringvar sets `rv = 1`, while rockvary reads `rv` as a Dictionary. Stacked, this would error or misdraw. For counting only, this tree guards rockvary with `r.get("rv") is Dictionary` (6 spots). The real fix belongs to the F3 or RINGSHAPE owner: rename one key.
   - Also, the F2 and F3 diffs conflict with F5 + ringshape in `loader.gd` and `desert_game_node.gd` (both hooks kept here).

## Files
FF2_TABLE_*.md (arm x camera: draws, tris, shadow, unique meshes, deltas), out_*/ (json + FF2 rows per arm), tool/ (ff2_count.gd, ff2_run.sh `<tree> <out> <f4 props_add> [arms]`, ff2_table.py, cams.json, stand-in maker, count-only hook).
Arms: today F2 F3 F4 F5 RS T1 ALL, and `<arm>_c512` / `_c256` (cell size).

## Draft 3 rerun (13 Dec ~21:35Z): ringshape draft 3 pieces (f11b8206), F2/F4 from STEP3_R1/v3/v31/*d3* (no-spokes) -> FF2_TABLE_r1v31_d3.md, out_r1v31_d3/
| switch alone | worst camera (vis + shadow) | 5-camera sum | LOD0 tris, whole map |
|---|---|---|---|
| **RS ringshape draft 3** | **+6.89 M tris, +40 draws** (ring 1 km E) | +16.84 M, +80 draws | +4.33 M (2,044 pieces) |
| F3 ringvar | +3.85 M, +45 draws | +5.69 M, +65 | +1.98 M |
| F4 v2 (768 boulders) | +1.21 M, **0 draws** | +1.21 M, 0 | **+885,024, 0 new MultiMesh nodes** |
| F5 ringtor | +0.23 M, +20 draws | +0.38 M, +33 | +0.09 M |
| F2 v3 | 0 | -0.17 M, 0 | 0 |
| ALL ON | +9.64 M, +65 draws | +14.39 M, +93 (275 -> 368 draws over 5 views) | 34.05 -> 41.73 M |
Order of PC frame rows is unchanged: ringshape, then F3, then F4, then F5. Draft 3 costs more in view than 2c (+6.9 M vs +5.5 M worst camera): its masses sit in the 1 km ring and the SE pocket, where the 1 km E and Anvil SE views look.
