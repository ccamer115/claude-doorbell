@echo off
rem SHELLOPEN_V68 ADD3 LICH (Claude2, 9 Dec 2026: the craftw1 Lich's SHOT-ONLY drawn hull, following its engines, boarding bridge and lift (switch shottri_lich_v68); + the Drawbridge and Bombard hulls rebuilt (closed bits up to 4 m as hulls, welded) and the corrected Drawbridge probe; on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b + ADD3 DRAWBRIDGE + ADD3 BOMBARD). Edit the two paths below (or set TREE / GODOT before calling). Fiction: a video game.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem CHECK: switch off = nothing built. Expect W1REAL: PASS (want none) shot body not built; switch false.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row li22_realctl_switch_off -Script res://tests/v68/shottri/probe_w1_realctl.gd -Headless -Extra "--fixed-fps 60" -UserArgs "craft=lich want=none" -Env "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHOTTRI_LICH_V68=off" -Grep "^W1REAL" -TimeoutS 400
