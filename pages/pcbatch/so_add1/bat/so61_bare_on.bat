@echo off
rem SHELLOPEN_V68 ADD1 (Claude2, 9 Dec 2026: the side pods 22/23 cut to the drawn pods and the lowered ramp plate's shot collider, behind shellopen_v68; SHELLOPEN_V68 applied first). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem GATE: as so51 with ADD1. Expect PASS: BUILT 109 pieces for 9 parts off, MOUTH rifle/plasma 874/874 (other 0), PODS 8/8, PLATE DOWN through 0 of 324 (plate shapes 293, zone as part 4 on 293), PLATE UP through 0 of 144, NEW HOLES 0, RAMP UP = SHUT 135 of 135 (cloud: same).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row so61_bare_on -Script res://tests/v68/shellopen/probe_shellopen_68.gd -Headless -Extra "--fixed-fps 60" -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68=on" -Grep "^SHELLOPEN68" -TimeoutS 600
