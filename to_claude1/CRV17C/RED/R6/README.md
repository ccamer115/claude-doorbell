# R6 c2-e1: C++ soldier checkpoint (planned Tue 8 Dec, due 10 Dec). Claude2 cloud, 14 Dec 2026. Fiction: a video game.

## Verdict: CLOSED as a checkpoint (what landed is listed with proof) + RESCOPED (one plan below). No code in this item.
The E1 checkpoint was "where is the C++ soldier lane vs the 200 NPCs at ~120 fps target". Checked on PC main 3b73c817 (cloud copy = cb14c736 + MAIN_cb14c736_to_3b73c817.diff).

## Landed on main (evidence)
| piece | state on 3b73c817 | proof |
|---|---|---|
| reach_soldier DLL: ReachSoldierKernels (legs, crowd_fill), ReachBrainPool, ReachNavGrid, ReachSoldierStore, ReachCapsules, ReachPose | source on main (RV-2), DLL shas pinned | native/README.md, bin/DLL_SHA256.txt (aca34c5d / b7434fdd, land-crash-2) |
| C++ legs/aim kernels | ON | data/v66/cppsoldier.json cppsoldier_v66 true |
| brains on worker threads (C++ pool) | ON in play; goldens run lockstep | tests/golden/README.md RR-5 (Costa OK 12 Dec 15:53Z) |
| soldier hit boxes in script (no per-soldier physics bodies; ~10 AnimatableBody3D less a soldier; this tick's pose) | landed | RR-6a + RR-6a-m (Costa OK 12 Dec 14:40Z), fps/soldier_draw/soldier_hits.gd |
| far soldiers' hit boxes no longer a step behind | ON | CRV17C F4 farhitnow_v70 |
| ReachPose pointer guard | ON in data, but no game script creates a ReachPose yet (only the guard helper names it), so it guards nothing in play today | data/v70/poseguard.json; CRV17B/2 finding |
| reach_sight 1.1 near_nodes fix | ON in data | data/v70/sightcast.json (needs the 1.1 DLL; version gate refuses 1.0) |
| hearing scan in C++ | ON | data/v68/sightnative.json hearnative_v68 true |
| pair spread (reach_ai ReachPairs) | landed | native/reach_ai |
| brain safety (A6) | ON | data/v70/a6fix.json brainsafe_v70 true |

## Not landed / still open
- sightnative_v68 (sight checks in one C++ call per think): OFF in data.
- soldierstore_v66, hitcache_v66: OFF.
- CPP_PROFILE (9 Dec) picks P1 pose kernel (posecpp, guess 2-5 ms/frame at 200) and P2 cover scoring kernel (covercpp, guess 0.5-1.5 ms/tick): not started; both were gated on a live profile that never ran (laptop RAM).
- No AIBUDGET 200 number on the current tree. Last measured: 37.7 ms/frame at 200 soldiers (PC, 30 Nov-1 Dec, older tree, timers on); AI tick 13.1 ms of it.
- Windows DLLs with poseguard + sightcast: cloud-built in CRV17B/DLL (13 Dec), not yet installed/run on the PC (Wine can't load-test in the cloud).

## Rescope plan (one paragraph)
E1 becomes a measuring step, not a build step: on the next quiet PC window (after 8 pm ET), install the CRV17B/DLL pair (reach_soldier with poseguard, reach_sight 1.1), run the NOERR boot row, then tests/v63/aibudget/run.sh at 100 and 200 soldiers plus one gdprof capture (CPP_PROFILE recipe: v66_desert_play_heavy, REACH_DESERT_SOLDIERS=200, Rim ON, 30 s from 120 s) on 3b73c817 + R8 diff. That gives the real 200-soldier frame and the split between AI tick and draw-side pose. Then: if the soldier draw pose is over ~2 ms/frame, build P1 posecpp_v70 (batched pose maths, shadow compare POSE-SAME = 0, red pose_shift); if cover scoring is over ~0.5 ms/tick, P2 covercpp_v70 (shadow COVER-SAME = 0, red cover_far); sightnative_v68 goes ON only if its exact-answer gauge passes with the 1.1 DLL. Anything under those lines is closed as not worth it. Target date for the build half: Wed 16 Dec, after the number; Claude2 owns the code, the PC owns the timing (rule 1, rule 3: tried before cut).

## PC rows owed (exact)
1. Install CRV17B/DLL (SHA256.txt there) into bin/; boot NOERR row; `tests/v70poseguard/poseguard.gd` and `tests/v70sightcast/sightcast_gauge.gd` PASS, reds FAIL.
2. AIBUDGET 100 and 200 (tests/v63/aibudget/run.sh), quiet PC, 3 runs each.
3. gdprof capture per CPP_PROFILE recipe at 200 soldiers.
Laptop alternative only with >= 7.2 GB RAM free (measured 3.8-4.5 GB on 9 Dec).
