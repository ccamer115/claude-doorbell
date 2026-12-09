@echo off
rem BLASTCOVER_V68 (Claude2, 9 Dec 2026: no blast splash through a vehicle or craft hull; switch blastcover_v68, 4 hook lines). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: the package's tree files vs TREE (expect 5 MISSING before APPLY, 5 SAME after), the files the rows need, and the 4 hook lines (absent before bc01)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_bc.ps1" -Tree "%TREE%"
python -I "%~dp0hook_blastcover_v68.py" "%TREE%" --check
