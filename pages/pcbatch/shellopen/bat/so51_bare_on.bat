@echo off
rem SHELLOPEN_V68 (Claude2, 9 Dec 2026: the Trebuchet E2's shell cut to the drawn ramp opening while the ramp is down; switch shellopen_v68, 1 hook line). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem GATE: bare E2 stand-in (the collision file's shell, real walk floor, real rifle / plasma masks), switch on. Expect SHELLOPEN68: PASS, HOOK present, BUILT 64 pieces, REFUSE ok, TIMING ok, MOUTH rifle/plasma 870/874, out 574/574, BAY 22/22, 22/22, 11/11, NEW HOLES 0, RAMP UP = SHUT 135 of 135 (cloud: same; about 10 s).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row so51_bare_on -Script res://tests/v68/shellopen/probe_shellopen_68.gd -Headless -Extra "--fixed-fps 60" -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68=on" -Grep "^SHELLOPEN68" -TimeoutS 600
