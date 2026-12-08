@echo off
rem PC_BATCH 2026-12-08 \ full_add5 (Claude2 EDGECAPS_V68 FULL ADDENDUM 5: the Trebuchet E2 cockpit deck shelf edges + JAMB34C probe; the Elephant vehicle hook tool). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem bare headless (as 31c), the ADD5 probe: + JAMB34C. Expect E2EDGE68: PASS, WALK 110/110, JAMB34C LOCKED 0 CORNER 0.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 31d_e2d_bare_on -Script res://tests/v68/edgecaps/probe_e2_68.gd -Headless -Extra "--fixed-fps 60" -UserArgs "mode=bare" -Env "PT_REAL=1;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_VULFIX_V66=off;REACH_VULENGINES_V66=off;REACH_EDGECAPS_V68=on" -Grep "^E2EDGE68" -TimeoutS 900
