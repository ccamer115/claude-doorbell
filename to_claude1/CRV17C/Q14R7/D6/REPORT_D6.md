# D6 test honesty re-run on REVIEW_STACK v4 (cloud, 14 Dec ~22:40Z)
Tree: e7219965 + v3 + REVIEW_STACK_v4_on_v3.diff (sha d05fc6bf, v4/SHA256.txt verified). Method as X6 (CRV17C/Q14R5/X6/REPORT_X6.md).

## Result: 1 dishonest exit found and fixed; everything else honest
| check | result |
|---|---|
| lint_skip over tests/ | TESTSKIP PASS 0 rows, 2307 files, 17 opt-outs |
| lint_skip planted reds (tests/v70testskip/red) | FAIL 4 rows (FAILEXIT0, SILENTSKIP, SKIPUNCOUNTED, TAILEXIT), exit 1; each file alone FAIL 1 |
| lint_skip missing dir | NOPATH FAIL, exit 1 (STACK_ORDER v4 says B9 made it exit 2; it is 1. Still non-zero, so honest; just a note) |
| tool selftests (planted reds inside) | backups, batenv, dupkeys, exledger, hdr, nativestamp, swdoc, swreg, flagdoc, covmap, warnscan (planted unused var seen): all PASS |
| comdrift red/ | FAIL 2 (OFFCLAIM, SWREGDEF) |
| gaugecov red/ | FAIL 3 (BADGAUGE, NOGAUGE, NORED) |
| rmflag --control=reader / data | FAIL / FAIL (exit 1) |
| growscan planted member (fps/v70 array append, no shrink) | RED exit 1 (file removed after) |
| deadcode on fec5a422 (its own red) | FAIL 22 unreferenced, exit 1; v4 PASS |
| u5scan on plain e7219965 (before U5) | RED 2; v4 GREEN |
| exit-code scan of the 66 test/tool scripts changed e7219965 -> v4 | 6 flagged, read by hand: 1 real (below), 3 measurement runners (ch_soak, x3_pair, fz_run: no PASS claim, like X6's soaks), 2 already honest (ri_flight / ri_seatrace SKIP = 3, X6) |

## Fixed: tests/v70riderlos/run.sh red mode (Z1 riderlos_v70, new in v4)
Red mode ran off / noblock / nopass and then `exit 0` whatever they printed (the same bug X6 fixed in millishield). Now each red must FAIL a real
check row ("RIDERLOS FAIL (<n> fail, done", n > 0): exit 0 = all three bite, 1 = a red passed, 3 = a red never ran its checks (blind rig).
Seen:
- stand-in rig (ph_glb.py, flat r16, L3 .so): ON PASS rc 0; red: off FAIL 3, noblock FAIL 2, nopass FAIL 1 -> bites x3, rc 0.
- no rig (no crew manager): red rc 3 (BLIND x3). The old script said exit 0 here: a blind red looked like a pass.
- fake Godot that always prints PASS: red rc 1 (RED PASSED x3).
lint_skip on the folder PASS. Diff: D6_riderlos_red_exit_on_v4.diff (1 file, tests only).

Files: scan_v4_flags.tsv, scripts_changed_e7219965_to_v4.txt, x6_scan_v4.py.
- 14 Dec 22:58Z: C2 ON diff and D6 diff both apply clean on PC main 9eafa8af (git apply --check); with both: swreg GREEN, comdrift PASS, gaugecov PASS, lint_skip PASS. No re-cut needed.
