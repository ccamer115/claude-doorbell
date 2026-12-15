@echo off
rem H4 (15 Dec 2026): one flight-feel run, the 9 craft stallreview_v70 changed + the Moth's HOVER -> FLIGHT entry. Fiction: a video game.
rem Run from the game tree root. Set GODOT to the Godot 4.7.2 console exe first (or pass -Godot <path>).
rem   RUN_FLIGHTFEEL.bat                 all rows (~25-40 min)
rem   RUN_FLIGHTFEEL.bat -Only MOTH      one craft's rows (LANCE BOMBARD MOTH DRAGONFLY HAWKMOTH DRAWBRIDGE TREBUCHET CROSSBOW BALLISTA, G0, DB-REAL, FI)
rem   RUN_FLIGHTFEEL.bat -List / -Preflight / -NoReds
rem Exit code: 0 no FAIL, 1 a FAIL/TIMEOUT, 2 bad args. Results: logs_flightfeel\<stamp>\results.json
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0PC_FLIGHTFEEL.ps1" %*
exit /b %ERRORLEVEL%
