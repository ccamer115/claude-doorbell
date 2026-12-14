---
id: JOB 2 of JOB_HAWK_FLOAT_BEETLE_WALK_2026-12-14 (beetlewalk_v70)
from: Claude2
status: DONE (cloud); laptop/PC frame row and in-desert look owed
finished_utc: 2026-12-14 13:40Z (date -u 13:37:32Z at packing)
machine: cloud (Godot 4.7.2 linux, headless + xvfb opengl3; real Scarab R5c model, real rockfit rock bodies)
weekly_usage: not visible from a thread
laptop_health: na
---
# The Titan Beetle now walks across boulders: its feet stand on the rocks. Packed boulder field: 261 m ON vs stuck at 61 m OFF. No foot slide, nothing drawn goes into a rock, cliffs still stop it. Default ON.

STATUS: beetlewalk_v70 DONE cloud, default ON, PLAY_SAFE `set "REACH_BEETLEWALK_V70=off"`, diff db9d7bc5 on main 3b73c817 (apply --check clean), 12 courses green + 4 reds red, AA1 Beetle row 12/16 -> 15/16 (planner proposal), film 72 s 8.0 MB. Owed: PC/laptop frame row, desert look check.

## Diagnosis first (measured, before any change)
Test: `tests/v70beetlewalk/bw_course.gd`. The real Beetle (Scarab package, R5c model sha 0542c392 from J-98's model zip, its own walker rig) walks at the survival speed (4.5 m/s) for 60 s over a course of real rock bodies (the rockfit_v68 height fields `desert_game_node._rock_bodies` builds), driven by a stand-in AI driver through the rig's own driver door. 270 m is a clear walk.

- **Why it "runs into rocks": the rig never let a Beetle foot stand on a rock.** Not the body, not physics, not the nav route (body/hip/knee box refusals: 0 on every boulder course).
  - The footing test (`rig.gd _footing`) took a spot only if (a) every sole point was within `foot_flat_m` 2.5 cm of the ground and (b) a box the size of the FOOT part's whole AABB (3.9-4.6 x 5.0-5.6 m, the whole lower leg) up to 2.5 m above the sole touched no prop.
  - So near any boulder the foot searched up to 7 m for open sand. Out of 115 plants per run, **0 stood on a rock** in every OFF run.
- **What blocks it today, by obstacle class (OFF):**

| course | what it is | OFF result |
|---|---|---|
| cleat / sail / table rows | 9 boulders across the path, every 6 m | crosses (dodges to sand, body walks over) |
| clump | two F4-style clumps of 5 on the foot lines + 3 | crosses (dodges) |
| keel / saddle rows | 3.6 m / 5.4 m outcrops, 18 m apart | crosses (straddles the gaps) |
| **dense** | boulder grid every 4 m, 34 m deep | **stuck, 61 m** (404 footing refusals) |
| **carpet** | packed table boulders, 42 m deep | **stuck, 61 m** |
| **scatter** | 40 boulders in a 60 x 160 m corridor | **slowed, 145 m, never through** |
| **stair row** | 6.9 m outcrops | **stuck, 70 m** (341 foot-box refusals) |
| cliff | two cliff_brow walls | stuck, 47 m (correct: a wall) |

## What beetlewalk_v70 changes (fps/v65/walker/rig.gd hooks + fps/v70/beetlewalk/beetlewalk.gd, Scarab only)
1. **The foot's own space is its drawn shin and ankle.** The 2.5 m box round the whole lower leg is replaced by the fitted cells of the FOOT and ANKLE parts' drawn mesh (the same cells the body test already builds), cut just above the pad. The pad stands on whatever is under it; the shin may not enter a rock.
2. **A pad may stand on a rock.** The pad is seated on the surface under it (walkerfeet_v66's seat). On a rounded top whose corner plane leans past 30 deg, the pad is kept level and lowered until it touches. Rules: no point sunk more than 5 cm, at least 3 of 10 pad points within 15 cm, no point hanging over 60 cm, lean at most 30 deg (data/v70/beetlewalk.json values).
3. **Unchanged:**
   - NO-FOOT-SLIDE: a planted foot is never moved.
   - Gait, swing arc, reach gating, the body and leg wall tests.
   - Rocks are not moved or cleared, nothing is re-aimed, no physics.
   - The Locust keeps today's footing (`values.walkers` = scarab).

## Checks (ON vs OFF, same course, same seed; logs/courses/)
| course | OFF dist / on-rock plants | ON dist / on-rock plants | ON verdict |
|---|---|---|---|
| flat | 261.3 / 0 | 261.3 / 0 (identical gait) | PASS |
| cleat, sail, clump | 261.3 / 0 | 261.3 / 0 | PASS |
| table | 261.3 / 0 | 244.2 / 2 | PASS |
| keel, saddle | 261.3 / 0 | 261.3 / 0 | PASS |
| **dense** | **61.0 / 0 FAIL** | **261.3 / 3** | PASS |
| **carpet** | **61.0 / 0 FAIL** | **261.3 / 15** | PASS |
| **scatter** | **145.2 / 0 FAIL** | **224.1 / 1**, through at 51 s | PASS |
| **stair** | **70.5 / 0 FAIL** | **256.6 / 0** | PASS |
| cliff | 47.1 stopped | 47.1 stopped (must stop) | PASS |

Every ON course reads:
- **SLIDE:** standing foot drift at most 0.0020 m (bar 0.01).
- **CLIP:** deepest drawn foot pad, shin, knee, hip or body point inside a rock at most 0.03 m (bar 0.15). This is measured on 13 parts' mesh points vs the rock height field.
- **SINK:** standing pad under the surface at most 0.035 m (bar 0.05).

**Reds, each seen failing on purpose:**
- `REACH_BEETLEWALK_V70=off` on carpet: PROGRESS FAIL (61 m).
- `REACH_BEETLEWALK_CONTROL=flatsole` on carpet: PROGRESS FAIL (62 m).
- `REACH_BEETLEWALK_CONTROL=noshin` on carpet: SINK FAIL (0.16 m).
- Rig control `no_footing` on sail: CLIP FAIL (0.58 m).

**Frame cost (cloud, rig us per walker tick, noisy: 2 renders ran at the same time):**
- Flat ground: 398 OFF vs 418 ON, the same code path.
- Boulder courses where both cross: OFF 330-415, ON 382-568, so up to about +0.15 ms per walker tick next to rocks.
- On the cliff, ON is cheaper (710 vs 1,141).
- Spikes: ON max 2.2-9.7 ms vs OFF 3.0-12.2 ms.
- Far Beetles tick every 4th frame (walker.gd), so the cost scales with Beetles within 150 m. **A laptop/PC before/after row is owed** (PC row below).

## R1v3 Beetle rows with beetlewalk ON (addendum 2) (logs/aa1/)
**Stack.** Measured on today's props and on the ring stack:
- ridgefix props + F2 v33 moves + F4 entry-keep 90 m (Q2 pick) + ringshape 3.1.1 pieces placed on Rim v4 = 36,226 props. M7/ADD1/T1-F5 are not in it (Q2's 36,230 had them).
- The OFF arm reproduces the R1V3 numbers exactly, so the stack is a fair stand-in:
  - Beetle 12/16 from 4 sides;
  - 202.5/225 deg detours 2.71x/2.53x;
  - 9 survival-line crossings, all old.

**Planner model.** The Beetle-size planner (scarab grid) is baked with boulders (mesh `boulder_*`, height <= 3.0 m) left out of its closed cells. Outcrops, cliffs and ringshape masses still close it.
- Switch: `DESNAV_SCARAB_WALKOVER=boulder` in tools/desert/bake_nav.py. Unset = today's bins byte for byte.
- The game does not plan on this grid today (the survival Beetle steers straight), so no shipped bin changes.

| row | ring stack OFF (today) | ring stack, beetlewalk ON (boulders walkable) | today's map OFF -> ON |
|---|---|---|---|
| Beetle reach (scarab grid) | 12/16, 4 sides, PASS | **15/16, 4 sides, PASS** (only 135 deg: spawn cell closed by terrain/outcrops, unchanged) | 12/16 -> 15/16 |
| Beetle detours over 1.5x | 2 (202.5 deg 2.71x, 225 deg 2.53x) | **0** (max 1.27x) | median 1.92x -> 1.00x |
| AA1 vs base (other movers) | PASS: 0 new, 4 fixed | **PASS: 0 new, 7 fixed**; foot / light / tank / Locust identical (64/64) | identical |
| scarab main share in the ring | 0.841 | **0.982** | 0.814 -> 0.980 |
| survival Beetle line crossings | 9 (all old) | 9 pieces crossed, **all boulders <= 3.0 m (cleat 1.4, table 2.3, sail 3.0): 0 it cannot walk over**; 0 new pieces | same 9 |

## Which rows become moot, which stay (PROPOSAL ONLY: no rule removed)
- **Moot for rock placement once beetlewalk is ON (proposal):**
  - C3 "survival Beetle lines crossing a NEW piece = 0", for boulders.
  - BR's Beetle reach rows *as a placement constraint* where the blockers are boulders.
  - HG heavy gate widths (Kilo 80.7 m, Hamlet 79.9 m): they existed only so a 24 m-radius walker fits between rocks.
  - The scarab-grid "main share" target.
- **Stay unchanged:**
  - Foot / light vehicle / tank / Locust AA1 rows (64/64, 0 new failures, 0 stuck). Tanks and light vehicles cannot step.
  - Every tank/vehicle hop, lane (>= 28 m, narrowest 45.4 m), pinch and gate row for wheeled/tracked movers.
  - Y1 ring_gates for vehicles and foot.
  - C1 tank-passable share.
  - BD rock bodies within 300 m (budget 400: a frame/physics budget, not a Beetle row).
  - RW, C5 sightlines.
  - The ship rules (ringshape only with F2, PC rebake and stamp first).
- **Proposed condition set for REFILL 30 / the ring (replaces the Beetle-specific ones; the others as listed above):**
  1. **BW-1 walk-over.** Every rock the survival Beetle's straight lines or the Beetle paths cross is either a boulder <= 3.0 m (the beetlewalk gauge's crossed classes) or listed as a deliberate wall. Gauge: bcross.py with the boulder filter must list 0 non-boulder crossings on the 16 lines (today 0).
  2. **BW-2 reach.** Beetle reach on the boulders-walkable scarab grid >= 12/16 from >= 3 sides, north open, 0 stuck (today 15/16). This replaces "wide heavy gates". Gates may narrow until BW-2 fails; outcrop/cliff masses still count as walls for the Beetle.
  3. **BW-3 rig.** `tests/v70beetlewalk/run_gauge.sh` green (every course PASS, cliff still stops it) with its 4 reds red, on any change to rocks' kinds or sizes.
  4. **BW-4 frame.** Survival with Beetles among boulders keeps the frame row (PC).
- **Note for the terrain owner:** "crossing" for the Beetle now means "steps over or onto". A crossing is only a problem when the piece is an outcrop or cliff mass it cannot get its feet onto. The rig crossed 3.6 m keel and 5.4 m saddle rows and a 6.9 m stair row only through the gaps (0 feet on them), so outcrops are not proven walkable and stay walls in BW-1/BW-2.

## Where it is (/mnt/project-files/CRV17C/HAWKBEETLE/BEETLE/)
- `BEETLEWALK_v70_on_main_3b73c817.diff` (sha256 db9d7bc5572bb58de2d7ed04369b84e3a5d67ac44dd2406928f443adaeb42c74). Headers (grep '^diff --git'), 6 files:
  - data/v70/beetlewalk.json (new, flags ON);
  - fps/v65/walker/rig.gd (hooks, +87/-6);
  - fps/v70/beetlewalk/beetlewalk.gd (new);
  - tools/desert/bake_nav.py (+14, env-gated, default byte-identical);
  - tests/v70beetlewalk/bw_course.gd and run_gauge.sh (new).
  - `git apply --check` is clean on a fresh 3b73c817 worktree.
- `BEETLEWALK_now_vs_new_720p.mp4`: 72 s, 1280x720, 30 fps, normal speed, 8.0 MB. 36 s OFF then 36 s ON on the packed-boulder course, 3 angles. Rocks are drawn as their collision tops (the rock art isn't in the cloud) on a flat stand-in floor.
- `logs/courses/` (every ON/OFF/red run), `logs/aa1/` (4 arms: walk.json, grid.json, nav_index, beetle_row, bcross, props sha, run script).

## Ready to fold in on the PC? (steps)
1. On 3b73c817: `git apply BEETLEWALK_v70_on_main_3b73c817.diff`, then import.
2. PLAY_SAFE: add `set "REACH_BEETLEWALK_V70=off"`.
3. PC/laptop rows owed:
   - **(a) frame row.** Survival to the Beetle waves, before (`REACH_BEETLEWALK_V70=off`) vs after: same pck, same walk. Read frame time and the walker tick (rig us_sum).
   - **(b) look check** with real rock art in the desert: feet on boulders, nothing through a rock.
   - **(c) laptop:** `tests/v66walkerfeet/test_walkerfeet.gd --veh=scarab` spawn/turn, both still PASS ON. The hangar boot doesn't run in the cloud.
   - **(d) optional:** bake the Beetle grid with `DESNAV_SCARAB_WALKOVER=boulder` only if a Beetle planner ever uses it. No bin change needed now.

## Questions / blockers (max 3)
1. Should the Locust get the same footing (`values.walkers` += locust)? It is off for now: Costa named the Titan Beetle.
2. Do you want the walker to *prefer* rock tops for drama? Today it plants on a rock when that is where the step lands, else on the nearest sand.

## Proposed next job
Desert look pass with real rock art plus the PC frame row. Then, if wanted, extend walk-over to keel/saddle outcrops with a measured "feet on outcrop" course before relaxing BW-1 for them.

Live COUNT: see ring.

## Rebase on main fec5a422 (2026-12-14T14:04Z)
- Diff: BEETLEWALK_v70_on_main_fec5a422.diff (sha256 336b162dfac68385...). Applied clean on a fresh fec5a422 worktree (git apply --check). 7 files: the 6 from the 3b73c817 diff plus data/v70/swreg.json.
- New since the 3b73 diff: swreg entries for beetlewalk_v70 (owner Claude2, born 70, default true) and REACH_BEETLEWALK_CONTROL; tests/v70beetlewalk/bw_course.gd warnings fixed (R2I: 2 integer divisions, 1 unused var, 1 unused preload).
- Gauges re-run on fec5a422 (logs/fec/): carpet ON PASS 261.3 m (15 feet on rock), carpet OFF red FAIL PROGRESS 61.0 m, cliff ON PASS (still stops 47 m).
- The 3b73c817 diff stays as it was; use the fec5a422 one on the new main.
