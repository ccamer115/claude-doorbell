@echo off
rem PC_BATCH 2026-12-08 \ full_add5 (Claude2 EDGECAPS_V68 FULL ADDENDUM 5: the Trebuchet E2 cockpit deck shelf edges + JAMB34C probe; the Elephant vehicle hook tool). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem 31d + --redjamb (the 2 deck shelf edge cylinders taken off after the WALK line = FULL's file at the jamb corner): FAIL by JAMB34C CORNER > 0 (cloud 25 of 85 at yaw 0).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 38r_e2d_bare_red_jamb -Script res://tests/v68/edgecaps/probe_e2_68.gd -Headless -Extra "--fixed-fps 60" -UserArgs "mode=bare --redjamb" -Env "PT_REAL=1;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_VULFIX_V66=off;REACH_VULENGINES_V66=off;REACH_EDGECAPS_V68=on" -Grep "^E2EDGE68" -TimeoutS 900
