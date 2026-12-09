@echo off
rem SHELLOPEN_V68 (Claude2, 9 Dec 2026: the Trebuchet E2's shell cut to the drawn ramp opening while the ramp is down; switch shellopen_v68, 1 hook line). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: the package's tree files vs TREE (expect 6 MISSING/DIFF before APPLY, 6 SAME after), the files the rows need (the E2 collision file must be 69eb44ca), and the hook line (absent before so01)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_so.ps1" -Tree "%TREE%"
python -I "%~dp0hook_shellopen_v68.py" "%TREE%" --check
