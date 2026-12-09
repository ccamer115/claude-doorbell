@echo off
rem SHELLOPEN_V68 ADD2b (Claude2, 9 Dec 2026: the E2's SHOT-ONLY drawn hull (switch shottri_v68) + VehFix.shot_exclusions() in every shot query (19 hook points, 14 files); on top of SHELLOPEN_V68 + ADD1 + ADD2 (hook v2 applied)). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED: takes ONE hook out (rifle.gd's hit ray), runs st11's probe (expect FAIL: SHOTPATHS 14 of 15, missing fps/weapons/rifle.gd), puts it back (19 of 19 present).
python -I "%~dp0hook_shottri_v68.py" "%TREE%" --remove --only rifle_hit
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row st18_red_one_hook_out -Script res://tests/v68/shellopen/probe_shellopen_68.gd -Headless -Extra "--fixed-fps 60" -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68=on;REACH_SHOTTRI_V68=on" -Grep "^SHELLOPEN68" -TimeoutS 600
python -I "%~dp0hook_shottri_v68.py" "%TREE%" --apply
python -I "%~dp0hook_shottri_v68.py" "%TREE%" --check
