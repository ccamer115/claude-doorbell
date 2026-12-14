---
id: U9 (QUEUE_NEXT refill 5, replay determinism, Q26 follow-up)
from: Claude2
status: DONE
finished_utc: 2026-12-14T18:59Z
machine: cloud
weekly_usage: not readable from a thread (coordinator fills in)
laptop_health: na (cloud only)
---
# Same seed did NOT give the same fight once the C++ worker brains run; fixed with brainfixlag_v70 (default ON), gauge PASS, red FAIL, goldens identical

## What was done (all measured in the cloud, Linux, Godot 4.7.2)
Tree: PC main fec5a422 (RED/in/MAIN_fec5a422) + REVIEW_STACK_on_fec5a422.diff. Linux builds of this tree's own native/ (reach_soldier, reach_sight, reach_ai; ReachBrainPool, ReachSoldierStore, ReachSight all loaded). Real Rim v4 height (not the flat stub) + nav bake from the tree's bake_nav.py, so the desert nav graph search runs. Stand-in soldier bodies with named parts, so shots land and soldiers die (Q26 had no kills).
Recorder tests/v70replay/replay_rec.gd: 100 soldiers (17 squads), fight 140 m east of Anvil, 2 squads march Pelican wreck -> Relic Alpha (nav graph), seed 2, 60 sim s at --fixed-fps 60. Per tick: hash of every soldier's full-precision state (position, facing, aim, hp, shield, alive, brain state, target, kill count) + squad state; at the end the kill list (time, killer, victim), each soldier's kill count, shots/hits, nav counters.

| arm | runs | result |
|---|---|---|
| GDScript brains (reach_soldier not loaded) | 2 | IDENTICAL (49 kills, 25 nav-graph searches) |
| C++ brains, stack as delivered, quiet machine | 2 | DIFFER: split at tick 3,527 (58.8 s); kills still equal there |
| C++ brains, stack as delivered, 4 at once (loaded) | 4 | ALL 4 DIFFER, split from tick 3; kills 42 / 43 / 44 / 50 |
| C++ brains + brainlockstep_v66=on (checks only) | 4 loaded | IDENTICAL (34 kills) |
| C++ brains + brainfixlag_v70 (the fix, ON) | 4 loaded | IDENTICAL (46 kills, 25 graph searches) |

Cause (diagnosed, not guessed): fps/v66/brains/brains.gd took "the newest answers the workers had finished" on EVERY tick (rec.pool.take()). The workers finish a snapshot in about 0.2 ms, but whether that lands before tick T+1 or T+2 depends on the OS scheduler, so which tick's answers a soldier acts on (perception, squad targets, friend-in-line) depended on machine load. The C++ kernels themselves are deterministic (sorted ids, partial_sort on (distance, id), lockstep 4/4 identical).
Kills / kill credit and the nav graph: no own nondeterminism found. They diverge only downstream of the brain answers (fixlag ON: kill lists byte-identical across runs; GDScript arm identical too).
Static sweep for the other classes: global unseeded randf/randi only in 3 cosmetic spots (vulengines shader flicker, enginedmg muzzle FX, fps3drec seed pick); soldier/brain randomness is per-soldier seeded rng; wall-clock reads in director/nav are timings only (DESNAV us_total/us_max, kept out of the compare). No dictionary-order or float-accumulation divergence seen in any arm.

Fix brainfixlag_v70 (default ON): answers change only on a publish tick, and are always exactly the previous snapshot's (published 3 ticks = 50 ms earlier). Before publishing tick T it waits for snapshot T-3 (already done: 0 timeouts in 1,199 takes per run) capped at fixlag_timeout_ms 16; a timeout falls back to the newest answers and is counted. Lockstep (goldens) unchanged and still wins. Cost measured: brains on_tick 1.06 s vs 0.97-1.03 s off over 3,600 ticks (~+15 us/tick, inside run-to-run noise). Answer age 3-5 ticks (data max_age_ticks 6, no stale answers: stale 0).
Behaviour change (honest): soldiers act on brain answers about 1-2 ticks older than before (50-83 ms instead of ~17-50 ms). Fight shape differs from the stack's (seed 2 46 kills vs 42-50 spread off) but within the off spread.

## Where it is
/mnt/project-files/CRV17C/Q14R5/U9/
- U9_brainfixlag_v70_on_stack.diff (sha256 74ad9b44..., applies clean on the stack tree; files: fps/v66/brains/brains.gd, data/v66/brains.json, data/v70/swreg.json, tests/v70replay/replay_rec.gd(.uid), tests/v70replay/replay_gauge.py)
- PLAY_SAFE_add_U9.txt: set "REACH_BRAINFIXLAG_V70=off"
- logs/: runs_md5.txt (every arm), gauge_on.txt, gauge_red_off.txt, goldens_sha.txt, wall jsons, two track files
- cloud_rig_ph_body.gd (cloud stand-in bodies; NOT for the cut)

## Checks run (incl. reds)
- REPLAY gauge `python3 -I tests/v70replay/replay_gauge.py --secs=60` (3 runs at once + 2 busy processes): PASS, shas c67b74f558ca x3, 46 kills same, control seed 3 differs.
- RED `--control=off` (REACH_BRAINFIXLAG_V70=off): FAIL, 3 different shas, kill lists differ, split at tick 60. Also seen at --secs=30 (split tick 57).
- Gauge's own control: another seed must differ (it does), and it FAILs if ReachBrainPool is missing (a GDScript-only run would pass trivially).
- Goldens: soldier_trace (lockstep, as run_golden.py runs it) ON vs REACH_BRAINFIXLAG_V70=off: byte-identical (1d19eed82057). boot_world ON vs off identical (cb09c1e1fc8d). Absolute values vs PC goldens not comparable (cloud stand-in art/height).
- swreg check GREEN (red: without the entry -> "SWREG RED no entry: switch brainfixlag_v70"); warnscan gate GREEN (0 new; first pass flagged 4 in the new test, fixed); dupkeys GREEN.

## Ready to fold in on the PC? (steps)
1. git apply U9_brainfixlag_v70_on_stack.diff on the stack. 2. Add the PLAY_SAFE line. 3. PC row: `python tests/v70replay/replay_gauge.py --secs=60` with the Windows reach_soldier DLL (no C++ change, no DLL rebuild) -> PASS; `--control=off` -> FAIL. 4. Optional: KSAME (tests/v63/determ/ksame.py) without lockstep on the PC to confirm the real-art fight.

## Costa said
Nothing new in this thread. Related standing words: brains "the game never waits for a brain" (27 Nov) - see question 1.

## Questions / blockers (max 3)
1. brainfixlag waits (capped 16 ms, measured 0 timeouts) for the PREVIOUS snapshot's answers, which are 50 ms old and already done. It never waits for the current tick, but it is a bounded wait. OK to ship ON under the "never waits" rule? (Our pick: yes; off line ready.)

## Proposed next job
LAN pair replay (joiner vs host same-seed) and headless vs windowed (KSAME xmode) on the PC with fixlag ON.
