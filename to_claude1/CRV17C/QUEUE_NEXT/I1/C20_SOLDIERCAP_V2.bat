@echo off
rem PC row C20 v2 (REFILL 19 I1, 15 Dec 2026): survival soldier ceiling 140 vs 200 with 7 full squads. Run from the game tree root on a quiet PC.
rem PASS + -Apply is the ONLY thing that unlocks 200 (data/v70/drawadmit.json c20_pass). Fiction: a video game.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0C20_SOLDIERCAP_V2.ps1" %*
exit /b %ERRORLEVEL%
