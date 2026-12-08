@echo off
rem PC_BATCH 2026-12-08 \ full_add1 (Claude2 EDGECAPS_V68 FULL ADDENDUM 1: Elephant aft jambs clipped at 2.30 m, rear pillars and posts collide). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem checks full_add1\tree against TREE (after APPLY_ADD1.md expect 3 SAME) and the vehicle_v58.gd hook (unchanged from FULL; needs Python 3)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
python "%~dp0..\tools\hook_vehicle_v58.py" "%TREE%\fps\v58\vehicle_v58.gd" --check
