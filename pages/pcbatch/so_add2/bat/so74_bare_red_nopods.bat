@echo off
rem SHELLOPEN_V68 ADD2 (Claude2, 9 Dec 2026: the E2 shell's remaining open air: the side pods cut in both ramp states, parts 7/8 notched under the shut ramp, part 7 re-cut at the hinge and the cockpit stair; behind shellopen_v68, one new hook line; SHELLOPEN_V68 and ADD1 applied first). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED (lab control): REACH_SHELLOPEN_CONTROL=nopods (parts 22/23 whole). Expect FAIL: 0 always pieces, PODS 0/8 (up 0/8), MOUTH 870/874, REGIONS FAIL 16 (cloud: same).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row so74_bare_red_nopods -Script res://tests/v68/shellopen/probe_shellopen_68.gd -Headless -Extra "--fixed-fps 60" -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68=on;REACH_SHELLOPEN_CONTROL=nopods" -Grep "^SHELLOPEN68" -TimeoutS 600
