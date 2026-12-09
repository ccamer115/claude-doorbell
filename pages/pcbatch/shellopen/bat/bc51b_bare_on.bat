@echo off
rem SHELLOPEN_V68 (Claude2, 9 Dec 2026: the Trebuchet E2's shell cut to the drawn ramp opening while the ramp is down; switch shellopen_v68, 1 hook line). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem BLASTCOVER probe b (needs BLASTCOVER_V68 applied: its tree files + bc01 hooks). GATE: expect BLASTCOVER68: PASS, HOOKS 4/4, CLOSED HULL blocked 6/6 (the doorway arm "blast behind side wall: blocked by drawn wall" is a PASS line now), OPENINGS + NEAR MISS 7/7.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row bc51b_bare_on -Script res://tests/v68/blastcover/probe_blastcover_68.gd -Headless -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_BLASTCOVER_V68=on" -Grep "^BLASTCOVER68" -TimeoutS 600
