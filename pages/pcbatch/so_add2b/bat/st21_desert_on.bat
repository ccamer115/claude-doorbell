@echo off
rem SHELLOPEN_V68 ADD2b (Claude2, 9 Dec 2026: the E2's SHOT-ONLY drawn hull (switch shottri_v68) + VehFix.shot_exclusions() in every shot query (19 hook points, 14 files); on top of SHELLOPEN_V68 + ADD1 + ADD2 (hook v2 applied)). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"
rem GATE (real game): desert, the REAL parked Vulture (E2 bound, its real part zones and gear boxes). The game's set-up builds the shot body; its ramp hook swaps it with the shell; then as st11 (MOVING n/a: the bare row). Not run in the cloud (no ramp clip there: VOID).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row st21_desert_on -Script res://tests/v68/shellopen/probe_shellopen_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;%E2BIND%;REACH_SHELLOPEN_V68=on;REACH_SHOTTRI_V68=on" -Grep "^SHELLOPEN68" -TimeoutS 900
