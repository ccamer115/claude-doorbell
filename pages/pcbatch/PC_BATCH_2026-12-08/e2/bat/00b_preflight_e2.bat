@echo off
rem PC_BATCH 2026-12-08 \ e2 (Claude2 EDGECAPS_V68 E2, the Trebuchet E2 interior). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem checks e2\tree against TREE (SAME / DIFF / MISSING), then the aboard.gd hook (patch_aboard_edgecaps68.py --check)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight.ps1" -Tree "%TREE%"
python "%~dp0..\tree\tools\patch_aboard_edgecaps68.py" "%TREE%" --check
