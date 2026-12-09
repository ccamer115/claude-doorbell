@echo off
rem SHELLOPEN_V68 ADD1 (Claude2, 9 Dec 2026: the side pods 22/23 cut to the drawn pods and the lowered ramp plate's shot collider, behind shellopen_v68; SHELLOPEN_V68 applied first). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: ADD1's 4 tree files vs TREE (expect 3 DIFF + 1 MISSING before APPLY_SO_ADD1.md, 4 SAME after), the files the rows need (the E2 collision file must be 69eb44ca), and the hook line (present: SHELLOPEN_V68's so01 added it; ADD1 changes no hook)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_so.ps1" -Tree "%TREE%"
python -I "%~dp0hook_shellopen_v68.py" "%TREE%" --check
