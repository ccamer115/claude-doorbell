# CRV17C M6: storm queue drop: log line + storm_wait stat, and the 20:00 drop count (MONDAY, Claude2 cloud, 13 Dec ~19:00Z). Fiction: a video game.

## Result
- **Dropped at 20:00 in a full 0-20:15 run: 0 table ships.** After the storm the queue peaked at 7 (15:30), then drained one launch at a time and was empty at 19:30. The new line at 20:00 reads `SURVIVAL 20:00 ENDLESS stand-down: 0 table ship(s) still queued dropped`. All 18 table ships due were launched (never 0).
- Caveat (cloud): no art, so troops never stand alive on the ground (alive 0, peak 0 all run) and the cap (80) never held a launch. In a real run the cap could slow the drain; the new line will show it if anything is left. Firebase Command was kept alive with `REACH_SURVEND_V67=off` (test env only) so the run reaches 20:00.
- Switch **stormq_v70**, ON in data (data/v70/stormq.json), env `REACH_STORMQ_V70=off` = red. Log and stats only, no gameplay change: the queue, launches and the 20:00 filter run exactly as before.

## What it adds (M6_stormq_v70_MONDAY.diff, 4 files, +~200 incl. the gauge)
- fps/v67/survival/surv.gd (+4 lines): in `_launch_queue()` at the storm hold, `stormq.storm_wait(self)`; just past it, `stormq.storm_clear(self)`; in `_endless()` the queue is copied before the 20:00 filter and `stormq.stand_down(self, before, after)` is called after it.
- fps/v70/stormq/stormq.gd: `stats.storm_wait` = table ships whose launch waited for the storm (each counted once; `stats.held` still means cap holds only). One `STORM WAIT` line when a storm wait starts, one `STORM WAIT over` line when it ends (not every tick). At 20:00 `stats.endless_dropped` + one line naming the dropped wave.ship ids.
- OFF: no new stats keys, no new lines, summary() unchanged.
- PLAY_SAFE.bat line: `set "REACH_STORMQ_V70=off"`.
- Applies clean on 8d973774 + main 895bbfae + I5 v3, and on bare 8d973774. Does not depend on wreckdig_v70.

## Checks
- Gauge tests/v70stormq/stormq.gd (logs/gauge_on.txt): WAIT PASS (storm_wait 2 -> 3, one line per storm wait, held stays 0), DROP PASS (3 dropped, ids 7.3, 8.1, 8.2), REAL PASS (the real surv.gd `_endless()` at 20:00.1: 2 dropped, the endless ship kept, queue = the plain filter's), OFF PASS. Exit 0.
- Red `REACH_STORMQ_V70=off` (logs/red_env_off.txt): WAIT, DROP, REAL FAIL, exit 1.
- Full run (logs/run_0_to_2015_wavelog.txt, runner = CRV17C I11 test script): storm wait 11:30 with 3 queued, over at 15:25 with 5 queued, stand-down 0 at 20:00. 0 SCRIPT ERROR lines from stormq (the run's other errors are the known no-art noise: rifle.gd:297/95 Nil, astra fx_binding_reference).

## Rows owed (PC)
One survival run to 20:00 on the PC (real troops, so the cap can bind): read the `ENDLESS stand-down` line. If it is often above 0, whether those ships should launch first is a design call for Costa.
