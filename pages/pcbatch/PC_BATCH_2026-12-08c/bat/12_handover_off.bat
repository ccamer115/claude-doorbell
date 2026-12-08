@echo off
rem PC_BATCH 2026-12-08 (Claude2 L0). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem red
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 12_handover_off -Script res://tests/v68jetstall/gauge_handover.gd -Headless -Env "REACH_BANSHEE_NOHANDOVER_V68=off" -UserArgs "--craft=banshee,space_banshee" -Grep "^HANDOVER" -TimeoutS 900
