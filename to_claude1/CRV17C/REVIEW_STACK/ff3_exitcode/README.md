# PREREVIEW section 3: the FF3/net gauges' verdict = exit code (FF3 thread, 16:47Z 14 Dec)
Diff ff3net_gauges_exitcode_on_fec5a422.diff (478282bf): 3 lines, tests only, each `quit(0)` becomes quit(0 if no bad rows else 1).
- tests/v70ff3m/g_ff3m.gd: -- fix exit 0 (0/0). Red -- on exit 1 (legit 3, attacks 2).
- tests/v70driveseq/g_driveseq.gd: PASS exit 0. Red -- red: FAIL, exit 1.
- tests/v70seatrole/g_seatrole.gd: PASS exit 0. Red -- red: FAIL, exit 1.
Base: fec5a422 + Q8 05 seatrole diff (g_seatrole arrives with RS 4). The g_ff3m hunk touches only the last line, so it applies with or without the Q6/R2F g_ff3m rows (36 rows then; same exit rule).
