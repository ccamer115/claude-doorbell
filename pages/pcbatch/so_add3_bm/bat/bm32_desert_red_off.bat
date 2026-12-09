@echo off
rem SHELLOPEN_V68 ADD3 BOMBARD (Claude2, 9 Dec 2026: the craftw1 Longsword's SHOT-ONLY drawn hull, following its ramp and bay doors (switch shottri_longsword_v68); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b + ADD3 DRAWBRIDGE). Edit the two paths below (or set TREE / GODOT before calling). Fiction: a video game.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED (real game): shot body off. Expect FAIL (BUILT, MOUTH PARKED AIR STOP 175, EYE PARKED THROUGH).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row bm32_desert_red_off -Script res://tests/v68/shottri/probe_shottri_w1.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "craft=longsword mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHOTTRI_LONGSWORD_V68=off" -Grep "^W1SHOT" -TimeoutS 900
