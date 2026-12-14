---
id: R2K FOLD BATCH 2 prep (+ R3_16 part 2)
from: Claude2
status: DONE (list for Costa's OK; nothing folded, nothing deleted)
finished_utc: 2026-12-14 14:56Z (date -u)
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Fold batch 2 = 60 LOW switches whose own test PASSES on main fec5a422; part 2 has only 40 (not 60), because 105 more LOW switches have own tests that are already red on main

Base: PC main **fec5a422**. Nothing in the game tree changed (prep only).

## How the 60 were picked (MEASURED)
1. Q16's fold table re-run on fec5a422 (q16_fold_table.py, same rules): 552 rows, LOW 346, CHECK 9, MED 176, HIGH 21 (3b73c817 had LOW 342). FOLD_TABLE_fec5a422.tsv.
2. Dropped: batch 1's 33, the 44 perf-named / not-ON (CRV04 D NOT_FOLDED_why), 0-code-file rows.
3. Each remaining switch's OWN tests (any tests/*.gd naming it, minus the switch-list tests test_old_model / test_architecture / test_sw2d_fold; whole-game clips, stills, goldens and perf runs don't count as its own proof) were run headless on fec5a422, 120 s cap: about 290 test files.
4. A switch is picked only if at least one own test PASSES on main now, so its fold can be shown not to break it. Table order (smallest first).

## Results
- **FOLD_BATCH2_60.tsv (R2K):** 60 switches, about 242 lines to remove (est; part 2: about 318). Per row: data file, passing own test, every gate site (file:line, comments left out, tools/ and bat lines included), callers of its on() reader (the fold sites the line count misses), its test_old_model put-back line, swreg entry (all 60 registered).
- **R3_16/FOLD_BATCH2_PART2_40.tsv:** the next **40**, not 60. Only 100 LOW switches have a passing own test in the cloud.
- **OWN_TEST_RED_ON_MAIN.tsv (finding, code-review visible):** 105 LOW switches whose own tests FAIL or time out on main fec5a422 today, with no own test passing (143 FAIL, 20 timeouts at 120 s). These can't be folded with proof until their tests are fixed or retired. Mostly old v48-v58 sim/bench tests. Some are cloud-only (no art, no nav bake), so a PC run decides which are really red.
- Desert-wide rows to watch: vehflat_v66, craftw1_zones_v66, rockcell_v66 pass a desert probe, but folding them must also hold golden 6/6 on the PC.

## Fold recipe per switch (after OK; same as batch 1)
Keep the ON path; delete the gate, the off branch, the env read, the data flag, the test_old_model put-back line, its PLAY_SAFE/bat/play_env lines, and its swreg entry. Re-run the own test (must PASS) plus golden 6/6. One diff per 10 switches.

## Checks run
- The picker's red: a switch whose only own test fails (e.g. veh2_minimap_v58, test_veh2.gd FAIL) is NOT picked; it lands in OWN_TEST_RED_ON_MAIN.tsv instead.
- Log tails of every run: baseline_log_tails.tgz. Script: r2k_batch2.py (re-runnable: table, baseline dir, out dir).

## Questions / blockers
1. Batch 1 (33) hasn't been folded on main yet. Batch 2's diffs follow its pattern. Cut batch 2 diffs (6 x 10) now, or after batch 1 lands?
2. Fix or retire the 105 red own tests (a separate job), so part 2 can reach 60?
