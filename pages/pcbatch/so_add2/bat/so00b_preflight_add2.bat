@echo off
rem SHELLOPEN_V68 ADD2 (Claude2, 9 Dec 2026: the E2 shell's remaining open air: the side pods cut in both ramp states, parts 7/8 notched under the shut ramp, part 7 re-cut at the hinge and the cockpit stair; behind shellopen_v68, one new hook line; SHELLOPEN_V68 and ADD1 applied first). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem read only: ADD2's 4 tree files vs TREE (expect 3 DIFF + 1 MISSING before APPLY_SO_ADD2.md, 4 SAME after), the files the rows need, the E2 collision file (69eb44ca), and the hook lines (before so01b: partial = SHELLOPEN_V68's ramp line present, the set-up line absent)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_so.ps1" -Tree "%TREE%"
python -I "%~dp0hook_shellopen_v68.py" "%TREE%" --check
