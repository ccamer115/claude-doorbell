---
id: QUEUE_NEXT refill 4 item T9 (Q14R4/T9) TEST HARNESS HONESTY
from: Claude (cloud thread, subagent for T8+T9)
status: DONE
finished_utc: 2026-12-14T19:26Z (date -u)
machine: cloud
---
# T9: new gate TESTSKIP over all of tests/ (447 folders, .gd/.sh/.py): 87 rows -> 0 (73 fixed, 14 written opt-outs), with a red. Every SKIP now carries its reason, and every per-row SKIP has a count.

## Starting point (not redone)
- R3_2 (refill 3, test honesty audit): fixed 21 v70 tests that printed FAIL and exited 0, using the CRV17C G2 gauge tests/v70testexit/lint_exit.py. That gauge sees one shape only: a `"PASS" if C else "FAIL"` print followed by quit(0). It covers SceneTree .gd files only.
- On this stack, lint_exit found 2 new rows (v70i132bench/hookcost.gd, v70seatrole/g_seatrole.gd). Both are fixed here, so lint_exit now reads PASS 0 left.

## Gate: tests/v70testskip/lint_skip.py (new; test code only)
`python3 -I tests/v70testskip/lint_skip.py [--list] tests` prints PASS 0 rows (exit 0) or FAIL n rows (exit 1). It has 4 rules, and each hit is a file:line row:
| rule | what it fails on |
|---|---|
| FAILEXIT0 | The test can print FAIL and then exit 0. A FAIL/FAILED print sits in the same block as an unconditional quit()/quit(0) (.gd), `exit`/`exit 0` (.sh) or sys.exit(0) (.py). Nested branches that leave on their own non-zero path are ignored. Covers every verdict shape, not just R3_2's ternary. |
| SILENTSKIP | The test returns early with exit 0 from a guard branch (missing file/art/desert/node, null, empty, headless/renderer, env mode) and prints no SKIP (and no verdict). |
| SKIPUNCOUNTED | Per-row SKIP prints (a SKIP whose own block does not quit), but no printed skip count. Its PASS can then rest on rows that were never judged. The fix is a `<TAG> SKIPS %d` line before the verdict exit. A whole-run SKIP that quits is fine. |
| TAILEXIT | A .sh runner ends on its printed verdict (echo ... FAIL / grep of result rows) with no exit after it. Its status is then the last echo/grep's, so 0 on a FAIL. This extends R3_2's tankfp/run.sh fix to every runner. |
Scope: SceneTree tests and tests that extend a test base (`extends "res://tests/..."`), plus every .sh and .py under tests/. Here-documents in .sh are skipped, because they are fixture text such as a fake godot. Opt-out: a deliberate exit-0 branch with no verdict gets `# TESTSKIP-OK: <why>` on the exit line or its branch header. `--list` prints every opt-out.

## Result (measured)
| tree | TESTSKIP | FAILEXIT0 | SILENTSKIP | SKIPUNCOUNTED | TAILEXIT | opt-outs | lint_exit (R3_2 G2) |
|---|---|---|---|---|---|---|---|
| stack fec5a422 + REVIEW_STACK + rsg1 + rsg2 (before) | **FAIL 87** | 49 | 13 | 13 | 12 | 0 | FAIL 2 left |
| + t9_testhonesty_on_stack.diff (after) | **PASS 0** | 0 | 0 | 0 | 0 | 14 | PASS 0 left |
| red: tests/v70testskip/red/ (4 planted files) | **FAIL 4** | 1 | 1 | 1 | 1 | 0 | - |
The planted reds are skipped when a parent folder is scanned, so `lint_skip.py tests` stays green. Scanned on their own, they must FAIL 4. The second red is the before tree itself (87 rows). Every row and what was done with it is in logs/rows_before_and_fix.md (73 fixed, 14 opt-out, 0 open).

### What was fixed (test files only; no game code, no switch)
- **49 FAILEXIT0**: 47 outside tests/v70* (R3_2 scanned only v70*: client, environment, operational, strategic, v47-v68, x16-x28, merge021) plus v70 hookcost and seatrole. These ran `if failures.is_empty(): print(all passed) else: print(N FAILED)` and then `quit(0)`. They now end `quit(0 if (COND) else 1)`, where COND is the test's own verdict condition.
  - Tests with control arms (v59 l4b newshapes/onebuilder/samescenes/nostall, v60 mapfix/bayopen/offfloor, v63 memage) exit 0 only when the plain arm passes or the control bites (RED (expected)). A blind control (GREEN (BLIND)) now exits 1.
  - Multi-row readouts with PASS/FAIL rows count their FAIL rows into the exit code: v66desert/rim_drives (12 RIM* rows), v67net/net_row (13 rows; the gate cannot see rows printed in other functions, so this one was fixed beyond its rows), v67net_core/net_core (25 rows). net_core's "nobody joined" was an exit-0 silent pass. It is now a FAIL with exit 1, the same as net_row's.
  - The remaining files in this group got a setup-FAIL `quit()` -> `quit(1)`: test_epick, test_walldrop, test_tacorders, ri_labelfix, parse_check (now counts PARSE FAIL), shadowlook, deslight toggle phase, npcdoors.
- **12 TAILEXIT**:
  - 7 runners now exit on their own verdict: v65 run_vehc, v66crash crashcontact_gauge, v66vehsweep cpfollow_gauge, v66desert run_all (counts [BAD] rows), v70nospirit/run.sh, v70offrows/lanflags.sh, v70perfload/run.sh.
  - v70holdwalk/run.sh was not caught by the rule (it greps rows that carry FAIL), but it got the same fix.
  - 5 relay runners are opt-outs: v54 run_spots, v64 feel2r/run_one, v64 guns/run_arms, v66bfflight/run_unit, v67s4_rim/run_rim. They print other runs' verdict rows, including control rows that are expected to FAIL, and judge nothing themselves.
- **13 SKIPUNCOUNTED** now print `<TAG> SKIPS n (rows not judged ...)` before the verdict exit: deathsnd, hawkfix, holdwalk/hold_pair, ringcover, npcseats, v66l2, v66rf, v66tr, v66gl, oldmodel, elevup_gauge, elevup_clip, pelmerge hull.
- **13 SILENTSKIP**:
  - 4 fixed. net_core's "nobody joined" is above. deathsnd DEATHSND_QUICK now prints a verdict that names the skipped rows and exits on its fail rows (it used to exit 0 even with fail rows). gearlow GEARLOW_ONLYCRASH and npcdoors' feel arm now print `SKIP` with a count.
  - 9 opt-outs, each with its reason in the file. These are tools, not verdict runs: bake_crash info mode, crowd_still and storm_game_frames stills, probe_vulfly A/B, storm_timing2 x2, offs/offs_opt recorders, bounce_phys diag.
- Found by loading every test script (below), not by the gate: tests/v66desert/rim_drives.gd could not load at all. Lines 369-370 use `var x := <Variant expr>`, which is a parse error, so every run of it died before any verdict. It is now `var x: float =`. Without this fix its 12 counted rows above would never run.

## SKIP table (SKIP_TABLE.md, generated by skip_table.py)
- 48 SKIP print sites in 23 files after the fix, each with file:line, kind (per row / whole run), whether it is counted, and the printed reason. Before the fix: 32 sites, 21 per-row sites uncounted.
- After the fix, 2 sites are marked uncounted in the table, and both are heuristic artifacts:
  - tests/v67s4_noise/compare_noise.py:21 is a docstring.
  - v69rolltakeoff/ri_rolltakeoff.gd:723 `rtk_skip()` is a whole-run SKIP that quits 4 lines later. The gate sees that, but the table's 2-line window does not.

## Runs (Godot 4.7.2 headless, stand-in rig of T8, one at a time)
- Loading every changed or new .gd (76 scripts) gave PARSECHANGED PASS, 0 of 76 failed.
- Loading all 1,783 SceneTree test scripts under tests/ gave 1 failure: tests/v68/crushcover/lab_crushcover.gd preloads res://fps/v68/shellopen/shellopen.gd, which is not in fec5a422 or the stack. This was already the case before this work. It is a lab script, it fails loudly, and it is not fixed here: it goes to its owner or T1.
- Exit code before vs after on the same output (logs/exit_code_runs.txt):
| test | printed | before rc | after rc |
|---|---|---|---|
| x20/test_doctrine.gd | DOCTRINE: 1 of 4 FAILED: VALUES (cloud) | **0** | **1** |
| environment/test_env_assets.gd | ENVASSET: 1 FAILED of 8 checks (cloud art) | **0** | **1** |
| v70seatrole/g_seatrole.gd -- red | SEATROLE FAIL bad=10 rows=13 mode=red | **0** | **1** |
| v59/l4b/test_newshapes.gd --control=nosuchcontrol | NEWSHAPES CONTROL ...: GREEN (BLIND) | **0** | **1** |
| v59/l4b/test_newshapes.gd --control=nogap | RED (expected) | - | 0 |
| v70ringcover/ri_ringcover.gd | RINGCOVER RESULT PASS (0 failed) + **RINGCOVER SKIPS 1** (RC-8 not baked) | - | 0 |
| strategic/test_economy, environment/test_env_schema, v52/test_funstatscount, x28i2/test_defpivot, v70seatrole (on), v59 newshapes, v66desert/parse_check | PASS | - | 0 |
| client/test_orders.gd | no verdict in 150 s (hangs in the cloud, before and after) | 124 | 124 |

## Diff
t9_testhonesty_on_stack.diff (sha256 31fac2eb). It touches 91 files, all under tests/ (`grep '^diff --git' | grep -v ' a/tests/'` gives 0 lines). Checked: it applies on a fresh stack + rsg1 + rsg2 worktree, alone and together with T8's t8_perf68typed_on_stack.diff. All edited .sh files pass `bash -n`. New files: tests/v70testskip/lint_skip.py, parse_changed.gd (loads a list of scripts, exit 1 on any load failure), red/ (4 planted reds).
PLAY_SAFE: none (test-only, no switch). Runners that ignored exit codes see no change. Runners that read them now see exit 1 on a FAIL, a blind control or a red arm, which is intended (as in R3_2).

## Overlap with other Q14R4 diffs (checked by git apply)
- T1/03_airclaim_salvo_seat_after_02.diff also edits tests/v70seatrole/g_seatrole.gd, adding rows just above the final `quit(0)` that this diff changes. Whichever lands second needs a 1-line rebase: keep T1's rows, and end with `quit(0 if bad == 0 else 1)`. Or re-run `python3 -I tests/v70testexit/lint_exit.py --fix tests`, which gives the same line. Note that T1/03 does not apply on stack + T1/01 + T1/02 by itself either: it has its own base.
- No other Q14R4 diff (T1-T7, T10) touches these 91 files.

## Open / PC owed
- Not run in the cloud: most fixed tests need the desert, craft or art (net pairs, rim_drives, deslight, shadowlook...). Their change is the exit line only, and each script loads (above). PC: run any of them once, and a FAIL must now exit 1.
- The gate is static. A test that judges zero rows and prints PASS (a vacuous pass with no SKIP print at all) is not caught by these rules. R3_2's NONVAC-style checks inside a test are the way to cover that.
- lab_crushcover.gd: the preload of shellopen.gd is missing (see Runs).

## Files (this folder)
HANDBACK.md, STATUS.md, t9_testhonesty_on_stack.diff, SKIP_TABLE.md, skip_table.py, logs/: TESTSKIP_gate_{before,after,red}.txt, rows_before_and_fix.md, exit_code_runs.txt, parse_changed.txt, parse_all_1783_SceneTree_tests.txt.
