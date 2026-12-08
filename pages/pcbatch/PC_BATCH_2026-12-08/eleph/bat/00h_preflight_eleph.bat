@echo off
rem PC_BATCH 2026-12-08 \ eleph (Claude2 EDGECAPS_V68 Elephant: walk-only caps at the tracks, the track ends and the lowered ramp). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem checks eleph\tree against TREE (SAME / DIFF / MISSING): after APPLY_ELEPH.md steps 2-3, expect 7 SAME (ptick.gd and ptbody.gd are the E2 package's, already SAME)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
rem the hook line in fps\v58\vehicle_v58.gd (needs Python 3; prints HOOK present / HOOK absent)
python "%~dp0..\tools\hook_vehicle_v58.py" "%TREE%\fps\v58\vehicle_v58.gd" --check
