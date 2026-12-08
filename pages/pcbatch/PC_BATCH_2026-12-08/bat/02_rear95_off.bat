@echo off
rem PC_BATCH 2026-12-08 (Claude2 L0). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem HOLD for 95d (red)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 02_rear95_off -Script res://tests/v68wreck/probe_rear95.gd -Windowed -Env "REACH_PELSITE_V66=on;REACH_PELSITE_WALK56_V66=on;REACH_PELSITE_WRECK95_V66=on;REACH_PELSITE_REAR95_V68=on;REACH_EDGECAPS_V68=off" -Outputs "edgecaps_95_off.json" -Grep "REAR95|EDGECAPS_V68" -TimeoutS 900
