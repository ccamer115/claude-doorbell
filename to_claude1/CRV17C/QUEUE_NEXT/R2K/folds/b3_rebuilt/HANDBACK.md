# R2K fold batch 3: 21 switches folded ON, tests rebuilt as ON-only gauges (NOT LANDED, needs Costa fold OK)

Thread: "Harden network play for code review" (cloud). Base fc6344b3 = fec5a422 + GATES1 + GATES2 + FOLD1 + fold_b2_ALL.

## What it is
Batch 2 skipped 21 switches because their own tests ran the OFF arm every run. For each one the test now checks only the ON path
(OFF rows dropped, or turned into a named test-only control), the switch is folded (flag/env/swreg/loader lines gone, code unindented),
and a red patch plants the old OFF path back. Rows: FOLD_LOG.tsv.

## Stack order
1. fold_b2_ALL (gameplay thread) -> `fold_b3_20_on_fold_b2_fc6344b3.diff` (20 switches, 121 files; also applies after tri01).
2. gameplay tri01_testsmenu_data.diff (4215ee33) -> `fold_b3_tests_menu_v52_after_tri01.diff` (19 files).
per_switch/*.diff = one diff per commit, same order (reading aid).

## Checks
- Every rebuilt gauge green on the fold tree; every red FAILS (tests/v70fold3/reds.sh, reds.tsv, 21 rows).
- swreg GREEN (984 -> 963). dupkeys: same 20 reds as base (DUPKEYS diff not in this stack); stale group flags.tests_menu_v52 dropped.
- test_sw2d_fold count 133 -> 123. --check-only on changed .gd: only hud.gd const noise, same on base.
- A/B base (fc6344b3+tri01) vs fold over tests that touch folded code: 129 of 163 run (container restarts killed the rest); no regression. Differences = removed OFF rows, renamed put-back rows, timing/asset-import noise; test_hoverlag LAG red on fold while base timed out (LAG is a speed arm, not counted on an open build, CPU shared with 3 other Godots); test_mjtrip base timed out, fold passed.
- Goldens (cloud rig with desert files): boot_world 60a6f572, flight_tape c00027a7, wave_schedule a0e96364 = fec5a422 goldens, and the same on the base tree fc6344b3.

## Notes for review
- arc_pick_v54: test_arcgroups FAINT now expects 0.5; its ARCS-off half (arc_groups_v53 opacity off arm) cannot exist once arc_pick is folded.
- morale_loss_v50: x7 test_morale and test_moralefloor LOSS arms re-aimed to MoraleLossV50.drop_of_class(class) x trait (when uses_trait_mult()).
- tests_menu_v52: old OFF row renamed V51BACK (it is tests_menu_v51's put-back, still live).
- Cloud-only fails equal on base and fold: interdictb SCENARIO-CATCH, testsgroups CARDS/DOORS, hovercard FOUR, MAPPLANETS 3 art rows (needs REACH_DEMO_MAP_X19=1), x7 test_morale FRIENDLY/RECOVER/EFFECT, moralefloor ENEMY/NEUTRAL/FRIENDLY/CAP/OFF (~400 s run).
- No PLAY_SAFE lines: folded switches have no env any more (same as batches 1/2).
- Empty walk rows "9b|guardspread||" and "9|e4_morale||" deleted.

## Not done / owed
- Not landed. Waits for Costa's fold OK (same as batch 2).
- PC: golden 6/6 on the landed stack.
