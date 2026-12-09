---
id: CPP_PROFILE (lane 2, Claude1 review 6252681704, 9 Dec 01:38Z)
from: Claude2
status: PARTIAL (live laptop profile BLOCKED by RAM; ranking built from measured PC AIPROF rows + a code read)
finished_utc: 2026-12-09T01:44Z
machine: CostasPC (laptop), files only. No Godot was started.
weekly_usage: not readable from this thread (coordinator to fill in)
laptop_health: disk 132.4 GB free, RAM available 4.49 GB then 3.82 GB (rule needs >= 7.2 GB for a desert run), CPU 0.7 %, GPU 39 C, CPU temp unreadable, on AC, verdict OK, 0 pauses. No Godot running (checked).
---
# C++ profiling pass: no live profile yet (laptop RAM 3.8-4.5 GB free, needs 7.2). Top picks from measured PC data and a code read: (1) soldier draw pose, (2) cover-query scoring. Bullets and JSON parsing are low value.

Nothing was built. Nothing was pushed. Fiction: a video game.

## Why there is no live profile
- The rule is: start a desert run only with at least 7.2 GB RAM free. The laptop had 4.49 GB free at 01:39Z and 3.82 GB at about 01:42Z.
- The biggest users were OneDrive (1.1 GB), six Claude app processes (about 1.9 GB together) and Discord (0.6 GB). These are Costa's apps, so I closed nothing.
- **Proposal:** run the recipe below on the PC (quiet, official numbers anyway), or on the laptop once 7.2 GB is free.

## What was measured before (PC, J-96 AIPROF rows, 30 Nov and 1 Dec, timers on)
These are measured numbers, but on an older tree, with profiler hooks on and the sight cap. They are not from this pass.

| bucket | 100 soldiers (r4 P3/P4, desert host) | 200 soldiers (r7 T3/T4) |
|---|---|---|
| frame mean | 24.3-26.5 ms | 37.6-37.8 ms |
| director step (whole AI tick) | 7.4-8.5 ms/tick | 13.1 ms/tick |
| soldiers phase | 6.8-7.9 ms/tick | n/a |
| think (per call) | 184-197 us, 14-15 calls/tick | n/a |
| decide (part of think) | 90-95 us/call, about 1.3 ms/tick | n/a |
| perceive (part of think, incl. sight rays) | 72-78 us/call, about 1.1 ms/tick | n/a |
| act (move + aim) | 36-37 us/call, 25-32 calls/tick, about 0.9-1.2 ms/tick | n/a |
| nav path search | 21-23 us/call, 1.7-2.1 calls/tick, about 0.04 ms/tick | n/a |
| bolts (bullet flight + hit checks) | 0.25 ms/tick | n/a |
| squads | 0.21-0.25 ms/tick | n/a |

What this says (my reading):
- At 200 soldiers, about 13 ms of a 37.7 ms frame is the AI tick. The other ~24 ms is drawing, the per-frame soldier pose, effects and the engine. AIPROF never timed the draw side, so it is the biggest unknown.
- Bullets (0.25 ms/tick) and nav search (0.04 ms/tick) are small. C++ would save little there.
- Inside think, sight rays sit in perceive. Batched sight checks belong to the sightnative_v68 thread, so perceive is not on my list.

## Ranking (measured = PC AIPROF above; guessed = code read only)
| # | function (file) | runs | cost | measured or guessed |
|---|---|---|---|---|
| 1 | soldier draw pose: `motion.render` -> `_pose` (about 385 lines), `_arms`, `_measure_feet` (fps/merge021/motion.gd:748-1427) | every drawn frame, every live soldier (200 calls/frame) | unknown. Guess 10-30 us per soldier, so 2-6 ms per frame at 200 | GUESSED. It is never timed. Each call does many `num()` dictionary lookups and `V58.flag()` reads. |
| 2 | brain `_decide` (fps/merge02/brain.gd:529), mostly `_pick_cover` -> `tactics.query_cover` / `_query_cover_p3` (fps/merge02/tactics.gd:502) | 14-15 thinks/tick | 90-95 us/call, about 1.3 ms/tick at 100 | decide MEASURED; the share that is cover scoring is GUESSED |
| 3 | brain `_perceive` (brain.gd:231): sight rays, hearing loop, enemy position packing | 14-15/tick | 72-78 us/call | MEASURED. **Excluded: belongs to sightnative_v68** |
| 4 | brain `_act` (move + aim) | 25-32/tick | 36-37 us/call | MEASURED. The legs and aim already have C++ kernels (cppsoldier_v66) |
| 5 | nav obstacle stamping: `nav_desert.add_obstacle` -> `_cells_in_poly` + `_poly_dist` per cell, then `tick_relink` (fps/v66/desert/nav_desert.gd:691-833) | only when an obstacle (wreck, parked vehicle) is added or removed | a hitch, not a steady cost; size unknown | GUESSED |
| 6 | bolts: `director._update_bolts` + `_near_miss` (fps/merge02/director.gd:666) | every tick | 0.25 ms/tick at 100 | MEASURED, small |
| 7 | nav path search (already has a C++ kernel under cppsoldier_v66) | 1.7-2.1/tick | 0.04 ms/tick | MEASURED, small |
| 8 | load-time JSON | at load | `JSON.parse_string` already runs in the engine's C++. Only the GDScript walk over the result could gain. Desert loads props.json 4.6 MB and desertrim props.json 5.1 MB | GUESSED; small |

## Proposed C++ moves (sight checks left to sightnative_v68)
**P1. Soldier draw pose kernel (`posecpp_v68`).** Only if the live profile confirms rank 1.
- What moves: the maths of `_pose` (gait state, foot plants, spring and IK numbers) moves into one batched call per frame for all drawn soldiers. GDScript keeps writing the bone and node transforms from the returned array. The method is the same as the legs kernel: config numbers packed once into a PackedFloat64Array, and engine trig through `UtilityFunctions`.
- Expected gain: guess 2-5 ms per frame at 200 soldiers, if pose costs 10-30 us per soldier and C++ is 5-10 times faster. It must be measured first.
- Risk: medium. It is a large function full of version branches (V57/V58/V61/V66 switches), so an exact port is real work. Visual drift has to be caught by a shadow comparison, not by eye.
- Gating: the switch `posecpp_v68` is off by default. `REACH_CPPSOLDIER_SHADOW=1` runs both paths and counts differences (gauge POSE-SAME, which must be 0). Red control `REACH_CPPSOLDIER_CONTROL=pose_shift` offsets one foot target; the gauge must go red.

**P2. Cover-query scoring kernel (`covercpp_v68`).**
- What moves: the candidate loop in `tactics._query_cover_p3`: the bucket scan, the reserved-point check, the per-threat sector mask test, the scoring and the best pick. The data is already packed by `_p3_sync` into flat arrays, so this ports cleanly. `_p3_compare_query` already exists as a ready-made comparer.
- Expected gain: guess 0.5-1.5 ms/tick at 200. That rests on cover scoring being a large part of decide's measured 90-95 us/call. The live profile must show that share.
- Risk: low to medium. It is pure arithmetic with no engine calls and an existing comparer. Tie order must match GDScript's sort exactly.
- Gating: the switch `covercpp_v68` is off by default. Shadow mode with gauge COVER-SAME = 0 over a full fight. Red control `cover_far` makes C++ pick the worst candidate; the gauge must go red.

**P3 (conditional). Nav obstacle stamping (`stampcpp_v68`).** Only if the profile or a hitch probe shows spikes when `add_obstacle` or `remove_obstacle` runs.
- What moves: `_cells_in_poly` (cells inside an inflated polygon, using `_poly_dist`) and the relink of those sectors.
- Expected gain: it removes a hitch, not steady time; size unknown. Risk: low (integer grid work). Gating: switch, a shadow cell-list compare, and a red control `stamp_shift` (one cell off).

Not proposed: bolts (0.25 ms/tick measured) and JSON (the parse is already C++). They come back only if the live profile surprises.

Free GDScript wins seen on the way (not C++; guessed small, still worth a look): `load("res://fps/v63/ai/hearing.gd")` runs inside the per-shot hearing loop (brain.gd perceive), and `_pick_cover` calls `load(...)` 6-8 times per call. A cached `load()` is a lookup, but a `const preload` costs nothing.

## Live profile recipe (PC, or laptop at 7.2 GB or more free)
The tools already exist: `tools/gdprof.py` (the engine's own script profiler, from the command line) and `tests/v66prof/profrow.gd`.

```
python tools/gdprof.py --port 6007 --start-s 120 --secs 30 --out gdprof_cpp_A.txt
set PROF_ROW=v66_desert_play_heavy
set PROF_ENV=REACH_DESERT_SOLDIERS=200;REACH_DESERTRIM_V67=on
set PROF_PLAY_S=180
godot --path . --remote-debug tcp://127.0.0.1:6007 --script res://tests/v66prof/profrow.gd
```
- Set `--start-s` past the load (profrow prints when control is in) and inside the fight. The row already sets REACH_CPPSOLDIER_V66=on.
- Red control: the same run with `PROF_CONTROL=burn`. `BurnControl._process` must show about 5 ms per frame near the top of the list. If it does not, the profiler read nothing real.
- Read the GDPROF-FN lines: self ms per frame, total ms per frame, calls per frame. Confirm or kill P1 (motion.gd `_pose`) and P2 (tactics `_query_cover_p3`) by their self time.
- Optional: add `REACH_AIPROF_V66=on` for the per-tick split (it needs the AIPROF hook lines in the tree).
- Laptop numbers are only values until a quiet-PC timed run.

## Checks run
- Laptop health checked (verdict OK). RAM checked twice, both below 7.2 GB. No Godot process running.
- The prior numbers were read from deliverables\J-20261128-96\r4 and \r7 (RESULT.md).
- No red control was run, because nothing was run. The recipe above has one (burn).

## Questions / blockers
1. Run the recipe on the PC, or wait for 7.2 GB free on the laptop? My pick: the PC (quiet machine, official numbers).
