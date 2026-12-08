@echo off
rem PC_BATCH 2026-12-08 (Claude2 L0). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row 03_anvil_dump -Script res://tests/v66desert/anvil_coll_gate.gd -Headless -Env "EDGECAPS_DUMP=1" -Outputs "edgecaps_anvil.json" -Grep "ANVILGATE" -TimeoutS 600
