@echo off
rem BLASTCOVER_V68 (Claude2, 9 Dec 2026: no blast splash through a vehicle or craft hull; switch blastcover_v68, 4 hook lines). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED: the walk-in craft's coarse outer shell (a convex wrap over the ramp opening) counted as hull. Expect FAIL: openings hurt only 3/7 (inline_near, inline_far, doorway_ground, doorway_inside blocked). Proves why the shell is skipped.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row bc53_bare_red_shellhull -Script res://tests/v68/blastcover/probe_blastcover_68.gd -Headless -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_BLASTCOVER_V68=on;REACH_BLASTCOVER_CONTROL=shellhull" -Grep "^BLASTCOVER68" -TimeoutS 600
