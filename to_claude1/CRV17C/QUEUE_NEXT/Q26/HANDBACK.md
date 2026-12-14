# Q26 determinism check (Claude2 cloud, 14 Dec, finished 13:36Z per date -u): same seed = same fight, bit for bit, at the tier the cloud can run. Report only. Fiction: a video game.
Base main 3b73c817 (clean worktree, tracked files only, no R9 work).

## Result
- **Runs:** des_skirmish (the desert soldier logic), 100 soldiers in 17 squads, 40 sim s at --fixed-fps 60, seed 2, run twice at the same time (so the CPU was contended).
- **Position track:** 240,000 rows per run (every soldier every tick: position, state, target, line of sight, trigger, role...). **Identical**: md5 0e4d9d16 for both runs.
- **Event output:** 44 lines; identical except two wall-clock fields (DESNAV us_total / us_max: microseconds of path search, which are timings, not sim state).
- **Control (seen differing on purpose):** seed 3 gives a different track (md5 61d9b0ec) and different shots (1,920 vs 2,328), so the compare can tell runs apart.
- **Diverging systems found: none** in what ran.

## What this did NOT cover (honest limits)
- **No kills.** Shots fired (2,328) but no one died: the cloud's placeholder soldier bodies (a box, no hit-box art) take no hits. Damage, death, morale and corpse paths are not in this check.
- **Flat ground.** The cloud height map is a stand-in, so all 8,366 path queries went straight; the nav graph search (A*, portals) did not run.
- **GDScript brains.** brainthreads_v66 (C++) and spreadpairs/cppsoldier did not load in the cloud. The threaded brains are the most likely divergence source and are PC-owed: KSAME (tests/v63/determ/ksame.py, Kerel) on the PC, plus this run.sh on the laptop.
- **Not covered:** headless vs windowed (KSAME --mode=xmode, PC) and LAN pair determinism.

## Files
run.sh (the recipe), placeholder_soldier_glb.gd (cloud rig only, makes the 4 missing soldier glbs), logs/ (event outputs a/b/c, track md5s).
No diff: nothing changed in the game.
