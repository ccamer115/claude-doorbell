@echo off
rem PC row Tue 15 Dec 2026: soldier ceiling 140 vs 200 with 7 full squads (Claude2). Run from the game tree root on a quiet PC. Args pass through (-Apply moves total_max to 200 on PASS).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0SOLDIERCAP_AB.ps1" %*
exit /b %ERRORLEVEL%
