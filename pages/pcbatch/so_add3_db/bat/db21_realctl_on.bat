@echo off
rem SHELLOPEN_V68 ADD3 DRAWBRIDGE (Claude2, 9 Dec 2026: the D77 Pelican's SHOT-ONLY drawn hull, following its ramp, gear and wings (switch shottri_pelican_v68), + the E2 tail-deck split (ZONETAIL); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b with ADD2b's 19 hooks in). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem GATE: the REAL dropship controller set up with the D77 row (empty world): its setup() runs the db01 hook line. Expect D77REAL: PASS (want built) 44 parts, shot body built: 205 shapes, 19729 triangles, 97 hulls, 44 groups; hook line true; switch true.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row db21_realctl_on -Script res://tests/v68/shottri/probe_d77_realctl.gd -Headless -Extra "--fixed-fps 60" -UserArgs "want=built" -Env "REACH_SHOTTRI_PELICAN_V68=on" -Grep "^D77REAL" -TimeoutS 400
