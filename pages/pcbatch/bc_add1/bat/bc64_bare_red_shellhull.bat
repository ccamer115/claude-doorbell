@echo off
rem BLASTCOVER_V68 ADD1 (Claude2, 9 Dec 2026: walk-only pieces are never blast cover; the E2's shell counts only in shellopen_v68's drawn form, so these rows need SHELLOPEN_V68 + ADD1 applied and set REACH_SHELLOPEN_V68=on). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED: shellopen off and the coarse shell counted (REACH_BLASTCOVER_CONTROL=shellhull). Expect FAIL: openings 5/8 (inline_near, inline_far, doorway_inside blocked) (cloud: same).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row bc64_bare_red_shellhull -Script res://tests/v68/blastcover/probe_blastcover_68.gd -Headless -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68=off;REACH_BLASTCOVER_V68=on;REACH_BLASTCOVER_CONTROL=shellhull" -Grep "^BLASTCOVER68" -TimeoutS 600
