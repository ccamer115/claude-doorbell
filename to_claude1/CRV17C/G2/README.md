# CRV17C G2: test verdicts drive the exit code (net_thin_join + 41 more). Fiction: a video game.
Claude2, cloud, 13 Dec ~18:45Z. Godot 4.7.2 Linux headless. Nothing pushed. Patch `G2_testexit_on_8d973774.diff` (42 quit lines in 41 test files + the gauge), applies clean on 8d973774. Test code only: no game file, so no game switch (nothing to switch off in play).

## Diagnosis (finding confirmed, and widespread)
`tests/v67net/net_thin_join.gd:95-99` prints `NET-BW thin PASS|FAIL` and then always `quit(0)`. A sweep of tests/ found the same shape in many SceneTree tests: the verdict line is computed, the exit code is not.
Measured example: `tests/v69hexgrid/hexgrid.gd` in the cloud prints `HEXGRID-ALL FAIL 4/5` and exits **0** on 8d973774; with G2 it exits **1**.
Who reads exit codes: `reach_build.py` smoke (rc != 0 = red, CRV17C A5) and any runner that trusts rc. `ci/verify.sh` (the 2D-era gate) ignores exit codes by design and greps verdict lines, so it is unaffected.

## Fix
For each SceneTree test whose unconditional `quit(0)`/`quit()` comes right after (≤ 6 lines, same block, same indent) a `print(... "PASS" if COND else "FAIL" ...)`, the quit becomes `quit(0 if (COND) else 1)` with a `CRV17C G2` comment. Rule of the rewrite: exit 1 only when that verdict line printed FAIL, so it can never turn a passing test red. 42 lines in 41 files, incl. net_thin_join (`kbit < 1000.0`), veh_pair, hexgrid x2, tacmapreal, survnet parse checks, labelfix, dbslide, firetime, groundsweep, unstick fbwalk, v66desert tests, v58-v65 build tests.
Not covered (left as is, listed by the sweep as "same shape but the verdict is printed inside a branch or > 6 lines up"): about 50 more files, e.g. tests/v66desert/rim_drives.gd (which also has a parse error on base 8d973774: "Cannot infer the type of x", unrelated, pre-existing). Those need a hand look each; not done in this slot.

## Gauge `tests/v70testexit/lint_exit.py` (TESTEXIT, python, no Godot)
`python3 -I tests/v70testexit/lint_exit.py tests` -> `TESTEXIT PASS 0 left` exit 0; red = the same command on 8d973774 -> `TESTEXIT FAIL 42 left` exit 1 (rows in red_before_fix.txt). `--fix` is the rewriter used here.
Checks run:
- TESTEXIT red on base: FAIL 42 (seen failing). After: PASS 0.
- Godot `--check-only` on all 41 changed files, before and after: identical (0 parse errors in each).
- Runtime: hexgrid.gd base exit 0 with HEXGRID-ALL FAIL; patched exit 1 with the same FAIL.
