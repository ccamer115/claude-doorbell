# PC timing rows: 7-player cap + MON_1 brain/wave/motion splits (target PC HEAD 9eafa8af)

Claude2 cloud, 14 Dec 2026 ~23:05Z (coordinator item 4 of COORD_PC_HEAD_9EAFA8AF_2245Z.md). Both are single commands run from the game tree root on a QUIET PC.
Both are also in the Tue list as manual rows C18 and C19 (Y9/PC_ROWS_TUE.ps1).

| row | command | arms | pass (exit 0) | time |
|---|---|---|---|---|
| C18 splits | `SPLITS_AB.bat -Godot <console exe>` | SPLIT (HEAD) vs UNSPLIT (one-file brain/wave/motion rebuilt by unsplit.py, swapped in place, restored), AIBUDGET n=100,200, 2 rounds ABAB | SPLIT − UNSPLIT frame_mean ≤ +0.3 ms at each N | ~8 runs, about the same as 2 AIBUDGET passes x2 |
| C19 7-player cap | `SEATCAP_AB.bat` | P6 (host + 5) vs P7 (host + 6) via tests/v69lan/six_launch.sh, 300 s holds, 2 rounds ABAB; plus RED P7 with REACH_SEATCAP_V70=off | P7 roster reached 7, P7 host fps p5 ≥ 60, P7 median ≥ 95% of P6 median, red refuses the 6th friend | ~45 min |

Exit codes for both: 0 = pass; 1 = cost over the bar (or, for C19, the red did not bite); 2 = setup problem (nothing was timed); 3 = incomplete (rerun in a quiet window). Each run writes SUMMARY.txt under logs_splits_ab\<stamp>\ or logs_seatcap_ab\<stamp>\. Send that file back.

## Expected values: GUESSES, not measured
- Splits: 0.0 ms ± noise. The code is the same; only the script inheritance chain is new, which adds one or two method lookups per call.
- 7th player: the host's median fps within 2-3% of the 6-player run (one more snapshot stream, plus one more headless joiner process on the same PC).

C19 runs the joiners on the same PC, so its result is an upper bound on what the 7th player costs the host. The real 7-machine LAN test is on 19-20 Dec.

## Checks done (cloud, on a 9eafa8af tree = e7219965 + MAIN_e7219965_to_9eafa8af)
- `unsplit.py` merges the parts into one file per script: brain 206, wave 81 and motion 184 top-level names, the same as the split gauges' name lists.
  - `unsplit.py selftest` PASS. A duplicate name planted in a middle part FAILs (rc 1); this is the red control.
- The three unsplit files parse under `--check-only` (0 errors).
- tests/merge02/test_wave.gd gives the same verdict lines on unsplit and split (stand-in art, so it is 12 passed / 5 failed in both).
- SPLITS_AB was run with a fake run.sh (selftest/fakebash_split.sh):
  - The arms really swap: the fake reads the unsplit marker, giving 20.10 vs 20.00 ms.
  - Faked costs gave KEEP (exit 0) and COST (exit 1).
  - The files were restored with sha and git checks, and git was clean afterwards.
- SEATCAP_AB was run with a fake six_launch (selftest/fakebash_seatcap.sh):
  - A 3% drop gave KEEP (exit 0).
  - A 20% drop gave COST (exit 1).
  - The red bites (6 of 7).
  - A fake that ignores seatcap off gave RED-NO-BITE (exit 1).
- NOT run for real in the cloud. AIBUDGET's run.sh needs Git Bash `pwd -W` and the PC's load_check.ps1. six_launch needs the PC's godot_lock.sh, a display for the windowed host, and real art. No timing numbers here.

## PC needs
Git Bash at `C:\Program Files\Git\bin\bash.exe` (or pass `-Bash`), `git` and `python` on PATH, and GODOT (or pass `-Godot`). SPLITS_AB refuses to start if brain/wave/motion have local changes.
