@echo off
rem SHELLOPEN_V68 ADD2 (Claude2, 9 Dec 2026: the E2 shell's remaining open air: the side pods cut in both ramp states, parts 7/8 notched under the shut ramp, part 7 re-cut at the hinge and the cockpit stair; behind shellopen_v68, one new hook line; SHELLOPEN_V68 and ADD1 applied first). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
if not defined GODOT set "GODOT=C:\EDIT\ME\Godot_v4.7.2-stable_win64_console.exe"
rem adds the set-up line under aboard.gd's vulengines ensure(c) line (keeps SHELLOPEN_V68's ramp line). Checks first; BAD = no change. Safe to run twice. Keeps line endings. Writes hook_shellopen_v68.put_back.json (sha before/after; master from ..\..\bat\). Undo: so80 shows it; hook_shellopen_v68.py "%TREE%" --remove
python -I "%~dp0hook_shellopen_v68.py" "%TREE%" --apply
python -I "%~dp0hook_shellopen_v68.py" "%TREE%" --check
