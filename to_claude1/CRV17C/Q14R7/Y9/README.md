# Y9: runnable Tue 15 Dec PC rows (from X7). Claude2 cloud, 14 Dec ~21:05Z. Fiction: a video game.
Files: `PC_ROWS_TUE.ps1` (the runner, all 89 rows inside), `RUN_PC_ROWS.bat` (wrapper), `ROWS_LIST.txt`, `selftest/`. Row ids match X7 (`../X7/PC_ROWS_TUE_2026-12-15.md`).
89 rows: **35 judged** (PASS/FAIL with exit codes and their reds), **9 record** (timing/memory: runs and keeps the log, numbers to read), **45 manual** (looks, LAN pairs, by-hand flights: printed, not judged).

## Run (from the game tree root, PC main e7219965 + the stack)
```
set GODOT=C:\...\Godot_v4.7.2-stable_win64_console.exe
RUN_PC_ROWS.bat ALL -Preflight      & rem which rows will SKIP and the diff each needs
RUN_PC_ROWS.bat A                   & rem then B, C (quiet PC), D, E
RUN_PC_ROWS.bat B -Only B5,B6       & rem single rows;  -NoReds = ON arms only
```
Python = `python` on PATH (`-Python <exe>` to change), Git Bash = `C:\Program Files\Git\bin\bash.exe` (`-Bash`), PLAY_SAFE bat = `PLAY_SAFE.bat` (`-PlaySafeBat`).
**Exit code: 0 = no FAIL/TIMEOUT, 1 = at least one, 2 = bad args.** Each run writes `logs_pcrows\<UTC stamp>\results.tsv` + one log per arm (`<id>_on.txt`, `<id>_redN.txt`).
A judged row passes when its ON arm exits 0 (and prints its pass text, where the row has one) and every red arm FAILS. A red that passes prints `RED-NO-BITE` = FAIL.
Watchdogs are guesses (about 3x the cloud run time). Rows run one at a time, so there is only ever one Godot.

## Apply first, or these 7 rows SKIP (checked on a cloud rebuild of e7219965)
| row | apply | on e7219965 |
|---|---|---|
| A2c | your PLAY_SAFE.bat in the root (or -PlaySafeBat) | n/a |
| A2f | CRV17C/QUEUE_NEXT/Q25/q25_lint_on_main_3b73c817.diff | `git apply -3` |
| A3c | CRV17C/QUEUE_NEXT/X8/X8_nativestamp_v70_on_e7219965.diff | clean |
| B20 | CRV17C/QUEUE_NEXT/R2E/R2E_fuzz_tests_on_main_3b73c817.diff | clean |
| B21 | CRV17C/Q14R7/W3W4/W3W4_combined_on_cdd5b0f4.diff | `git apply -3` |
| C10 | CRV17C/QUEUE_NEXT/R2H/R2H_drift_probe_tests_only.diff | clean |
| C11 | CRV17C/QUEUE_NEXT/R3_17_HOSTMEM/caps/memwhy/mem_why_probe_on_fec5a422.diff | clean |
The rows that need a HELD ON diff (B9 geardmg, B11 ffx02_movers) run on what is in the tree: apply the W6 HELD diff first, or they judge today's OFF state.

## Self-test in the cloud (pwsh 7.4 on Linux, linux Godot 4.7.2, e7219965 rebuilt from cdd5b0f4 + MAIN_cdd5b0f4_to_e7219965)
- `-Only A2a,A2b,A2f,B15b,B1b,A3a,E1`: swreg PASS, dupkeys PASS, aarexit PASS (red FAILS), sessfresh PASS (both reds FAIL), A2f SKIP (names its diff), E1 MANUAL, A3a FAIL (no native library in the cloud, as expected; needs the CRV17B DLL pair on the PC). Exit 1. Log: selftest/cloud_run_*.txt.
- **Red control of the runner:** a copy with sessfresh's red env renamed to a non-switch -> `RED-NO-BITE ... passed`, row FAIL, exit 1 (selftest/cloud_red_control_planted_nobite.txt).
- Not run in the cloud: every row that needs real art, the DLLs, the desert or a quiet PC (most of B and C). Pass texts come from each test's header; a row whose header gives none is judged on exit code only.
- Windows PowerShell 5.1: the runner builds a quoted argument string and uses taskkill /T on timeout there (PowerShell 7 uses ArgumentList / Kill(tree)). Only the 7 path ran in the cloud; 5.1 is untested.
