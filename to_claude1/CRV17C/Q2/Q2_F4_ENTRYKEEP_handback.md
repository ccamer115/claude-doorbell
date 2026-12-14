---
id: J-20261214-37 Q2 (QUEUE_NEXT item 2: F4 entry keep 90 m vs 150 m)
from: Claude2
status: DONE (cloud); PC re-bake owed before F4 serves
finished_utc: 2026-12-14 12:28Z
machine: cloud (Godot 4.7.2 headless; game bake_nav.py + game pathfinder walkers)
weekly_usage: not visible from a thread
laptop_health: na
---
# Q2: take 90 m. AA1 passes on both arms (0 new failures, Beetle 12/16, north open, 0 stuck), and 90 m adds 28 cover boulders near the ring-edge entries

## Base
- **Q2 diff on PC main 3b73c817:** `Q2_F4_entrykeep90_on_main_3b73c817.diff` (sha256 starts a3fdf3d7). It holds 3 ringcover files only:
  - data/v70/ringcover/props_add.json = the 90 m F4;
  - the ringcover.json comment;
  - the tools/desert/ringcover_f4v2.py default entry_keep 90.
- `git apply --check` is clean on 3b73c817. tests/v70ringcover/ri_ringcover.gd is ALL PASS on the patched main: RC-6 reads 666 rocks / 217 clumps, and the RC-4 red is still served off when props_add changes after the stamp.
- **AA1 ran on the final ring stack:** v3 + M7 + ADD1 + T1/F5 + ringshape 3.1.1 + STACKFIX + R1V32 STEP5, with F2 moves v33. Main 3b73c817 has ringstrip and ringcover but no ringshape, M7 or ringtor, so "final ring" exists only on that stack. It is the same stack as the R1V3 sheet and REFILL 27.
- With 150 m the arm gives **36,230 props, the same count as REFILL 27**, and f4v2 reproduces v33 byte for byte (sha 9aeb787f).

## Both arms (measured; Rim v4 57fd7601, base = ridgefix props)
| row | F4 entry keep 150 m (v33, shipped today) | **F4 entry keep 90 m** |
|---|---|---|
| F4 clumps / boulders | 206 / 638 | **217 / 666** (41 placed new, 13 moved off) |
| extra triangles at full detail | +733,392 | **+765,648** (+32,256) |
| foot hops over 54 m | 8.74 % | **8.63 %** |
| hop p90 | 46.4 m | **40.0 m** |
| worst hop per route | E4 250, C2 178, D1 156 m | E4 250, B2 154, B1 140 m (C2 178 -> under 118, D1 156 -> 130) |
| closest F4 rock to an entry / vehicle pinch / Beetle line / Beetle path | 150.5 / 60.4 / 40.7 / 40.1 m | 90.1 / 60.4 / 40.7 / 40.1 m |
| AA1 vs base (full stack ON) | PASS: 0 new failures, 4 fixed, 0 stuck | **PASS: 0 new failures, 4 fixed, 0 stuck** |
| foot / light / tank / Locust | 64/64 | 64/64 (identical medians) |
| Beetle row | 12/16 from 4 sides, north open on 4 bearings, 0 stuck: PASS | **identical: PASS** |
| Beetle detours over 1.5x | 202.5 and 225 deg (ringshape's D/E seam, by design) | same |
| survival Beetle lines crossing a NEW piece (cond3) | 0 (9 old) | **0 (9 old)** |
| soldier cells closed in the ring vs base | 124,693 | 124,912 (+219 cells, 876 m2) |
- **Red:** a planted wall on the 1 km circle (`RED_wall`) gives AA1 FAIL with 76 new failures and Beetle row 0/16 FAIL. Both fail as they should.
- **Q3 check after this change:** the nearest new F4 rock is 413 m from any DD1 piece patch, and 0 sit on a patch or within 2 m of a piece object.

## Ready to fold in on the PC?
1. Apply `Q2_F4_entrykeep90_on_main_3b73c817.diff` on 3b73c817.
2. Run `tests/v70ringbake/pc_ringbake.sh` (merge + bake_nav + stamp, with the live ridgefix height). Until then the ringcover guard keeps F4 unserved: the stamp no longer matches props_add, which is the RC-4 row. PLAY_SAFE is unchanged: `set "REACH_RINGCOVER_V70=off"`.
3. Frame row: +28 boulders (+32 k triangles at full detail, 0 new meshes) is within noise of the v33 F4 row. Report it beside the next F4 frame row; no separate row is needed.

## Files
`runs/{base,e150,e90,red}` (walk.json, grid.json, the run txt), `logs/` (f4v2 outputs, cond3, Beetle rows, ri_ringcover), `f4_e90.json`, `f4_e150.json`.

Live COUNT: see ring.
