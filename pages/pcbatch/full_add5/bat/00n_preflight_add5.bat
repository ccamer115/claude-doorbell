@echo off
rem PC_BATCH 2026-12-08 \ full_add5 (Claude2 EDGECAPS_V68 FULL ADDENDUM 5: the Trebuchet E2 cockpit deck shelf edges + JAMB34C probe; the Elephant vehicle hook tool). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem checks full_add5\tree against TREE (after APPLY_ADD5.md expect 2 SAME) and the Elephant hook line in fps\v58\vehicle_v58.gd (needs Python 3; expect HOOK present after 01n)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
python -I "%~dp0hook_vehicle_v58.py" "%TREE%\fps\v58\vehicle_v58.gd" --check
