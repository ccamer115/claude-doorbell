@echo off
rem SHELLOPEN_V68 (Claude2, 9 Dec 2026: the Trebuchet E2's shell cut to the drawn ramp opening while the ramp is down; switch shellopen_v68, 1 hook line). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"
rem GATE (real game): desert, the REAL parked Vulture (E2 bound) with its ramp clip. The game's own hook must open the shell when the ramp goes down (RAMP line: "the game's hook opened the shell: true"); then as so51 (lines the terrain blocks count as neither). Not run in the cloud (its parked Vulture has no ramp clip: VOID).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row so55_desert_on -Script res://tests/v68/shellopen/probe_shellopen_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;%E2BIND%;REACH_SHELLOPEN_V68=on" -Grep "^SHELLOPEN68" -TimeoutS 900
