# P8: Monday jobs C2_JOB_MON_1..5 status (cloud, 15 Dec ~07:10Z, checked against PC main 40c89b29)
All five were STARTED and DELIVERED in the cloud on 14 Dec (outputs in MAILBOX_2026-12-14/J-20261214-10..14/out/). None is unstarted, so nothing new was started.
Landed check = each job's PLAY_SAFE off lines present in PLAY_SAFE_40c89b29_PC.bat, and its switches ON in 40c89b29 data.

| Job | Folder | Status | On PC main 40c89b29 | Still owed (not cloud work) |
|:--|:--|:--|:--|:--|
| MON_1 dead code / one source of truth | J-20261214-10 | DONE (cloud) | flyinflags + hudcache ON, both bat lines in | laptop before/after frame time for hudcache; golden 6/6 on PC; backups delete list waits Costa OK (BACKUPS_FOR_COSTA_OK.tsv). Its 3 tool-gate envs (DUPKEYS/BATDRIFT/BACKUPGATE) are rem-only by design |
| MON_2 friends on LAN | J-20261214-11 | DONE (cloud) | 7/7 bat lines in; killcredit, joinhit, netcap, friendline, hostlost, beaconpick, inputkeep ON | laptop pair timing (joiner in, the 7 lines off vs on) |
| MON_3 soldiers near every player | J-20261214-12 | DONE (cloud) | 6/6 bat lines in; desfarall, rockall, survadmit now ON (were data OFF pending timing) | laptop timing rows in LAPTOP_TIMING.md |
| MON_4 G19 vehicle fixes | J-20261214-13 | DONE (cloud) | 5/6 bat lines in; mothfx, hawkfix, padspawn ON. The trebfans item was NOT landed (bat line 369 says so); the PC uses g19fix's trebfan_v70 instead (ON, REACH_TREBFAN_V70 line 359) = superseded | laptop timing; windowed look check |
| MON_5 world fixes | J-20261214-14 | DONE (cloud part) | 6/6 bat lines in; stormvol etc ON (data/v70/mon5.json) | laptop S0/S1 + P0/P1 frame rows (LAPTOP_TIMING_MON5.bat); look on a real screen |

Net: no cloud work left in MON_1..5. The owed rows are laptop timing (MON_1/2/3/4/5) and PC goldens (MON_1): they go through the laptop thread.
