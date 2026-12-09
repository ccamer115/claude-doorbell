@echo off
rem SHELLOPEN_V68 ADD3 DRAWBRIDGE (Claude2, 9 Dec 2026: the D77 Pelican's SHOT-ONLY drawn hull, following its ramp, gear and wings (switch shottri_pelican_v68), + the E2 tail-deck split (ZONETAIL); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b with ADD2b's 19 hooks in). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem RED (lab: back faces off. Expect FAIL (cloud 21 rows; EYE PARKED deep 120; M25-M75 NEW HOLES about 100).)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row db13_bare_red_noback -Script res://tests/v68/shottri/probe_shottri_d77.gd -Headless -Extra "--fixed-fps 60" -Env "REACH_SHOTTRI_PELICAN_V68=on;REACH_SHOTTRI_CONTROL=noback" -Grep "^D77SHOT" -TimeoutS 900
