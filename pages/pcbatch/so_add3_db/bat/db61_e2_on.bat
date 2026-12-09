@echo off
rem SHELLOPEN_V68 ADD3 DRAWBRIDGE (Claude2, 9 Dec 2026: the D77 Pelican's SHOT-ONLY drawn hull, following its ramp, gear and wings (switch shottri_pelican_v68), + the E2 tail-deck split (ZONETAIL); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b with ADD2b's 19 hooks in). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem GATE: ADD2b's st11 with the ADD3 E2 data (tail-deck split) and probe. Expect SHELLOPEN68: PASS as ADD2b st11 but SHOTTRI 160 shapes, 18946 triangles; + ZONETAIL ok, fixed rounds read hull 4 of 4, deck hits reading engine_l / engine_r 0.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row db61_e2_on -Script res://tests/v68/shellopen/probe_shellopen_68.gd -Headless -Extra "--fixed-fps 60" -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68=on;REACH_SHOTTRI_V68=on" -Grep "^SHELLOPEN68" -TimeoutS 600
