@echo off
rem AA1 (15 Dec 2026): n09/n10 PC repro row with a per-tick recorder. Fiction: a video game.
rem Run from the game tree root (v7f, or v7d + AA1_W2_contactcap_recorder_on_v7d.diff). Set GODOT to the Godot 4.7.2 console exe.
rem   RUN_AA1_N09N10.bat                       all 32 runs (~25-35 min, quiet PC)
rem   RUN_AA1_N09N10.bat -At "x,z"             parked craft set down on the ground under (x, z) first (where Costa crashed)
rem   RUN_AA1_N09N10.bat -Craft vulture -Arms spacetap
rem Exit 0 = every ON row passed. Results: logs_aa1\SUMMARY.txt + *.rec.txt
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0PC_AA1.ps1" %*
exit /b %ERRORLEVEL%
