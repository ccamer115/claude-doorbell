# W9 perf self-check: 220 switches turned ON since 13 Dec 19:39Z scanned; 7 AIBUDGET suspects for the PC row, no timing claims (Claude2 cloud, 14 Dec ~20:30Z)
Base: cdd5b0f4 (cloud rebuild, same tree as W7). "Turned ON today" = every bool in a data/**/*.json `flags` table that is true on cdd5b0f4 and was false or absent on be98dcaf
(13 Dec 19:39Z, the last main before the 14 Dec landings): **220 switches** (55 OFF->ON, 165 new ON). Full list: SWITCHES_ON_SINCE_be98dcaf.tsv.
**Nothing here is timed.** MEASURED = counted from the code (call sites, loops, which function they sit in). GUESSED = my estimate of the cost; the PC AIBUDGET row is the only number that counts.
Earlier cloud measurement reused (T4, MEASURED on this rig class): load() of an already-loaded script 1.3-1.8 us; getenv 0.26 us; JSON file parse 11-40 us.

## What AIBUDGET runs (checked in tests/v63/aibudget/aibudget.gd)
The Kerel boarding garrison fight (fps/board/board.tscn), `--arm=on --n=100`, merge02 soldiers. So desert-only, survival, LAN and flight switches do NOT reach it.
19 of the 220 sit on that path (brain.gd / squad.gd / soldier.gd / director.gd / brains.gd / squad_v58 / foefire_v58).
Note: `--arm=base` forces only the V63 AI switches OFF, so **every V70 AI switch is ON in both arms**; the row's delta vs the stored baseline includes all of them.
To attribute, the PC can add the env-off arms below (each switch reads REACH_<NAME>=off).

## Ranked suspects for the PC AIBUDGET row (n=100)
| # | switch | what runs per tick (MEASURED from code) | cost guess (GUESSED) | PC arm to isolate |
|---|---|---|---|---|
| 1 | squadbrain_v66 + squaddecide_v66 (OFF->ON) | squad brain on the C++ workers shares contacts and picks every member's target; brain.gd:321/467 per think; decide_on() does a load() + store_on() each call | biggest unknown, could be a SAVING (one squad pick instead of 4 searches) or a cost (worker sync); direction not known | REACH_SQUADBRAIN_V66=off REACH_SQUADDECIDE_V66=off |
| 2 | aigren_v70 | brain.gd:1565 try_throw for every Covenant thrower in OPEN/IDLE/ADVANCE/MOVE_COVER/SEARCH with LOS: `_cluster()` loops ALL soldiers (aigren.gd:63) BEFORE the cheap range and squad-token checks | O(throwers x N) per think tick: ~8 thinking throwers x 100 = ~800 distance checks a tick, ~0.1-0.3 ms; cheap fix exists (do range + token checks first), not made here | REACH_AIGREN_V70=off |
| 3 | aifiremove_v70 | brain.gd:1578: movers in MOVE_COVER/SEARCH may now fire at a seen target | behaviour cost: more shots = more hitscan rays, damage calls, tracers per tick; size unknown | REACH_AIFIREMOVE_V70=off |
| 4 | hitfill_v70 | soldier.gd:206: Highborn types get extra hit boxes (Chest/Neck/Feet); tested only by a single-ray shot that missed every standard box | small per shot; spawn-time build; guess < 0.05 ms | REACH_HITFILL_V70=off |
| 5 | nearmiss_v70 + friendreact_v70 | per near-miss pass (director.gd:568/730, brain.gd:1704) and per death (squad.gd:159, loops squad members, re-score now) | event-driven, small; re-scores after deaths add target-scoring passes in a heavy fight | REACH_NEARMISS_V70=off REACH_FRIENDREACT_V70=off |
| 6 | moralebreak_v70 / aitells_v70 / sharecap_v70 / growcap_v70 | per squad tick or per bark/death; growcap trim() returns after one size check until 25% over cap | tiny (guess < 0.02 ms together) | each =off |
| 7 | aidiff_v70 | per-brain profile cached; "standard" level = all 1.0 multipliers, so no behaviour change in the Kerel fight unless REACH_AI_DIFFICULTY is set | ~0 on the row as run | REACH_AIDIFF_V70=off |
Not a factor on the PC today: sightcast_v70 (PC bin/ has the OLD reach_sight 1.0 DLL, README_MAIN_cdd5b0f4 3: sightcast only warns), friendline_v70 (loops LAN joiners only: 0 in the row), perfload_v70 (expected saving).
Stacking note (Rule 11): items 2 and 3 both raise per-soldier work as the fight gets denser; if the row goes over 1.5 ms, try the aigren reorder first (no behaviour change: the same checks, cheaper order).

## Desert / LAN frame suspects (NOT in AIBUDGET; for the desert frame rows) - MEASURED call sites, GUESSED cost
- desfarall_v70 (walker.gd:92): per far walker per tick, DesFarAll.others() allocates an array and load()s net/boot.gd even single-player (returns [] after); few walkers, tiny.
- rockall_v70 (desert_game_node): rock grid 7x7 cells walked per LAN player instead of host only; cost x players on a LAN host.
- hawkfloat_v70 (flight_plane.gd:56 step): 2 ground rays per Hawkmoth per physics tick while floating; small (1 craft).
- stormwarm_v70: warm-up spawns at storm start (one-off hitch moved earlier, by design).
- net/world.gd _host_tick: ray pair only while a joiner body is frozen (spawn/drop-in), plus 5 load() per remote per tick (~8 us at 1 joiner).
- 36 lines added since be98dcaf call `load("res://fps/v70/...")` inline inside per-tick functions (MEASURED count, INLINE_LOAD_SITES.tsv: vehnet 12, net/world 7, survnet 7, beacon 3, squad.gd 1 = aitells, 6 others). At the T4 unit cost ~1.5 us each that is <= ~0.05 ms a frame if all ran every frame (GUESSED; 29 of 36 are LAN-only). perfload_v70 is the place to cache them, not a new switch.

## Files
INLINE_LOAD_SITES.tsv, SWITCHES_ON_SINCE_be98dcaf.tsv (220 rows: how, data file, on the AIBUDGET path, static per-frame hook sites, cost hits in the new lines), tools/ (flags.py, w9scan.py, w9hooks.py: static scans, cloud only).
No code change, no switch, no PLAY_SAFE line.
