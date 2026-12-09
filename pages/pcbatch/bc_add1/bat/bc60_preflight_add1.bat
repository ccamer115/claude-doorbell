@echo off
rem BLASTCOVER_V68 ADD1 (Claude2, 9 Dec 2026: walk-only pieces are never blast cover; the E2's shell counts only in shellopen_v68's drawn form, so these rows need SHELLOPEN_V68 + ADD1 applied and set REACH_SHELLOPEN_V68=on). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: ADD1's 2 tree files vs TREE (2 DIFF before APPLY_BC_ADD1.md step 1, 2 SAME after), the files the rows need, the shellopen files' sha (SHELLOPEN_V68_ADD1), the 4 blastcover hook lines (present) and the shellopen hook line (present). ADD1 changes no hook.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_bc1.ps1" -Tree "%TREE%"
python -I "%~dp0hook_blastcover_v68.py" "%TREE%" --check
python -I "%~dp0hook_shellopen_v68.py" "%TREE%" --check
