# X6 test-honesty pass: every test touched today (cloud, 14 Dec)
Scope: 350 test files (178 folders) changed fec5a422 -> cdd5b0f4, plus round-3 stack items (U4/U5/U6/U9/SURVPICK/PC2) and millishield (tests_touched_today.txt).
Method: scanner x6_scan.py (exit code vs verdict, pipes without pipefail, `|| true`, SKIP counted as pass, runners with no exit), then a read of each flagged file, a scan for gauges that force their own switch ON over their own red (none found: ringcover/engoffsand/ee1 reds read args, not env), the v70 tool selftests, and red runs where they are cheap.

## Dishonest exit codes found (fixed, test/tool only)
| file | problem | fix |
|---|---|---|
| tests/v70perfload/run.sh, run_t4.sh | printed "GAUGE FAIL" but ended on echo, so it always exited 0 | `exit $bad` (run.sh re-run: PASS rc 0, red 1 + red 2 both FAIL as they should) |
| tests/v70stallpair/run.sh | grep-only, no pipefail, no verdict, so it always exited 0 | pipefail; ON rows must pass; the static red must fail; `exit $bad` |
| tests/v70offrows/lanflags.sh | printed PASS/FAIL, exited 0 | exit by the 3/3 count |
| tests/v70padbuy/pb.sh, tests/v70netpair/c2_pair.sh | ended on grep, so exit 0 even with FAIL rows | 1 on any FAIL or watchdog; 3 on no rows or a SKIP (inconclusive) |
| tests/v70i132bench/hookcost.gd | printed I132COST FAIL, then quit(0) | quit(1) when over the 0.5 ms bar |
| tests/v68/ri_flight/ri_flight.gd | SKIP (module or hook missing) exited 0 | SKIP = 3 |
| tests/v70u4race/ri_seatrace.gd (02, stack) | SKIP rows (no vehicle, no gun chairs) exited 0 | SKIP = 3. NOTE: if gun chairs are really absent on the stack, this now exits 3 every time, which is the honest answer |
| tools/v70/flagdoc/flagdoc.py | a wrong tree argument scanned 0 flags and said GREEN (`flagdoc.py check` -> GREEN) | 0 flags = usage error, exit 2 |
| tests/v70millishield/run.sh (03, my held A) | red mode always exited 0 | each red must FAIL; a blind red fails the run (checked: all 3 fail on the right row: off M1+M2, noround M1, noblast M2) |

## Checked and honest (no change)
- Old text-verdict gauges (v52 test_cis_peaks/test_departure, merge021 c1_slice_flight): quit(0) by design; ci/verify.sh and fold3/reds.sh judge the "FAILED" line.
- skyskip/tilecap run.sh (pipefail, gauge exit code), aggroair, fold3 reds.sh, lanbind, race3.sh (race3.py exits 1).
- Measurement runners, not gates (no PASS claim): pathfix run.sh, growcap gc_pair.sh, i132 rows.sh, pairsoak ps_soak/rj_soak, rockcell pop_run.sh.
- Tool selftests: swreg, dupkeys, exledger, batenv, swdoc PASS; flagdoc --selftest GREEN.
- Untracked skips: c2_pair AATGT SKIP (no host missile) and ri_flight/seatrace SKIP now exit 3. No other gauge in scope prints SKIP as a pass.

## Not run (cost)
Flown stallpair rows (10 game runs), pair gauges (LAN), hookcost bench. Each needs one PC or cloud run to confirm the new exit codes: expect PASS = 0, FAIL = 1, SKIP = 3.

Diffs: 01 on cdd5b0f4 (git apply --check OK; 9 files), 02 on the stack (U4 file), 03 on HELD millishield A.

## Rebased on e7219965 (20:45Z)
01_x6_honesty_on_e7219965.diff: 5 files (ri_flight, c2_pair.sh, pb.sh, stallpair run.sh, flagdoc). e7219965 already has Q14R4 T9's same fixes for hookcost, lanflags, perfload run.sh/run_t4.sh (kept theirs). 02 and 03 unchanged.
