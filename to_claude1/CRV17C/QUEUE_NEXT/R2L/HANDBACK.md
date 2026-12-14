---
id: QUEUE_NEXT refill 2 item L (R2L) per-switch call counts
from: Claude2 (cloud)
status: PARTIAL
finished_utc: 2026-12-14T14:23Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Call counts per game second for every fps/v70 module, ON vs all-off, measured on fec5a422; the cloud desert has no soldiers, so the soldier/net/wave modules need the PC run.

## What was done (measured; counts, not ms)
- A scratch copy of fec5a422 got a counter at the top of all 664 funcs in fps/v70/** (tools/v70/tickcost/instr.py, refuses to run without --scratch). tests/v70tickcost/run.gd loads the desert survival game single player (SURVIVAL_JOIN.bat env, no net), unpauses, counts for 120 game seconds (7,200 physics ticks), prints calls per game second per func.
- Two arms: data as is (ON) and every data/v70 flag REACH_<FLAG>=off.
- Cloud limit: the load screen never lifts (no nav_soldier.bin) and 0 soldiers spawn, so only the firebase, vehicles and HUD run. 9 of 114 modules were called at all; brain/AI, survival waves, net (survnet/vehnet/world hooks) and hit paths show 0 here.

## Top modules (CALLS_TABLE.md has all)
| # | module | calls/s ON | calls/s off | busiest func |
|---|---|---|---|---|
| 1 | mothfx | 3,283 | 2,982 | row 1,094/s |
| 2 | c2b | 2,129 | 2,130 | on 1,420/s |
| 3 | chingun | 2,116 | 2,111 | on_for 423/s (x5 helper calls each) |
| 4 | hawkfix | 822 | 822 | after_move 411/s |
| 5 | hudcache | 176 | 167 | on 138/s |
| 6 | seatbool | 127 | 127 | on 127/s |
| 7 | nospirit | 75 | 75 | tick 75/s |
| 8 | engoff | 69 | 65 | off 69/s |
| 9 | raybudget | 37 | 37 | per_tick 37/s |
Total ~8,800 calls/s ON vs ~8,500 off: the =off arm barely drops, because nearly all of these calls are the switch checks themselves (on()/row()/on_for() run every frame per craft and return early when off). Each is a cached static read (chingun _read caches its json), so per call cost is tiny; PC timing priority = mothfx, c2b, chingun, hawkfix (the four that are called hundreds to thousands of times a second with no soldiers on the map).

## PC row owed (the real top 10)
In a scratch copy of the cut: python -I tools/v70/tickcost/instr.py <copy> --scratch; R2L_TREE=<copy> GODOT=<godot> tools/v70/tickcost/arm.sh on; same with off. With 100 soldiers and waves the brain/AI and net modules will show; then time the top 10 with gdprof.

## Files
R2L_tickcost_tools_on_fec5a422.diff (test/tool only, 4 files, no game file), CALLS_TABLE.md, logs/r2l_on.txt, logs/r2l_off.txt.
