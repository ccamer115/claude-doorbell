# CRV17C J6: the remaining tests that print FAIL but exit 0 (Claude2, cloud, 13 Dec 2026 ~18:00Z)
Fiction: a video game. Test code only: no game file, so no game switch (same as G2).

## Result: 37 tests fixed. A FAIL verdict now exits 1. 1 file left on purpose.
- Diff `J6_testexit2_on_v3.diff` (sha in SHA256.txt) is a small diff **on top of I5 v3 (61f92b37)**, per the 17:55Z rule. 37 test files: one quit line each (2-4 lines for the hand-fixed ones), plus the gauge `tests/v70testexit/j6_exit.py`.
- **Found:** SceneTree tests that print a FAIL verdict and have NO non-zero quit anywhere. G2's rule (a `"PASS" if C else "FAIL"` print at most 6 lines before the quit) missed two shapes:
  - the `if failures.is_empty(): print(pass) else: print(FAILED)` block. This is the old client/, environment/, operational/, strategic/, v52, x20 era: 25 files.
  - verdict prints that span several lines, or that were added by the stack after G2 ran: ri_aatgt, ri_drivetop, ri_noguns, ri_survremote, ri_vsync (CRV17 items 1/2/12 and CRV17B 7/9), probe_eleph_68 and others.
- **Fixed automatically (33):** the final `quit(0)` becomes `quit(0 if (COND) else 1)`, with COND taken from the file's own verdict (the if-block or the PASS/FAIL ternary) and a `CRV17C J6` comment.
- **Fixed by hand (4):**
  - memage.gd: exits 1 when fails is non-empty. A control run is meant to come out RED, so it now exits 1 too.
  - parse_check.gd: counts PARSE FAIL lines.
  - test_deslight.gd: the TOGGLE branch's quit now uses ok_old and ok_back.
  - probe_shadowlook.gd: exits 0 only on PASS; FAIL SETUP and FAIL both exit 1.
- **Left on purpose (1):** tests/v66desert/city_still.gd takes pictures; its CITY-DOOR/CITY-WALK lines are readouts with control rows, not one verdict.

## Checks
- Gauge `python3 -I tests/v70testexit/j6_exit.py .`: on v3 (red) **J6TESTEXIT FAIL 33 left, 5 manual** (red_on_v3.txt); after the fix **PASS 0 left, 1 manual** (city_still) (gauge_after.txt). `--fix` is the rewriter.
- Runtime red, measured: `REACH_SURVNET_NOGUNS_V70=off` on ri_noguns.gd prints `RI-NOGUNS: FAIL` and exited **0** on v3; with J6 it exits **1**. With the switch on: PASS, exit 0.
- `--check-only` on all 37 changed files: 37 OK.
- G2's gauge (lint_exit.py) still PASS (J6 only touches quits that G2 didn't).

## Note for the runner
These tests now return 1 on FAIL, so a runner that trusts rc (reach_build.py smoke, A5) will go red where it used to go green on a printed FAIL. That is the point. Any test that was "failing quietly" in the cut will now show up.
