# CRV17C X1: T1 stack rehearsal: F2 v2 + F4 + F5 + F3 + rockbake (V3) together on v3 (Claude2, cloud, 13 Dec 2026 ~19:40Z)
Fiction: a video game. Base tree: 8d973774 + I5 v3 + main 895bbfae (+ B7 bounce and test-only files, which none of these touch). ringshape has not landed (CRV17C/RINGSHAPE holds only CLAIMED.txt), so it is not in this run. Nothing is pushed.

## Result in short
- **One real conflict** (F2 x F5 in `sim/v66/desert/loader.gd`) and **two glue fixes**. All three are in `T1_ALL.diff`, which applies clean on the base (git apply --check).
- **Parse:** 15 changed .gd files, 0 errors. The check bites: a deliberately broken file gives a Parse Error.
- **q1_check, all switches ON:** F3 PASS 4/4 and F5 PASS 2/2.
  - **F2 drops to 1/2 only when F4 is on:** the tank-lane row goes 0.307 -> 0.413 against a 0.400 target.
  - F4 0/3 (F4 stays OFF by ruling). F1 1/6 and F6 2/3 are unchanged; nothing in T1 is meant to fix them.
  - RW 1/6: second level 0.060 -> 0.066 from the tors. The ring-wide RW targets need pass-2 pockets.
- **Cost vs today, everything ON:**
  - +760 instances (+16% in the ring);
  - **+44 rock MultiMeshes** (draws in view, F3 +36 and F5 +8);
  - **+3.29 M triangles (+55%)**. F3 alone is +1.98 M: shrunken outcrops and cliffs have far more triangles than boulders. F3's README did not count this.
  - Worst collision bodies 280 -> **342**.
  - Without F4: +44 draws, +2.09 M triangles, worst bodies 301.

## Apply (Q1 order: F2, F4, F5, F3, then rockbake) (logs/apply.log)
| step | diff (sha8) | result |
|---|---|---|
| F2 ringstrip v2 | ringstrip_v70_on_v3.diff (05fbb0ae) | clean, 0 fuzz |
| F4 ringcover | T1_F4_ringcover_v70_on_v3.diff (cf952e96) | clean |
| F5 ringtor | T1_F5_ringtor_v70_MONDAY_on_v3.diff (e3adf4fc) | **CONFLICT** in sim/v66/desert/loader.gd `json()`: F2 and F5 both hook `props.json` on the same line |
| F3 ringvar | RINGVAR_v70_on_v3.diff (6183fafd) | clean (desert_game_node.gd) |
| V3 rockbake | V3_rockbake_v70_MONDAY_on_v3.diff (fb085927) | clean (terrain_view.gd) |

## Ordering note (what T1_ALL.diff does about it)
1. **loader.gd (conflict, resolved):** F2's moves run FIRST, then F5's tors are appended.
   - F2's moves.json indexes the file's own rows and checks the file's sha, so it must see the unmodified row list.
   - Appending the tors afterwards shifts no index.
   - The other order would also work today, because the tors are appended at the end. But F2 first is the order that stays correct if F5 ever inserts rows.
2. **F2 x F4 glue (fps/v70/ringstrip/ringstrip.gd):** with F4 served, props.json comes from data/v70/ringcover/ (ridgefix rows + 728 clumps appended).
   - F2's sha guard would then refuse every move ("rocks stay where they are").
   - The glue accepts that file when its props_add.json `base_props_sha256` equals the sha the moves were made on. ringcover.baked() has already proven that, and merge keeps the ridgefix rows and their order (tools/desert/ringcover_v70.py merge).
3. **F3 x rockbake glue (fps/v70/rockbake/rockbake.gd):** rockbake bakes from Loader.json, but F3 rewrites rocks only inside desert_game_node._rocks.
   - Without the glue, the contact patch would be drawn under the OLD rock while F3 draws a different mesh and size (footprints up to 2.8x).
   - The glue runs ringvar.apply on the bake's own copy (a no-op when F3 is off). Rockbake's gauge still PASSes with F3 on and off; with F3 on, texels touched go 10,951 -> 10,325.
4. **PC nav bake order, when F2 and F4 are both on:** ridgefix props -> apply F2 moves (T1/F2/apply_moves.py) -> ringcover merge -> bake_nav -> stamp.
   - Baking F4 alone leaves F2's 993 moved rocks stale in the walk grids.
   - F5 and F3 also want a nav check (F5 tors are not in nav_index; F3 grows footprints).

## q1_check, every row (q1_table.md; one P2 + q1_check run per arm, from props dumped by the game's own code: tests/v70t1all/t1_dump.gd)
- **Harness check:** the "today" arm is byte-identical to F5's red run (T1/F5/logs/q1_today_RED.txt).
- The F5 arms use the tors as landmarks at ground + 24 m, as F5 did.

| row (target) | today | F2 | F3 | F4 | F5 | F2+F3 | F2+F5 | F4+F5 | ALL no F4 | **ALL** |
|---|---|---|---|---|---|---|---|---|---|---|
| F1 gates on 1,000 m arc (6-12) | 6 | **5 fail** | 7 | 8 | 6 | 6 | **5 fail** | 8 | 6 | 7 |
| F2 foot-route rocks (<= 0.5) | 2.767 | **0.307** | 2.767 | 2.767 | 2.749 | **0.307** | **0.305** | 2.749 | **0.305** | **0.305** |
| F2 tank-lane rocks (<= 0.4) | 1.076 | **0.307** | 1.089 | 1.058 | 1.070 | **0.358** | **0.309** | 1.056 | **0.359** | 0.413 FAIL |
| F3 top mesh share (<= 0.25) | 0.468 | 0.468 | **0.195** | 0.468 | 0.465 | **0.192** | 0.465 | 0.465 | **0.190** | **0.190** |
| F3 sizes / stand class (>= 200 / >= 400) | 9 / 0 | 9 / 0 | **1758 / 2462** | 9 / 0 | 9 / 0 | **1749 / 2488** | 9 / 0 | 9 / 0 | **1749 / 2488** | **1749 / 2488** |
| F4 hops > 54 m (<= 0.1) | 0.237 | 0.434 | 0.237 | **0.025** | 0.237 | 0.434 | 0.434 | **0.025** | 0.434 | 0.189 |
| F4 worst hop / p90 (<= 120 / 60 m) | 556 / 124 | 756 / 232 | 556 / 124 | 502 / **28** | 556 / 124 | 756 / 232 | 756 / 232 | 502 / **28** | 756 / 232 | 600 / 82 |
| F5 spacing median / p10 seen (<= 300 / >= 3) | 408 / 1 | 408 / 1 | 408 / 1 | 408 / 1 | **285 / 3** | 408 / 1 | **285 / 3** | **285 / 3** | **285 / 3** | **285 / 3** |
| F6 rays > 400 m (<= 0.12) | 0.236 | 0.240 | 0.237 | 0.228 | 0.234 | 0.237 | 0.238 | 0.226 | 0.235 | 0.229 |
| RW second level 30 m (0.2-0.3) | 0.060 | 0.060 | 0.060 | 0.060 | 0.066 | 0.060 | 0.066 | 0.066 | 0.066 | 0.066 |
| RW sector A second level (<= 0.15) | **0.006** | **0.006** | **0.006** | **0.006** | **0.014** | **0.006** | **0.014** | **0.014** | **0.014** | **0.014** |

- Unchanged in every arm: F1 tank-passable share (0.99), F1 distinct paths 15, quadrants 1, F1 narrowest p10 16 m (F2: 17.9), RW pockets 0.
- Full per-arm outputs: q1/q1_<arm>.txt.

## Counts vs the S3 baseline (counts.py, S3's rules; counts.json)
| arm | ring instances | map instances | rock MultiMeshes (map / touching ring) | ring triangles | worst bodies within 300 m (where) |
|---|---|---|---|---|---|
| today | 4,873 | 27,357 | 244 / 27 | 6.01 M | 280 (1,925, -125) |
| F2 | 4,873 | 27,357 | 244 / 27 | 6.01 M | 301 (550, 75) |
| F3 | 4,873 | 27,357 | **280 / 63** | **7.99 M** | 280 |
| F4 | 5,601 | 28,085 | 244 / 27 | 6.89 M | 319 (525, 125) |
| F5 | 4,905 | 27,389 | 252 / 35 | 6.10 M | 280 |
| ALL without F4 | 4,905 | 27,389 | 288 / 71 | 8.10 M | 301 |
| **ALL** | **5,633** | **28,117** | **288 / 71 (+44)** | **9.30 M (+55%)** | **342** (550, 75) |

- My grid (25 m) and cell-touch rule give 27 MultiMeshes and 280 worst bodies for today. S3 gave 26 and 278 (coarser grid); the differences are method only.
- rockbake adds 0 draws and 0 bodies (it only adds a texture).
- Note for the PC rows: F3's triangle cost (+1.98 M) is the biggest single item. the PC draw rows should read rendered primitives, not only draws.

## Pairs that interact (measured)
- **F2 x F3 (F2 moves rocks that F3 resizes):**
  - all 993 moved rocks fall in F3's ring;
  - 992 of them get a different F3 mesh or size than they would unmoved, because F3 hashes the position;
  - their footprints grow by median 1.11x, p90 1.95x, max 2.78x.
  - Effect: the F2 tank-lane share goes 0.307 -> 0.358 (still PASS, margin 0.093 -> 0.042).
  - Overlapping rock pairs in the ring: F2 407, F2+F3 551, ALL 608 (deep overlaps 100 / 133 / 181). More rocks interpenetrate when F3 grows the moved ones; it is a look item.
  - **Fix if wanted:** F3 could keep the mesh hash on the rock's ORIGINAL position (moves.json `from`), or cap scale for rocks F2 placed in clumps.
- **F2 x F4:**
  - F2 clears the spokes that F4 lines with cover. With both on: F4's hop share 0.025 -> 0.189 (FAIL), and F2's tank-lane share 0.307 -> 0.413 (FAIL), because F4's clumps sit near the tank lanes.
  - Geometry: no F4 rock within 3 m of an F2-moved rock (min 4.1 m, 3 within 8 m), because F4 kept 4 m from TODAY's rocks.
  - The rulings already park F4 until the pocket routes exist. **Do not ship F2 and F4 together as built.** F4 must be re-placed on F2's moved layout.
- **F4 x F5 (clumps vs tors):** no conflict.
  - Nearest F4 rock to a tor centre: 69 m (23 within 120 m, which is fine: tors are about 30 m across).
  - q1 rows are independent (F4+F5 = F4 alone and F5 alone).
  - F2-moved rocks keep at least 63 m from tor centres (0 within 60 m).
- **F5 x NE neck pocket:** T1 (660, -780), T3 (820, -980) and T5 (1,020, -1,140) all sit on bearing 39-41° (NE), at 1.0-1.5 km. That is where pocket B ("NE/E layered rock pocket with neck choke", 300-600 m across; no coordinates drawn yet) is meant to go.
  - Three tors in a straight line on one bearing look placed. They may also block or duplicate the pocket's 25-40 m gate-post stacks.
  - **Recommend:** when pocket B is drawn, either make T1/T3 its gate posts (move them onto the neck ends, data only: x/z in tors.json) or move them out of the pocket.
  - After any move, re-run F5's q1 (p10 margin is thin: exactly 3.0).
- **rockbake x F2/F5:** both are read correctly through Loader.json (moved spots used; tor pieces are over 8 m, so they are not baked). Only F3 needed the glue above.
- **F4's gauge with every env on:** RC-1 ("data default off") FAILs only because the env says on. That is expected, and the rest pass.
- **F2's gauge with F5 on:** FAILs on "none added" (33,510 vs 33,478), because the tors are appended. Both gauges assume they are alone: expected, not a bug. F2 alone PASS; F5 with everything on PASS.

## Files
- T1_ALL.diff: 33 files: F2 + F4 + F5 + F3 + V3 + the loader merge + 2 glue edits + tests/v70t1all/t1_dump.gd.
- q1_table.md, q1/, counts.py / counts.json, run_arm.sh (P2 + q1_check per arm).
- logs/: apply, parse, gauges with all on.
- SHA256.txt.
