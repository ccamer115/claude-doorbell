# R4 (refill 28) C++ lane scouting: top 5 GDScript hot spots in a 200-soldier fight (Claude2 cloud, 15 Dec ~08:30Z)

Tree: 40c89b29 (11273cdc + MAIN_11273cdc_to_40c89b29 diff; cloud stk branch m40 9297150f), perfmon_v70 ON in data. Rig diff (test only): R4_cppscout_rig_on_40c89b29.diff.
CLOUD CPU NUMBERS: shares and ratios are the finding; real ms come from the PC (row owed below).

## How it was measured
- tests/v70cppscout/scout.gd: the des_skirmish fight of tests/v70replay (real director, real C++ brains), 200 soldiers, seed 2, headless --fixed-fps 60, 20 s warm-up then 60 s (3,600 ticks) measured.
- Godot's own GDScript profiler (per-function self/total time and calls), read through the remote debugger: tests/v70cppscout/profsrv.gd is a tiny debugger server; scout.gd turns the "servers" profiler on/off with EngineDebugger. Full table: PROFILE_200_cloud.tsv. Groups: CLUSTERS.txt.
- Same fight without the profiler: wall 18.17 ms/tick, director step 15.55 ms/tick (squads 0.56, soldiers 13.05, relax 0.26, bolts 1.12 = the perfmon_v70 systems). With the profiler: 21.9 ms/tick; kills 95 / shots 4,768 identical both ways (the profiler does not change the fight).
- GDScript self time = 12.48 of the 15.55 ms director step: the fight is GDScript-bound, and FLAT: no function is above 0.56 ms/tick. The win is in moving whole per-soldier passes, not single functions.

## Top 5 (cloud ms per physics tick, 200 soldiers; saved = 80% of the moved GDScript self time, a GUESS until a first cut is timed)
| # | pass | GDScript self now | expected saved | what moves to C++ | already native |
|---|---|---|---|---|---|
| 1 | Motion + pose: walk step, legs, floor walk, hit-rig pose (motion_sim, cpp.gd glue, hitrig.pose, floorwalk) | 2.65 (21%) | ~2.1 | one batched reach_soldier call per tick for all plain-floor walkers: legs + walk + hit-rig joints written from the soldier store (today: 3 GDScript<->C++ round trips per soldier, cpp.gd glue alone 0.6 ms) | legs_core / legs_walk kernels, ReachSoldierStore |
| 2 | Perception: who each soldier sees (_perceive, _can_see, learn, contacts, target, amalair/riderfire/crew gates) | 2.68 (21%) | ~1.9 (allies_of 0.33 is already cut by N32 aihot_v70, not in 40c89b29) | per brain: the 8-nearest loop for plain soldier pairs (cone, ray budget, 2 LOS rays, belief write) in one call; special cases (riders, craft, seated player, turrets) fall back to GDScript | Brains.nearest worker, sightnative_v68 ray batch |
| 3 | Shots, hits, near-miss, bolts (soldier_hits grid/box rays, npc60 grid, bolt update, fx sample) | 1.53 (12%) | ~1.2 | hit grid build + box rays + near-miss grid in one native hit query | reach_sight casts |
| 4 | Per-frame draw pass (crowd.take, _phase_bin, desfar steps, soldraw) | 1.37 (11%) | ~1.1 | one CrowdPass per frame over all soldiers (today: each soldier's _process calls take(), 646k calls/min) | - |
| 5 | Cover + squad spacing (spread_v571 _hg_build, aigren cluster, squad.tick, tactics cover query, cohesion) | 1.41 (11%) | ~1.1 | spread grid build + cover query | - |
Rest 2.83 ms/tick = brain think/act glue, director step glue, objectives (not one pass).

Ranking is by expected ms saved; #1 and #2 are within noise of each other, #1 ranks first because its C++ side already exists (kernels + store) and the cost is the round trips.

## First cut of #1: NOT cheap, not shipped
A batched motion+pose call has to be bit-identical with the GDScript walk (cpp.gd keeps a shadow check, legs_diff) and needs a reach_soldier rebuild + Windows DLL (laptop/PC). That is a lane job (L), not a scouting cut. Plan: (a) ReachSoldierStore gains step_all(dt, cfg) returning the legs+walk answers for every plain-floor slot; (b) cpp.gd calls it once per director.step and applies per soldier from the packed answer (no per-soldier walk_in); (c) hit-rig joints from the same answer; gauge = replay A/B byte-identical (tests/v70replay) + legs_diff 0, red = a planted 1e-6 drift.
Found on the way (cheap, GDScript, for a perfload follow-up): cpp.gd walk_in() calls load() up to 3 times per soldier per tick (mammoth_floor / bastion lines, Bastion GB3b hook) - not in perfload_v70's cached list.

## Checks
- profsrv red: run with no game connected (--wait=8) -> "PROFSRV FAIL no game connected", exit 1. Green: "PROFSRV PASS total table 400 functions, 3600 frames".
- scout prints "SCOUT PASS done"; profiled and unprofiled runs give the same kills/shots.

## PC row owed
Run on the PC tree (Windows): profsrv.gd in one Godot, then scout.gd with --remote-debug tcp://127.0.0.1:6077 -- --n=200 --warm=20 --secs=60; send the TSV. That gives real ms per pass for the C++ go/no-go.
