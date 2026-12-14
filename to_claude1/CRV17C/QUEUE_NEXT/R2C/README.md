# R2C gauge batch 2: unit gauges for 10 more ON v70 switches, all PASS as shipped and each FAILS with its own switch off (cloud, 13:35Z 14 Dec). Fiction: a video game.

## Hand-back line
R2C: **DONE.** 10 new ri_ gauges (tests/v70gauge10/, same style as Q15's tests/v70gauge5): 10/10 PASS on PC main 3b73c817, 10/10 reds bite (REACH_<NAME>_V70=off). Tests only: no game file, no switch, no PLAY_SAFE line.

## How the 10 were picked (measured on 3b73c817)
89 v70 flags are ON in data/v70/*.json. After Q15, every one has at least one test. I counted test files naming each switch (or its REACH_ env): 23 have exactly one. From those I took the 10 whose only test is a slow whole-game probe, pair or shared table run (probe_bisoncam, probe_padspawn, probe_tortfix, hold_pair, hoverbob, joinspawn pair, loadgate2 boot, stallflight table, test_wreckdig crash run, g_farsafe boot) and gave each a fast unit gauge that calls the switch's REAL functions (a few seconds each, no desert load).

| switch | gauge | ON | red (=off) |
|---|---|---|---|
| bisoncam_v70 | ri_bisoncam: tankcam row for grizzly; sight on the mean of both muzzles | PASS 3/3 | FAIL BC-1, BC-2 |
| farsafe_v70 | ri_farsafe: short far grid -> far field off once; good grid untouched | PASS 3/3 | FAIL FS-1 |
| holdwalk_v70 | ri_holdwalk: held joiner never sinks below held height; counts as a target | PASS 4/4 | FAIL HW-3 |
| hoverground_v70 | ri_hoverground: slope slide's +9 m/s throw held to the pilot's 0; pilot climb kept | PASS 4/4 | FAIL HG-1, HG-3 |
| joinspawn_v70 | ri_joinspawn: frozen joiner moves to the drop-in spawn + offset after consecutive misses; a gap restarts | PASS 3/3 | FAIL JS-2 |
| lancerow_v70 | ri_lancerow: sabre stall 75 / induced 1.2 / alt 0.9 g; falcon untouched | PASS 3/3 | FAIL LR-1, LR-2 |
| loadgate2_v70 | ri_loadgate2: progress signature carries preload stats; busy during a REAL threaded load (seen in progress); 60 s window | PASS 3/3 | FAIL LG-1, LG-2 |
| padspawn_v70 | ri_padspawn: blocked large pad -> free level spot 12 m out; blocked air pad -> air start; LAN joiner refused; no mark no launch | PASS 4/4 | FAIL PS-1, PS-2 |
| tortfix_v70 | ri_tortfix: Tortoise gunner-only, camera row, foot stepped out of an 18.47 m hull | PASS 4/4 | FAIL TF-1, TF-2, TF-3 |
| wreckdig_v70 | ri_wreckdig: tagged hull reads its class row (hop 0, not 0.35); sinks by hardest slam x dig_per_mps | PASS 3/3 | FAIL WD-1, WD-3 |

Honest limits: rows that do not depend on the switch (e.g. HW-1/2 keep_up, LG-3, FS-2/3, PS-3/4, BC-3) pass in both arms; each red is the rows named above. padspawn runs with REACH_S4GPADS_V67=on REACH_SURVIVAL_V67=on (its rule is desert survival only) and a stand-in req whose blocker() reports the pads taken; the ground spot used the cloud's flat stand-in terrain, so "level" is trivially true here.

## Files
- R2C_GAUGE10_tests_on_main_3b73c817.diff (12 files, all under tests/v70gauge10/: common.gd, 10 ri_*.gd, run.sh). Run: GODOT=... tests/v70gauge10/run.sh (expect "G10 TOTAL 10 switches, 0 bad").
- logs/: RI lines per switch, on and off; run_summary.txt.

## Ready to fold in on the PC?
git apply; add tests/v70gauge10/run.sh (or the 10 godot -s lines) to the rule checks. PC owed: none needed (unit gauges, no timing).
