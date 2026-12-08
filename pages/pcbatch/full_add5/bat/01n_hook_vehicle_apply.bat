@echo off
rem PC_BATCH 2026-12-08 \ full_add5 (Claude2 EDGECAPS_V68 FULL ADDENDUM 5: the Trebuchet E2 cockpit deck shelf edges + JAMB34C probe; the Elephant vehicle hook tool). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem adds the ONE Elephant hook line to TREE\fps\v58\vehicle_v58.gd (after toewedge_v66's build line; keeps CRLF), then checks it. Safe to run twice (no change if present). Undo: same tool with --remove.
python -I "%~dp0hook_vehicle_v58.py" "%TREE%\fps\v58\vehicle_v58.gd" --apply
python -I "%~dp0hook_vehicle_v58.py" "%TREE%\fps\v58\vehicle_v58.gd" --check
