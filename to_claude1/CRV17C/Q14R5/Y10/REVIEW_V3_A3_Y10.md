# Stack v3 on e7219965: second self-review (Y10) + hostile re-read (A3), 10 weakest spots
Tree: cloud e7219965 (cdd5b0f4 + MAIN_cdd5b0f4_to_e7219965) + REVIEW_STACK_v3 diff (applies clean, --import clean, 0 parse errors).
Gates run: swreg, dupkeys, flagdoc, rmflag, exledger, covmap (213/0), deadcode, u5scan, hdr (with the e7219965 bat), growscan: all GREEN.
Gauges run ON + red: approvedsnd g_swap, seatcap, spawnslide, the full W3 netpair run_all.sh (9 min: GREEN; every red fails on its own verdict row: respawnauth CHEAT/NANYAW/REPLAY, cmdbudget bad=1, lanbind pair, opseq bad=2).

| # | weak spot | kind | fix (A3_Y10_fixes_on_v3.diff) |
|---|---|---|---|
| 1 | warnscan gate RED on v3: tests/v70rockvar/rockvar_gauge.gd:141 integer division (from X2 rockvar) | hidden red | floori(size / 40.0) |
| 2 | netpair run_all.sh: a red "fails as it must" on ANY non-zero exit, so a timeout (124), watchdog (2) or crash would pass as a red | wrong-reason red | red counts only on exit 1 |
| 3 | netpair run_all.sh: missing netred2 run.sh was skipped silently | untracked skip | missing = FAIL row |
| 4 | holdwalk run.sh: HOLD-STATE SKIP (the drop never held, nothing under test) exited 0 | untracked skip | exit 3 (inconclusive); no rows = 3 |
| 5 | U4 ri_seatrace.gd: SKIP rows (no vehicle / no gun chairs) exit 0 (X6 02 not in v3) | untracked skip | SKIP = 3 |
| 6 | docs/v70_switches.md names PLAY_SAFE_fec5a422_full.bat as its input | comment drift | rewritten with --playsafe PLAY_SAFE_e7219965_full.bat (only that line changes; swdoc check GREEN with the e7219965 bat) |
| 7 | rockvar RV-MATCH: in the cloud, with X2's own stand-in FTK kit, 433 of 506 bodies have no drawn rock at their spot (drawn <null>) on v3 AND on plain e7219965+X2. X2's PASS logs came from another rig. Not a v3 regression, but if it is real it is a collision body with no rock (Costa's no-invisible-walls rule) | possible hidden red | NOT fixed: PC row owed (rockvar_gauge.gd with the real FTK kit, expect RV-MATCH PASS) |
| 8 | T9 "SKIPS n" convention: ~10 probes print PASS over the judged rows and exit 0 with skips (lint only checks a count is printed) | soft pass | not changed (repo convention); listed for review |
| 9 | approvedsnd g_swap hung once (no output after SWAP-NORIP, 400 s timeout) while warnscan ran at the same time; reran in 1 s, PASS; red fails 4 rows | flaky | none; noted |
| 10 | U9 brainfixlag 16 ms worst-case main-thread wait per publish tick: no frame row yet (Costa's frame rule) | missing measurement | PC frame row owed |

All fixes are tests/tools/docs only (5 files). Not pushed to sync.
