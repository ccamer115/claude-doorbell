# BB8 (refill 36): G22 runner Windows dry-read. 11 traps fixed in AA8/G22_RUN.ps1 + G22_RUN.bat, re-linted. Claude2 cloud, 15 Dec ~10:20Z. Fiction: a video game.
Files changed in place: ../AA8/G22_RUN.ps1, ../AA8/G22_RUN.bat (new sha in ../AA8/SHA256.txt). Before copy: G22_RUN_before_BB8.ps1; line diff: G22_RUN_BB8.diff.

## Found and fixed
| # | Trap | What would have happened on the PC | Fix |
|---|---|---|---|
| 1 | `& "<bat with spaces>" "<arg with spaces>"` | cmd /c strips the first and last quote when the bat path AND an argument are quoted ("Project Reach - Installation 00", OneDrive kit): "is not recognized" on every K4 row with an argument | Run-Bat: writes a temp .cmd in %TEMP% (`cd /d "<tree>"`, `call "<bat>" "<args>"`), runs `%ComSpec% /d /c <tmp>`, returns the exit code in $LASTEXITCODE |
| 2 | Bats that write results to their own folder (I4, JOLT71, WAVEMIX, WAVEVAR, W9 AIR/KILL, COLD, BASTION_PC, MF_ROW) | console had none of the result lines: READ rows would STOP as "printed nothing" (Bastion types nothing at all) | per-row Dir: result-looking lines of every file written during the row are appended to the row log |
| 3 | C29 summary path | read logs\W9_KILL\ but the bat writes logs\W9_KILL_ROW\ | Dir = logs\W9_KILL_ROW |
| 4 | AIBUDGET rows matched the bare word "AIBUDGET" | a run that never started prints "AIBUDGET: NORUN" and would have counted as OK | Pass = N lines `AIBUDGET: ` not NORUN (2 for A18, 8 for A19); NORUN = FAIL |
| 5 | Encoding | PS 5.1 Set-Content/Add-Content write ANSI (non-ASCII = '?'); native output decoded as OEM | all writes `-Encoding UTF8`, reads `-Encoding UTF8`, [Console]::OutputEncoding = UTF-8. Script file is pure ASCII + CRLF, so 5.1 parses it without a BOM |
| 6 | Exit codes | never recorded; the runner always exited 0 | each row's `exit N` in SUMMARY; the script exits 1 on a STOP, 2 on preflight; the .bat passes it on |
| 7 | Process cwd | PowerShell's location is not the process cwd for children | `[Environment]::CurrentDirectory` = the tree at start |
| 8 | .sh called without `bash` | relies on Git Bash's shebang sniffing / exec bit | every script call is `bash tests/...sh` (cloud check: a script with no exec bit ran) |
| 9 | Quoting into bash -c | PS 5.1 does not escape embedded `"` for native commands; a `'` in a path breaks `export GODOT='...'` | Bash() refuses a command with `"`; preflight refuses a Godot/kit path with `'` |
| 10 | Missing tools | a missing Godot/Git Bash/python/kit made every row "printed nothing" | preflight: exits 2 with one line per missing item; -GitBash parameter; Run-Bat prints `RUNBAT MISSING <bat>` (rc 9009) |
| 11 | .bat wrapper | passed only %3-%5; a kit path ending in `\` escapes the closing quote in the PowerShell command line | shift loop passes every extra arg; trailing backslash stripped |

## Checked, no change needed
- Long paths: the longest log path is about 130 characters (tree + logs\G22_RUN\<stamp>\A21_row8_c22_flyinfog.txt), under MAX_PATH 260.
- No called bat has `pause`, `set /p` or `choice` (would hang unattended).
- MF bat (A16) and K4 bats use `exit /b`, so cmd ends cleanly.
- `Copy-Item` wildcards, `Test-Path` with relative paths (PowerShell location = tree).

## Not fixed (said)
- tests/v63/aibudget/run.sh (A18, A19) runs Godot through tools/v38_godot.sh and takes the lock from godot_lock.sh three folders up from the tree. Both are PC-layout files, so they are fine on the PC tree and absent in a fresh copy. With #4, a missing one now stops the run as NORUN instead of passing.
- The temp .cmd is written in the ANSI code page; cmd reads OEM. A non-ASCII tree path would break `cd /d`. The PC paths are ASCII.
- READ rows with loose result words (A12, A13, A21, A29, A30) only prove that the row printed something of its own.

## Checks
- PSLINT GREEN (pwsh 7.4 parser), BATLINT GREEN.
- Fixture (pwsh 7 on Linux, Godot path with a space "/tmp/my godot/godot.exe", Git Bash = /bin/bash):
  - A15 with a non-exec stub that writes its PASS line into a Dir folder: OK, exit 0. The spaced path reached bash intact.
  - Red: stub prints FAIL: STOPPED at A15, script exit 1.
  - Preflight with a bad Godot: 2 lines, exit 2.
  - fixture_check/ has the logs.
- Not run on Windows: Run-Bat's %ComSpec% path cannot run in the cloud.
