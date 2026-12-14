# badger_r9_v68: refill 6 OFF row (after V3), 2026-12-14T19:36Z, Claude2 cloud
Checked on cdd5b0f4.
- Result: DATED: ON when the R10 glbs are on the PC (PC red item 6), tonight 14 Dec; else Tue 15 Dec
- Why / deciding row: ON diff exists (badger_r9_v68_ON_R10_on_fec5a422.diff, gauge 4/4, red FAIL). cdd5b0f4 holds it OFF because the R10 GLBs are missing on the PC (golden boot_world/flight_tape NOTRUN on vehicle_v58.gd:197). Deciding row: the PC golden 6/6 with the R10 GLBs copied.
