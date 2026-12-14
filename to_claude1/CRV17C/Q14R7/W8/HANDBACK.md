---
id: REFILL 7 W8 (test honesty: lint_skip over tests added since 19:41Z)
from: Claude2 (cloud thread "Turn on the next 15 switched-off rows")
status: DONE
finished_utc: 2026-12-14T20:22Z (date -u)
machine: cloud
base: cdd5b0f4; REVIEW_STACK v2 on cdd5b0f4 (20:10Z); W3W4 on cdd5b0f4
---
# W8: 2 untracked skip rows in tonight's new tests, both fixed (written opt-outs). REVIEW_STACK v2 was TESTSKIP FAIL 1, now PASS 0. Also fixed lint_skip passing file arguments without reading them.

## Swept (every CRV17C *.diff newer than 19:41Z that adds or edits tests/, excluding superseded/)
| diff | test files | TESTSKIP before | after |
|---|---|---|---|
| REVIEW_STACK/v2/REVIEW_STACK_v2_on_cdd5b0f4.diff (whole tests/, 2,275 files) | 172 | FAIL 1 (FAILEXIT0 tests/v70netauth2/run.sh:13) | PASS 0, opt-outs 15 |
| Q14R7/W3W4/W3W4_combined_on_cdd5b0f4.diff | 5 | FAIL 2 (netauth2/run.sh:13, netred2/run.sh:15) | PASS 0 |
| Q14R5/U3/v2 (both variants), U3 strikerange | 2 | FAIL 1 (netauth2/run.sh:13) | PASS 0 |
| Q14R5/PC5, QUEUE_NEXT/R2M ALL (4), REMOVALS 01b flak | 6 | PASS 0 | - |

Both rows are the same false positive. The runner ends `[ on = 0 ] && [ bad = 0 ] && { echo GREEN; exit 0; }` and then `exit 1`, so the exit is honest, but its own "DID NOT FAIL" echo makes the rule see a FAIL print before an exit 0. Fix = a `# TESTSKIP-OK:` reason on that line (the T9 opt-out form). No exit logic changed.

## Gate bug found and fixed: file arguments
`lint_skip.py <file>` globbed `<file>/**/*` = nothing, so it printed PASS 0 without reading the file. Red: `lint_skip.py tests/v70testskip/red/red_failexit0.gd` printed PASS 0 before the fix and FAIL after. Now a file is scanned as given; a path that does not exist (NOPATH) or a run that scans 0 files (NOFILES) is a FAIL; the verdict line also prints the file count. Folder results are unchanged: whole tree on cdd5b0f4 still 87 rows, red/ still FAIL 4, stack v2 + fix PASS 0 on 2,275 files.

## Diffs (scoped, tests/ only)
- W8_BOTH_on_REVIEW_STACK_v2.diff: both fixes on REVIEW_STACK v2 (netauth2 run.sh opt-out + lint_skip file args). Use this one for tonight's stack.
- W8_netauth2_runsh_optout_after_U3v2.diff: the 1-line opt-out alone (applies after U3v2, either variant: run.sh is identical in both).
- W8_netauth2_netred2_optout_after_W3W4.diff: both opt-outs on cdd5b0f4 + W3W4 (if W3W4 lands before the stack refresh).
- W8_lint_skip_fileargs_after_T9.diff: the gate fix alone, on T9's lint_skip.py.
- lint_skip_w8_standalone.py: the fixed gate as one file.
PLAY_SAFE: none (test-only, no switch).
