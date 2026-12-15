# PHYSSCRIPT HANDOFF_STOP (15 Dec ~11:25Z, cloud; hard stop at 98 % weekly usage)

## State
- Tree /home/user/w/v7d, branch v7e. The BB4 commit is d55c4423, and the WIP commit is on top of it. Nothing is pushed.
- WIP_physcut_on_bb4.diff (here) = d55c4423..WIP. It is NOT ready to ship.
- **physcut_v70 C1 (built, gauge only):**
  - What: skyskip.skips() skips the read ahead for a body whose height over the ground under it is already <= min_height_m. That body can never be skipped, so the answers stay the same.
  - Gauge tests/v70physcut/g_physcut.gd: PASS. PC1: the skip set is the same on 300/300 ticks. PC2: ground reads 43,901 vs 72,000.
  - Red `-- off`: PC2 FAILS.
  - Expected saving: ~0.25 ms a tick at 67 bodies. This is an estimate, not measured in game.
- **Dropped:** C2 (vehnet load() -> PerfLoadV70.ld). It measured ~0.7 us a call, about 0.01 ms a tick. The profiler had inflated it.
- **Knock-out probe:** added to tests/v70y3/y3_host.gd (env Y3_KNOCKOUT=1, KO_REPS, KO_TICKS). The first run (bb4_ko1.txt) is too noisy to rank: values run from +1.4 to -2.2 ms a tick, because the fight varies block to block. It needs many more reps or a quiet PC. Do not quote those numbers.

## Next step (when usage allows)
1. Register physcut_v70:
   - swreg entry
   - PLAY_SAFE line after TILESIG: set "REACH_PHYSCUT_V70=off"
   - hdr write, swdoc write, envgate build, swman row (counts 336 -> 337 / 330 -> 331)
   - then the gate set (see BB4 HANDBACK)
2. Remake the COMBINED diff on v7e and send it to the stack.
3. Ranking of the untimed scripts for now: the BB4 profile (BB4/cloud_logs/bb4prof_ranked.txt).
   - Largest by profile: terrain_collide (tilesig shipped), surv.gd, vehsweep clips, desert_game_node, score, rover forces.
   - No other identical-answer cut was found yet.

## Demo-critical?
No. These are perf trims (~0.25 ms a tick). BB4's tilesig_v70 is already delivered.
