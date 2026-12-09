@echo off
rem SHELLOPEN_V68 ADD3 BOMBARD (Claude2, 9 Dec 2026: the craftw1 Longsword's SHOT-ONLY drawn hull, following its ramp and bay doors (switch shottri_longsword_v68); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b + ADD3 DRAWBRIDGE). Edit the two paths below (or set TREE / GODOT before calling). Fiction: a video game.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED (lab: shot queries do not skip the convex shell. Expect FAIL (cloud 32 rows: MOUTH PARKED AIR STOP 175, OWNGUN, ZONES about 28%).)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row bm14_bare_red_noexclude -Script res://tests/v68/shottri/probe_shottri_w1.gd -Headless -Extra "--fixed-fps 60" -UserArgs "craft=longsword" -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHOTTRI_LONGSWORD_V68=on;REACH_SHOTTRI_CONTROL=noexclude" -Grep "^W1SHOT" -TimeoutS 900
