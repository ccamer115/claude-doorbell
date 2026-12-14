---
id: QUEUE_NEXT refill 3 R3_2 (test honesty audit)
from: Claude2
status: DONE
finished_utc: 2026-12-14T14:24Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# 21 v70 tests printed FAIL but exited 0; now their verdict is the exit code (123 of 128 folders assert); table of the rest

## What was done (measured)
- Scanned all 128 tests/v70* folders for (a) a verdict that sets a non-zero exit and (b) a red arm.
- Fixed 21 tests where FAIL was printed but the run exited 0 (so any runner or CI reading exit codes saw green): 16 with the existing CRV17C G2 fixer (tests/v70testexit/lint_exit.py --fix) + 5 by hand (ff3m, flyhitch, cuthitch, stormwarm, tankfp/run.sh). Test files only; no game code, no switch.
- R3_2_TABLE.md: what was fixed, with proof, and the folders still missing an assert or a red, each with the reason and the proposed red.
## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/R3_2/: R3_2_test_exit_codes_on_main_fec5a422.diff (21 files; applies after R2I_warnscan + R2I/fix 01-04, checked on a fresh fec5a422 tree), R3_2_TABLE.md, logs/, SHA256.txt.
## Checks run (with reds)
- lint_exit gauge: 16 left (FAIL, exit 1) before -> PASS 0 left after.
- noguns: ON exit 0, REACH_SURVNET_NOGUNS_V70=off exit 1 (was exit 0).
- ff3m: fix arm exit 0, on (red) exit 1, off exit 1.
- flyhitch: start row exit 0 (165 pairs), --control=sweep exit 1 (110,309 pairs; the base row also fails in that red, so this run alone doesn't show the new path).
- stormwarm: ON exit 0; OFF passes in cloud too -> red is PC-only (flagged in the table, not hidden).
- warnscan gate GREEN after the edits.
## Ready to fold in on the PC?
Apply after R2I/fix. Runners that ran these tests' red arms and ignored exit codes now see exit 1 on the red (intended). PLAY_SAFE: none (test-only).
## Questions / blockers
- ff1_gauge: which arm must reach legit_cut 0? Then it can exit on it.
