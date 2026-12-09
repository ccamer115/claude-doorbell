@echo off
rem SHELLOPEN_V68 ADD3 DRAWBRIDGE (Claude2, 9 Dec 2026: the D77 Pelican's SHOT-ONLY drawn hull, following its ramp, gear and wings (switch shottri_pelican_v68), + the E2 tail-deck split (ZONETAIL); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b with ADD2b's 19 hooks in). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED (lab: the shot body does NOT follow the ramp, gear and wings (built at the rest pose). Expect FAIL at the mid blends (cloud M25 THROUGH 221 DEEP 136 EARLY 81; M50 98 / 46 / 97; M75 82 / 34 / 69), MOUTH PARKED AIR STOP 1377, TICK 0 sets.)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row db15_bare_red_nofollow -Script res://tests/v68/shottri/probe_shottri_d77.gd -Headless -Extra "--fixed-fps 60" -Env "REACH_SHOTTRI_PELICAN_V68=on;REACH_SHOTTRI_CONTROL=nofollow" -Grep "^D77SHOT" -TimeoutS 900
